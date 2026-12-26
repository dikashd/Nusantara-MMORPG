// Mystic Nusa MMORPG — backend MVP
// REST API (auth + karakter + save) dan WebSocket authoritative ringan
// (validasi kecepatan gerak, broadcast posisi, chat rate-limited).
//
// Keamanan:
// - Password: scrypt (crypto bawaan Node), salt acak per user.
// - Token: JWT HS256, secret dari env JWT_SECRET.
// - Data sensitif (email) at-rest: AES-256-GCM, kunci dari env DATA_ENCRYPTION_KEY.
// - TLS (HTTPS/WSS) diterminasi reverse proxy di depan server ini
//   (lihat docs/ARCHITECTURE.md). Server ini bicara HTTP/WS polos di localhost.
import http from 'node:http';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';
import { WebSocketServer } from 'ws';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// ---------- config ----------
function loadDotEnv() {
  const p = path.join(__dirname, '..', '.env');
  if (!fs.existsSync(p)) return;
  for (const line of fs.readFileSync(p, 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/i);
    if (m && !(m[1] in process.env)) process.env[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
}
loadDotEnv();

const PORT = Number(process.env.PORT || 8080);
const TOKEN_TTL = Number(process.env.TOKEN_TTL_SECONDS || 604800);
const DB_PATH = process.env.DB_PATH || path.join(__dirname, '..', 'data.db');

let JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET || JWT_SECRET.length < 32) {
  JWT_SECRET = crypto.randomBytes(32).toString('hex');
  console.warn('[warn] JWT_SECRET tidak diset/terlalu pendek — pakai secret ephemeral (token invalid setelah restart). Set di server/.env untuk produksi.');
}
let DATA_KEY;
if (process.env.DATA_ENCRYPTION_KEY && /^[0-9a-fA-F]{64}$/.test(process.env.DATA_ENCRYPTION_KEY)) {
  DATA_KEY = Buffer.from(process.env.DATA_ENCRYPTION_KEY, 'hex');
} else {
  DATA_KEY = crypto.randomBytes(32);
  console.warn('[warn] DATA_ENCRYPTION_KEY tidak valid (perlu 64 hex) — pakai kunci ephemeral (data terenkripsi lama tidak terbaca setelah restart). Set di server/.env untuk produksi.');
}

// ---------- dunia & data game ----------
// Angka combat mengikuti target: musuh normal mati 2-4 pukulan pemain
// selevel, pemain tahan 5-8 pukulan musuh normal. Damage memakai formula
// rasio dmg * K/(K+def) (def tidak pernah membuat kebal), variansi ±10%,
// kritis 10% x1,6, dibulatkan sekali di akhir.
export const WORLD = { width: 1600, height: 1200, maxSpeed: 230 }; // px, px/detik
const PLAZA = { x: 800, y: 600 };
const CLASSES = {
  pendekar: { hp: 140, mp: 50, atk: 16, def: 6, range: 78, cooldownMs: 650 },
  dukun: { hp: 90, mp: 100, atk: 20, def: 3, range: 160, cooldownMs: 900 },
  pemburu: { hp: 110, mp: 70, atk: 18, def: 4, range: 190, cooldownMs: 750 },
};
const xpToNext = (level) => 40 * level + 20 * level * level; // Lv1->2: 60 XP (cepat di awal)
const ENEMY_TYPES = {
  tuyul: { name: 'Tuyul', hp: 36, atk: 7, def: 1, xp: 18, gold: [8, 14], speed: 95, aggro: 170, respawnMs: 8000 },
  hantu: { name: 'Hantu', hp: 55, atk: 11, def: 3, xp: 30, gold: [14, 22], speed: 80, aggro: 190, respawnMs: 12000 },
  macan: { name: 'Macan Kumbang', hp: 85, atk: 15, def: 4, xp: 48, gold: [22, 36], speed: 125, aggro: 210, respawnMs: 15000 },
};
// Zona spawn: hutan utara/barat (tuyul+macan), reruntuhan tenggara (hantu+macan).
const ENEMY_SPAWNS = [
  ['tuyul', 350, 180], ['tuyul', 1150, 220], ['tuyul', 1250, 360], ['tuyul', 420, 980],
  ['hantu', 1250, 900], ['hantu', 1360, 1010], ['hantu', 1140, 1030],
  ['macan', 250, 860], ['macan', 1360, 240], ['macan', 1040, 150],
];
const NPCS = [{ id: 'tetua_wirya', name: 'Tetua Wirya', role: 'Tetua Desa', x: 884, y: 532 }];
// Quest berantai Tetua Wirya. Stage 0=belum ambil, 1=buru tuyul,
// 2=buru macan, 3=selesai. status: available/active/ready/done.
const QUEST = {
  id: 'tetua_pusaka',
  title: 'Gangguan di Hutan Desa',
  stages: [
    null,
    { target: 'tuyul', need: 5, label: 'Kalahkan 5 Tuyul di hutan', reward: { xp: 40, gold: 50, potions: 1 } },
    { target: 'macan', need: 3, label: 'Kalahkan 3 Macan Kumbang', reward: { xp: 90, gold: 120, potions: 2 } },
  ],
};
function rollDamage(atk, def) {
  const crit = Math.random() < 0.10;
  const variance = 0.9 + Math.random() * 0.2;
  const dmg = Math.max(1, Math.round(atk * 50 / (50 + def) * variance * (crit ? 1.6 : 1)));
  return { dmg, crit };
}

// ---------- db ----------
const db = new DatabaseSync(DB_PATH);
db.exec(fs.readFileSync(path.join(__dirname, '..', 'schema.sql'), 'utf8'));
// Migrasi DB lama (sebelum kolom potions ada).
if (!db.prepare("PRAGMA table_info(characters)").all().some((c) => c.name === 'potions')) {
  db.exec('ALTER TABLE characters ADD COLUMN potions INTEGER NOT NULL DEFAULT 1');
}
// Migrasi DB lama (sebelum kolom mp/max_mp ada, D01-H11): backfill dari
// basis MP kelas + 6 per level di atas 1, MP terisi penuh.
if (!db.prepare("PRAGMA table_info(characters)").all().some((c) => c.name === 'mp')) {
  db.exec('ALTER TABLE characters ADD COLUMN mp INTEGER NOT NULL DEFAULT 0');
  db.exec('ALTER TABLE characters ADD COLUMN max_mp INTEGER NOT NULL DEFAULT 0');
  for (const [cls, base] of Object.entries(CLASSES)) {
    db.prepare('UPDATE characters SET max_mp = ? + 6 * (level - 1), mp = ? + 6 * (level - 1) WHERE class = ? AND max_mp = 0')
      .run(base.mp, base.mp, cls);
  }
}
const now = () => new Date().toISOString();

// ---------- kripto ----------
function hashPassword(password) {
  const salt = crypto.randomBytes(16);
  const hash = crypto.scryptSync(password, salt, 64);
  return `${salt.toString('hex')}:${hash.toString('hex')}`;
}
function verifyPassword(password, stored) {
  const [saltHex, hashHex] = String(stored).split(':');
  if (!saltHex || !hashHex) return false;
  const expected = Buffer.from(hashHex, 'hex');
  const actual = crypto.scryptSync(password, Buffer.from(saltHex, 'hex'), expected.length);
  return crypto.timingSafeEqual(actual, expected);
}
function encryptField(plaintext) {
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', DATA_KEY, iv);
  const data = Buffer.concat([cipher.update(String(plaintext), 'utf8'), cipher.final()]);
  const tag = cipher.getAuthTag();
  return [iv, tag, data].map((b) => b.toString('base64url')).join('.');
}
function decryptField(stored) {
  try {
    const [iv, tag, data] = String(stored).split('.').map((s) => Buffer.from(s, 'base64url'));
    const decipher = crypto.createDecipheriv('aes-256-gcm', DATA_KEY, iv);
    decipher.setAuthTag(tag);
    return Buffer.concat([decipher.update(data), decipher.final()]).toString('utf8');
  } catch {
    return null;
  }
}
const b64url = (buf) => Buffer.from(buf).toString('base64url');
function signToken(payload) {
  const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const body = b64url(JSON.stringify({ ...payload, exp: Math.floor(Date.now() / 1000) + TOKEN_TTL }));
  const sig = crypto.createHmac('sha256', JWT_SECRET).update(`${header}.${body}`).digest('base64url');
  return `${header}.${body}.${sig}`;
}
function verifyToken(token) {
  const parts = String(token || '').split('.');
  if (parts.length !== 3) return null;
  const [header, body, sig] = parts;
  const expected = crypto.createHmac('sha256', JWT_SECRET).update(`${header}.${body}`).digest('base64url');
  const a = Buffer.from(sig);
  const b = Buffer.from(expected);
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) return null;
  try {
    const payload = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    if (!payload.exp || payload.exp < Math.floor(Date.now() / 1000)) return null;
    return payload;
  } catch {
    return null;
  }
}

