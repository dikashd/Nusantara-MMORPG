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

// ---------- dunia ----------
export const WORLD = { width: 1600, height: 1200, maxSpeed: 230 }; // px, px/detik
const CLASSES = {
  pendekar: { hp: 140 },
  dukun: { hp: 90 },
  pemburu: { hp: 110 },
};

// ---------- db ----------
const db = new DatabaseSync(DB_PATH);
db.exec(fs.readFileSync(path.join(__dirname, '..', 'schema.sql'), 'utf8'));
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
  hp: c.hp, max_hp: c.max_hp, gold: c.gold, pos_x: c.pos_x, pos_y: c.pos_y,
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
      const info = db.prepare(
        'INSERT INTO characters (user_id, name, class, hp, max_hp, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)'
      ).run(user.id, name, cls, hp, hp, now(), now());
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
        const hp = clamp(Math.round(Number(body.hp ?? c.hp) || c.hp), 0, c.max_hp);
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
  level: p.char.level, hp: p.char.hp, max_hp: p.char.max_hp, x: p.x, y: p.y, dir: p.dir,
});
function persistPosition(p) {
  db.prepare('UPDATE characters SET pos_x = ?, pos_y = ?, updated_at = ? WHERE id = ?')
    .run(p.x, p.y, now(), p.char.id);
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
      me = { ws, char: c, x: c.pos_x, y: c.pos_y, dir: 'down', lastMoveAt: Date.now(), chatTimes: [] };
      players.set(c.id, me);
      clearTimeout(authTimeout);
      ws.send(JSON.stringify({
        type: 'welcome',
        self: snapshot(me),
        players: [...players.values()].filter((p) => p !== me).map(snapshot),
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

// heartbeat: putus koneksi mati
setInterval(() => {
  for (const p of players.values()) {
    if (p.ws.readyState === p.ws.OPEN) p.ws.ping();
  }
}, 30_000).unref();

server.listen(PORT, () => {
  console.log(`[server] Mystic Nusa MMORPG backend jalan di http://localhost:${PORT} (WS: ws://localhost:${PORT}/ws)`);
});