// ---------- helper HTTP ----------
function sendJson(res, status, obj) {
  const body = JSON.stringify(obj);
  res.writeHead(status, { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body) });
  res.end(body);
}
function readJson(req) {
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', (chunk) => {
      data += chunk;
      if (data.length > 64 * 1024) reject(new Error('body terlalu besar'));
    });
    req.on('end', () => {
      if (!data) return resolve({});
      try { resolve(JSON.parse(data)); } catch { reject(new Error('JSON tidak valid')); }
    });
    req.on('error', reject);
  });
}
function authUser(req) {
  const m = String(req.headers.authorization || '').match(/^Bearer\s+(.+)$/i);
  if (!m) return null;
  const payload = verifyToken(m[1]);
  if (!payload) return null;
  return db.prepare('SELECT id, username, email_enc, created_at FROM users WHERE id = ?').get(payload.sub) || null;
}
const publicUser = (u) => ({ id: u.id, username: u.username, email: decryptField(u.email_enc), created_at: u.created_at });
const publicChar = (c) => ({
  id: c.id, name: c.name, class: c.class, level: c.level, xp: c.xp,
  xp_next: xpToNext(c.level),
  hp: c.hp, max_hp: c.max_hp, mp: c.mp ?? 0, max_mp: c.max_mp ?? 0,
  gold: c.gold, potions: c.potions ?? 1, pos_x: c.pos_x, pos_y: c.pos_y,
  created_at: c.created_at, updated_at: c.updated_at,
});
const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));

// rate limit sederhana per IP untuk endpoint auth
const authHits = new Map();
function authRateLimited(ip) {
  const t = Date.now();
  const hits = (authHits.get(ip) || []).filter((x) => t - x < 60_000);
  hits.push(t);
  authHits.set(ip, hits);
  return hits.length > 30;
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, 'http://localhost');
  const route = `${req.method} ${url.pathname}`;
  try {
    if (route === 'GET /api/health') return sendJson(res, 200, { ok: true, playersOnline: players.size });

    if (route === 'POST /api/auth/register' || route === 'POST /api/auth/login') {
      if (authRateLimited(req.socket.remoteAddress || '?')) return sendJson(res, 429, { error: 'terlalu banyak percobaan, coba lagi sebentar' });
      const body = await readJson(req);
      const username = String(body.username || '').trim();
      const password = String(body.password || '');
      if (route.endsWith('register')) {
        const email = String(body.email || '').trim();
        if (!/^[A-Za-z0-9_]{3,24}$/.test(username)) return sendJson(res, 400, { error: 'username 3-24 karakter (huruf/angka/_)' });
        if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return sendJson(res, 400, { error: 'email tidak valid' });
        if (password.length < 8) return sendJson(res, 400, { error: 'password minimal 8 karakter' });
        if (db.prepare('SELECT id FROM users WHERE username = ?').get(username)) return sendJson(res, 409, { error: 'username sudah dipakai' });
        const info = db.prepare('INSERT INTO users (username, email_enc, password_hash, created_at) VALUES (?, ?, ?, ?)')
          .run(username, encryptField(email), hashPassword(password), now());
        const user = db.prepare('SELECT * FROM users WHERE id = ?').get(info.lastInsertRowid);
        return sendJson(res, 201, { token: signToken({ sub: user.id }), user: publicUser(user) });
      }
      const user = db.prepare('SELECT * FROM users WHERE username = ?').get(username);
      if (!user || !verifyPassword(password, user.password_hash)) return sendJson(res, 401, { error: 'username/password salah' });
      return sendJson(res, 200, { token: signToken({ sub: user.id }), user: publicUser(user) });
    }

    // semua rute di bawah wajib login
    const user = authUser(req);
    if (!user) return sendJson(res, 401, { error: 'token tidak valid/kedaluwarsa' });

    if (route === 'GET /api/me') return sendJson(res, 200, { user: publicUser(user) });

    if (route === 'GET /api/characters') {
      const rows = db.prepare('SELECT * FROM characters WHERE user_id = ? ORDER BY id').all(user.id);
      return sendJson(res, 200, { characters: rows.map(publicChar) });
    }
    if (route === 'POST /api/characters') {
      const body = await readJson(req);
      const name = String(body.name || '').trim();
      const cls = String(body.class || '');
      if (!/^[A-Za-z0-9_ ]{3,20}$/.test(name)) return sendJson(res, 400, { error: 'nama karakter 3-20 karakter' });
      if (!CLASSES[cls]) return sendJson(res, 400, { error: 'kelas harus pendekar/dukun/pemburu' });
      const count = db.prepare('SELECT COUNT(*) AS n FROM characters WHERE user_id = ?').get(user.id).n;
      if (count >= 3) return sendJson(res, 409, { error: 'maksimal 3 karakter per akun' });
      if (db.prepare('SELECT id FROM characters WHERE name = ?').get(name)) return sendJson(res, 409, { error: 'nama karakter sudah dipakai' });
      const hp = CLASSES[cls].hp;
      const mp = CLASSES[cls].mp;
      const info = db.prepare(
        'INSERT INTO characters (user_id, name, class, hp, max_hp, mp, max_mp, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
      ).run(user.id, name, cls, hp, hp, mp, mp, now(), now());
      const c = db.prepare('SELECT * FROM characters WHERE id = ?').get(info.lastInsertRowid);
      return sendJson(res, 201, { character: publicChar(c) });
    }

    const charMatch = url.pathname.match(/^\/api\/characters\/(\d+)(\/save)?$/);
    if (charMatch) {
      const c = db.prepare('SELECT * FROM characters WHERE id = ? AND user_id = ?').get(Number(charMatch[1]), user.id);
      if (!c) return sendJson(res, 404, { error: 'karakter tidak ditemukan' });
      if (req.method === 'GET' && !charMatch[2]) return sendJson(res, 200, { character: publicChar(c) });
      if (req.method === 'DELETE' && !charMatch[2]) {
        db.prepare('DELETE FROM characters WHERE id = ?').run(c.id);
        return sendJson(res, 200, { ok: true });
      }
      if (req.method === 'PATCH' && charMatch[2]) {
        // Simpan data: server memvalidasi & meng-clamp semua nilai dari client.
        // (Level/xp/gold finalnya nanti hanya boleh diubah server lewat gameplay,
        //  bukan endpoint ini — lihat docs/ARCHITECTURE.md.)
        const body = await readJson(req);
        const posX = clamp(Number(body.pos_x ?? c.pos_x) || 0, 0, WORLD.width);
        const posY = clamp(Number(body.pos_y ?? c.pos_y) || 0, 0, WORLD.height);
        // HP hanya boleh turun lewat endpoint ini — heal hanya dari gameplay
        // server (potion/respawn/regen), bukan dari kiriman client.
        const hp = clamp(Math.round(Number(body.hp ?? c.hp) || c.hp), 0, Math.min(c.max_hp, c.hp));
        db.prepare('UPDATE characters SET pos_x = ?, pos_y = ?, hp = ?, updated_at = ? WHERE id = ?')
          .run(posX, posY, hp, now(), c.id);
        const updated = db.prepare('SELECT * FROM characters WHERE id = ?').get(c.id);
        return sendJson(res, 200, { character: publicChar(updated) });
      }
    }

    return sendJson(res, 404, { error: 'rute tidak ditemukan' });
  } catch (err) {
    console.error('[http]', err);
    return sendJson(res, 500, { error: 'kesalahan server' });
  }
});

// ---------- WebSocket authoritative ringan ----------
const players = new Map(); // characterId -> { ws, char, x, y, dir, lastMoveAt, chatTimes: [] }
const wss = new WebSocketServer({ server, path: '/ws' });

function broadcast(obj, exceptId = null) {
  const msg = JSON.stringify(obj);
  for (const [id, p] of players) {
    if (id !== exceptId && p.ws.readyState === p.ws.OPEN) p.ws.send(msg);
  }
}
const snapshot = (p) => ({
  characterId: p.char.id, name: p.char.name, class: p.char.class,
  level: p.char.level, xp: p.char.xp, xp_next: xpToNext(p.char.level),
  hp: p.char.hp, max_hp: p.char.max_hp, mp: p.char.mp ?? 0, max_mp: p.char.max_mp ?? 0,
  gold: p.char.gold,
  potions: p.char.potions ?? 1, x: p.x, y: p.y, dir: p.dir,
});
function persistPosition(p) {
  db.prepare('UPDATE characters SET pos_x = ?, pos_y = ?, updated_at = ? WHERE id = ?')
    .run(p.x, p.y, now(), p.char.id);
}
function persistStats(p) {
  const c = p.char;
  db.prepare(`UPDATE characters SET level = ?, xp = ?, hp = ?, max_hp = ?, mp = ?, max_mp = ?,
    gold = ?, potions = ?, pos_x = ?, pos_y = ?, updated_at = ? WHERE id = ?`)
    .run(c.level, c.xp, c.hp, c.max_hp, c.mp ?? 0, c.max_mp ?? 0, c.gold,
      c.potions ?? 1, p.x, p.y, now(), c.id);
}
function sendStats(p, extra = {}) {
  const msg = JSON.stringify({ type: 'player_stats', ...snapshot(p), ...extra });
  if (p.ws.readyState === p.ws.OPEN) p.ws.send(msg);
  broadcast({ type: 'player_hp', characterId: p.char.id, hp: p.char.hp, max_hp: p.char.max_hp, level: p.char.level }, p.char.id);
}
function gainXp(p, amount) {
  const c = p.char;
  c.xp += amount;
  let leveled = false;
  while (c.xp >= xpToNext(c.level)) {
    c.xp -= xpToNext(c.level);
    c.level += 1;
    c.max_hp += 12;
    c.hp = c.max_hp; // naik level = pulih penuh (reward yang terasa)
    c.max_mp = (c.max_mp ?? CLASSES[c.class].mp) + 6;
    c.mp = c.max_mp;
    leveled = true;
  }
  return leveled;
}

// ---------- musuh (FSM: idle/wander -> chase -> attack -> return -> dead) ----------
// Perception dibaca tiap tick server; aggro masuk di radius aggro, lepas di
// 1,6x radius / jarak dari rumah > 380 (hysteresis, anti flicker).
const enemies = new Map();
ENEMY_SPAWNS.forEach(([kind, x, y], i) => {
  const t = ENEMY_TYPES[kind];
  enemies.set(`e${i + 1}`, {
    id: `e${i + 1}`, kind, name: t.name, x, y, homeX: x, homeY: y,
    hp: t.hp, max_hp: t.hp, state: 'idle', targetId: null,
    wanderX: x, wanderY: y, nextWanderAt: 0, lastAttackAt: 0, respawnAt: 0,
  });
});
const enemySnapshot = (e) => ({
  id: e.id, kind: e.kind, name: e.name, x: Math.round(e.x), y: Math.round(e.y),
  hp: e.hp, max_hp: e.max_hp, state: e.state,
});

// ---------- quest ----------
function getQuest(characterId) {
  let row = db.prepare('SELECT * FROM quest_states WHERE character_id = ? AND quest_id = ?')
    .get(characterId, QUEST.id);
  if (!row) {
    db.prepare('INSERT INTO quest_states (character_id, quest_id, stage, progress, status, updated_at) VALUES (?, ?, 0, 0, ?, ?)')
      .run(characterId, QUEST.id, 'available', now());
    row = { stage: 0, progress: 0, status: 'available' };
  }
  const stageDef = QUEST.stages[row.stage] || null;
  return {
    id: QUEST.id, title: QUEST.title, stage: row.stage, progress: row.progress,
    status: row.status, need: stageDef ? stageDef.need : 0,
    label: row.status === 'done' ? 'Quest selesai. Desa aman kembali.'
      : row.status === 'available' ? 'Bicara dengan Tetua Wirya di alun-alun'
      : row.status === 'ready' ? 'Lapor ke Tetua Wirya'
      : stageDef.label,
  };
}
function saveQuest(characterId, q) {
  db.prepare(`INSERT INTO quest_states (character_id, quest_id, stage, progress, status, updated_at)
    VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT(character_id, quest_id) DO UPDATE SET
      stage = excluded.stage, progress = excluded.progress,
      status = excluded.status, updated_at = excluded.updated_at`)
    .run(characterId, QUEST.id, q.stage, q.progress, q.status, now());
}
function questOnKill(p, kind) {
  const q = getQuest(p.char.id);
  if (q.status !== 'active') return;
  const stageDef = QUEST.stages[q.stage];
  if (!stageDef || stageDef.target !== kind) return;
  q.progress += 1;
  if (q.progress >= stageDef.need) q.status = 'ready';
  saveQuest(p.char.id, q);
  p.ws.send(JSON.stringify({ type: 'quest_update', quest: getQuest(p.char.id) }));
}
// Pilihan dialog per status quest (D01-H14): tombol pertama menutup
// percakapan, tombol kedua bertanya (lore/tips, tanpa mengubah state).
const DIALOG_LORE = {
  lore_hutan: 'Hutan itu dulu tempat warga mencari kayu dan madu. Sejak tuyul-tuyul '
    + 'datang, gabah di lumbung hilang tiap malam dan warga takut masuk hutan.',
  lore_macan: 'Macan Kumbang itu hitam legam, matanya menyala di gelap. Ia memangsa '
    + 'ternak di tepi hutan. Dekati dari samping, dan jangan ragu minum potion.',
  lore_desa: 'Warga mulai berani membuka lumbung lagi dan anak-anak bermain di '
    + 'alun-alun. Semua berkat keberanianmu, Nak.',
  tips: 'Tuyul lincah tapi rapuh — serang saat ia mendekat. Macan jauh lebih kuat: '
    + 'jaga jarak, pukul lalu mundur. Potion jangan disimpan sampai sekarat.',
};
function dialogPayload(p, text, choices) {
  return JSON.stringify({
    type: 'dialog', npcId: 'tetua_wirya', name: 'Tetua Wirya', role: 'Tetua Desa',
    text, choices, quest: getQuest(p.char.id),
  });
}
function talkToNpc(p) {
  const q = getQuest(p.char.id);
  let text;
  let choices;
  if (q.status === 'available') {
    q.stage = 1; q.progress = 0; q.status = 'active'; saveQuest(p.char.id, q);
    text = 'Nak, tuyul-tuyul mengganggu hutan desa dan mencuri gabah warga. '
      + 'Kalahkan 5 Tuyul, lalu kembali padaku. Hati-hati, macan juga berkeliaran.';
    choices = [
      { id: 'accept', label: 'Siap, Tetua. Tuyul itu akan kubasmi.' },
      { id: 'lore_hutan', label: 'Sebenarnya ada apa di hutan desa?' },
    ];
  } else if (q.status === 'active') {
    const s = QUEST.stages[q.stage];
    text = `Tugasmu belum tuntas: ${s.label} (${q.progress}/${s.need}). Jaga dirimu, minum potion bila terluka.`;
    choices = [
      { id: 'ok', label: 'Baik, kulanjutkan tugasnya.' },
      { id: 'tips', label: 'Ada saran menghadapi mereka?' },
    ];
  } else if (q.status === 'ready') {
    const reward = QUEST.stages[q.stage].reward;
    p.char.gold += reward.gold;
    p.char.potions = (p.char.potions ?? 1) + reward.potions;
    const leveled = gainXp(p, reward.xp);
    if (q.stage >= 2) { q.stage = 3; q.status = 'done'; }
    else { q.stage += 1; q.progress = 0; q.status = 'active'; }
    saveQuest(p.char.id, q);
    persistStats(p);
    sendStats(p, { levelUp: leveled });
    text = q.status === 'done'
      ? `Luar biasa! Hutan desa aman kembali. Terimalah ${reward.gold} gold dan ${reward.potions} potion. Namamu akan dikenang warga.`
      : `Kerja bagus! Ini ${reward.gold} gold dan ${reward.potions} potion. Tapi Macan Kumbang masih mengancam — kalahkan 3 ekor, Nak.`;
    choices = [
      { id: 'thanks', label: 'Terima kasih, Tetua.' },
      q.status === 'done'
        ? { id: 'lore_desa', label: 'Bagaimana keadaan desa sekarang?' }
        : { id: 'lore_macan', label: 'Seberapa bahaya Macan Kumbang itu?' },
    ];
  } else {
    text = 'Desa berutang budi padamu. Istirahatlah di alun-alun, HP-mu pulih perlahan di sini.';
    choices = [
      { id: 'ok', label: 'Sampai jumpa, Tetua.' },
      { id: 'lore_desa', label: 'Bagaimana keadaan desa sekarang?' },
    ];
  }
  p.ws.send(dialogPayload(p, text, choices));
  p.ws.send(JSON.stringify({ type: 'quest_update', quest: getQuest(p.char.id) }));
}
function dialogChoice(p, choiceId) {
  const lore = DIALOG_LORE[String(choiceId || '')];
  if (lore) {
    p.ws.send(dialogPayload(p, lore, [{ id: 'close', label: 'Mengerti, Tetua.' }]));
  } else {
    // accept/ok/thanks/close (dan id tak dikenal): tutup percakapan.
    p.ws.send(JSON.stringify({ type: 'dialog_close' }));
  }
}
const sanitizeChat = (text) => String(text || '')
  .replace(/[\u0000-\u001f\u007f<>]/g, '')
  .trim()
  .slice(0, 200);

wss.on('connection', (ws) => {
  let me = null;
  const authTimeout = setTimeout(() => { if (!me) ws.close(4001, 'auth timeout'); }, 10_000);

  ws.on('message', (raw) => {
    let msg;
    try { msg = JSON.parse(raw.toString()); } catch { return; }

    if (!me) {
      if (msg.type !== 'auth') return ws.close(4002, 'auth dulu');
      const payload = verifyToken(msg.token);
      if (!payload) return ws.close(4003, 'token tidak valid');
      const c = db.prepare('SELECT * FROM characters WHERE id = ? AND user_id = ?')
        .get(Number(msg.characterId), payload.sub);
      if (!c) return ws.close(4004, 'karakter tidak ditemukan');
      const existing = players.get(c.id);
      if (existing) existing.ws.close(4005, 'login dari tempat lain');
      if (c.hp <= 0) { c.hp = c.max_hp; c.pos_x = PLAZA.x; c.pos_y = PLAZA.y; }
      me = {
        ws, char: c, x: c.pos_x, y: c.pos_y, dir: 'down', lastMoveAt: Date.now(),
        chatTimes: [], lastAttackAt: 0, lastPotionAt: 0, lastHurtAt: 0,
      };
      players.set(c.id, me);
      clearTimeout(authTimeout);
      ws.send(JSON.stringify({
        type: 'welcome',
        self: snapshot(me),
        players: [...players.values()].filter((p) => p !== me).map(snapshot),
        enemies: [...enemies.values()].filter((e) => e.state !== 'dead').map(enemySnapshot),
        npcs: NPCS,
        quest: getQuest(c.id),
        world: WORLD,
      }));
      broadcast({ type: 'player_joined', player: snapshot(me) }, c.id);
      return;
    }

    if (msg.type === 'move') {
      const t = Date.now();
      const dt = Math.max(0.001, (t - me.lastMoveAt) / 1000);
      const nx = clamp(Number(msg.x) || 0, 0, WORLD.width);
      const ny = clamp(Number(msg.y) || 0, 0, WORLD.height);
      const dist = Math.hypot(nx - me.x, ny - me.y);
      const maxDist = WORLD.maxSpeed * dt + 24; // slack kecil untuk jitter jaringan
      if (dist > maxDist) {
        // Gerak curang/teleport: tolak, koreksi posisi client ke posisi server.
        ws.send(JSON.stringify({ type: 'correction', x: me.x, y: me.y }));
        return;
      }
      me.x = nx; me.y = ny;
      me.dir = ['up', 'down', 'left', 'right'].includes(msg.dir) ? msg.dir : me.dir;
      me.lastMoveAt = t;
      broadcast({ type: 'player_moved', characterId: me.char.id, x: me.x, y: me.y, dir: me.dir }, me.char.id);
      return;
    }

    if (msg.type === 'chat') {
      const t = Date.now();
      me.chatTimes = me.chatTimes.filter((x) => t - x < 5000);
      if (me.chatTimes.length >= 5) {
        ws.send(JSON.stringify({ type: 'system', text: 'Terlalu cepat mengirim chat.' }));
        return;
      }
      const text = sanitizeChat(msg.text);
      if (!text) return;
      me.chatTimes.push(t);
      broadcast({ type: 'chat', characterId: me.char.id, name: me.char.name, text, at: now() });
      return;
    }

    if (msg.type === 'attack') {
      // Client hanya mengirim niat + target id; range/cooldown/damage server.
      const e = enemies.get(String(msg.enemyId || ''));
      const cls = CLASSES[me.char.class];
      const t = Date.now();
      if (!e || e.state === 'dead') {
        ws.send(JSON.stringify({ type: 'attack_rejected', reason: 'target tidak ada/sudah mati' }));
        return;
      }
      if (t - me.lastAttackAt < cls.cooldownMs) {
        ws.send(JSON.stringify({ type: 'attack_rejected', reason: 'cooldown' }));
        return;
      }
      const dist = Math.hypot(e.x - me.x, e.y - me.y);
      if (dist > cls.range + 14) {
        ws.send(JSON.stringify({ type: 'attack_rejected', reason: 'di luar jangkauan', dist: Math.round(dist), range: cls.range }));
        return;
      }
      me.lastAttackAt = t;
      const atk = cls.atk + (me.char.level - 1) * 2;
      const { dmg, crit } = rollDamage(atk, ENEMY_TYPES[e.kind].def);
      e.hp = Math.max(0, e.hp - dmg);
      e.targetId = me.char.id;
      if (e.state === 'idle' || e.state === 'wander' || e.state === 'return') e.state = 'chase';
      broadcast({
        type: 'combat', attacker: 'player', characterId: me.char.id, enemyId: e.id,
        damage: dmg, crit, targetHp: e.hp, targetMaxHp: e.max_hp, x: Math.round(e.x), y: Math.round(e.y),
      });
      if (e.hp <= 0) {
        e.state = 'dead';
        e.respawnAt = t + ENEMY_TYPES[e.kind].respawnMs;
        e.targetId = null;
        const goldGain = ENEMY_TYPES[e.kind].gold[0]
          + Math.floor(Math.random() * (ENEMY_TYPES[e.kind].gold[1] - ENEMY_TYPES[e.kind].gold[0] + 1));
        me.char.gold += goldGain;
        const leveled = gainXp(me, ENEMY_TYPES[e.kind].xp);
        persistStats(me);
        broadcast({
          type: 'enemy_died', enemyId: e.id, kind: e.kind, killerId: me.char.id,
          xp: ENEMY_TYPES[e.kind].xp, gold: goldGain, x: Math.round(e.x), y: Math.round(e.y),
        });
        sendStats(me, { levelUp: leveled });
        questOnKill(me, e.kind);
      }
      return;
    }

    if (msg.type === 'talk_npc' || msg.type === 'dialog_choice') {
      const npc = NPCS.find((n) => n.id === String(msg.npcId || ''));
      if (!npc || Math.hypot(npc.x - me.x, npc.y - me.y) > 110) {
        ws.send(JSON.stringify({ type: 'system', text: 'Terlalu jauh dari NPC.' }));
        return;
      }
      if (msg.type === 'talk_npc') talkToNpc(me);
      else dialogChoice(me, msg.choiceId);
      return;
    }

    if (msg.type === 'use_potion') {
      const t = Date.now();
      if (t - me.lastPotionAt < 1000) return;
      if ((me.char.potions ?? 0) <= 0) {
        ws.send(JSON.stringify({ type: 'system', text: 'Potion habis. Selesaikan quest Tetua untuk dapat lagi.' }));
        return;
      }
      if (me.char.hp >= me.char.max_hp) {
        ws.send(JSON.stringify({ type: 'system', text: 'HP sudah penuh.' }));
        return;
      }
      me.lastPotionAt = t;
      me.char.potions -= 1;
      me.char.hp = Math.min(me.char.max_hp, me.char.hp + Math.round(me.char.max_hp * 0.4));
      persistStats(me);
      sendStats(me, { healed: true });
      return;
    }

    if (msg.type === 'ping') ws.send(JSON.stringify({ type: 'pong', at: Date.now() }));
  });

  ws.on('close', () => {
    clearTimeout(authTimeout);
    if (me && players.get(me.char.id) === me) {
      persistPosition(me);
      players.delete(me.char.id);
      broadcast({ type: 'player_left', characterId: me.char.id });
    }
  });
});

// ---------- tick dunia: AI musuh + regen (5x/detik) ----------
function killPlayer(p) {
  const goldLost = Math.floor(p.char.gold * 0.1);
  p.char.gold -= goldLost;
  p.char.hp = p.char.max_hp;
  p.char.mp = p.char.max_mp ?? p.char.mp;
  p.x = PLAZA.x; p.y = PLAZA.y;
  for (const e of enemies.values()) if (e.targetId === p.char.id) { e.targetId = null; e.state = 'return'; }
  persistStats(p);
  broadcast({ type: 'player_died', characterId: p.char.id, goldLost, x: p.x, y: p.y });
  broadcast({ type: 'player_moved', characterId: p.char.id, x: p.x, y: p.y, dir: 'down' }, p.char.id);
  sendStats(p, { died: true, goldLost });
}
setInterval(() => {
  const t = Date.now();
  const dt = 0.2;
  let anyEnemyMoved = false;
  for (const e of enemies.values()) {
    const type = ENEMY_TYPES[e.kind];
    if (e.state === 'dead') {
      if (t >= e.respawnAt) {
        e.hp = e.max_hp; e.x = e.homeX; e.y = e.homeY; e.state = 'idle'; e.targetId = null;
        broadcast({ type: 'enemy_spawned', enemy: enemySnapshot(e) });
      }
      continue;
    }
    // perception: pemain terdekat
    let nearest = null; let nearestDist = Infinity;
    for (const p of players.values()) {
      const d = Math.hypot(p.x - e.x, p.y - e.y);
      if (d < nearestDist) { nearestDist = d; nearest = p; }
    }
    const homeDist = Math.hypot(e.homeX - e.x, e.homeY - e.y);
    if ((e.state === 'idle' || e.state === 'wander') && nearest && nearestDist <= type.aggro) {
      e.state = 'chase'; e.targetId = nearest.char.id;
    }
    if (e.state === 'chase' || e.state === 'attack') {
      const target = e.targetId != null ? players.get(e.targetId) : null;
      if (!target || homeDist > 380 || Math.hypot(target.x - e.x, target.y - e.y) > type.aggro * 1.7) {
        e.state = 'return'; e.targetId = null;
      } else {
        const d = Math.hypot(target.x - e.x, target.y - e.y);
        if (d <= 48) {
          e.state = 'attack';
          if (t - e.lastAttackAt >= 1200) {
            e.lastAttackAt = t;
            const { dmg, crit } = rollDamage(type.atk, CLASSES[target.char.class].def);
            target.char.hp = Math.max(0, target.char.hp - dmg);
            target.lastHurtAt = t;
            broadcast({
              type: 'combat', attacker: 'enemy', enemyId: e.id, characterId: target.char.id,
              damage: dmg, crit, targetHp: target.char.hp, targetMaxHp: target.char.max_hp,
              x: Math.round(target.x), y: Math.round(target.y),
            });
            if (target.char.hp <= 0) killPlayer(target);
            else { persistStats(target); sendStats(target); }
          }
        } else {
          e.state = 'chase';
          e.x += (target.x - e.x) / d * type.speed * dt;
          e.y += (target.y - e.y) / d * type.speed * dt;
          anyEnemyMoved = true;
        }
      }
    } else if (e.state === 'return') {
      const d = Math.hypot(e.homeX - e.x, e.homeY - e.y);
      if (d < 8) { e.state = 'idle'; e.hp = Math.min(e.max_hp, e.hp + 5); }
      else {
        e.x += (e.homeX - e.x) / d * type.speed * dt;
        e.y += (e.homeY - e.y) / d * type.speed * dt;
        anyEnemyMoved = true;
      }
    } else {
      // idle/wander di sekitar rumah
      if (t >= e.nextWanderAt) {
        e.nextWanderAt = t + 2500 + Math.random() * 2500;
        e.wanderX = e.homeX + (Math.random() * 140 - 70);
        e.wanderY = e.homeY + (Math.random() * 140 - 70);
        e.state = 'wander';
      }
      const d = Math.hypot(e.wanderX - e.x, e.wanderY - e.y);
      if (d > 6) {
        e.x += (e.wanderX - e.x) / d * type.speed * 0.35 * dt;
        e.y += (e.wanderY - e.y) / d * type.speed * 0.35 * dt;
        anyEnemyMoved = true;
      } else e.state = 'idle';
    }
  }
  if (anyEnemyMoved && players.size) {
    broadcast({
      type: 'enemies_state',
      enemies: [...enemies.values()].filter((e) => e.state !== 'dead').map(enemySnapshot),
    });
  }
  // regen HP di luar combat (tidak diserang 5 detik): +5/detik.
  // Regen MP selalu +5/detik (konsumsi MP skill menyusul sistem skill).
  for (const p of players.values()) {
    let changed = false;
    if (p.char.hp > 0 && p.char.hp < p.char.max_hp && t - (p.lastHurtAt || 0) > 5000) {
      p.char.hp = Math.min(p.char.max_hp, p.char.hp + 1);
      changed = p.char.hp % 5 === 0 || p.char.hp >= p.char.max_hp;
    }
    if (p.char.hp > 0 && (p.char.mp ?? 0) < (p.char.max_mp ?? 0)) {
      p.char.mp = Math.min(p.char.max_mp, p.char.mp + 1);
      changed = changed || p.char.mp % 5 === 0 || p.char.mp >= p.char.max_mp;
    }
    if (changed) { persistStats(p); sendStats(p); }
  }
}, 200).unref();

// heartbeat: putus koneksi mati
setInterval(() => {
  for (const p of players.values()) {
    if (p.ws.readyState === p.ws.OPEN) p.ws.ping();
  }
}, 30_000).unref();

server.listen(PORT, () => {
  console.log(`[server] Mystic Nusa MMORPG backend jalan di http://localhost:${PORT} (WS: ws://localhost:${PORT}/ws)`);
});
