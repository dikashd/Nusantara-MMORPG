// Test combat/quest authoritative: serang luar jangkauan ditolak, ambil quest
// Tetua, bunuh 5 Tuyul (respawn), lapor & terima reward, potion, mati oleh
// Macan -> respawn alun-alun. Lebih lama dari smoke.mjs (~1-2 menit).
// Jalankan server dulu, lalu: BASE=http://localhost:18080 node test/combat.mjs
import WebSocket from 'ws';

const BASE = process.env.BASE || 'http://localhost:8080';
const WSURL = BASE.replace(/^http/, 'ws') + '/ws';
let passed = 0, failed = 0;
function check(name, cond, extra = '') {
  if (cond) { passed++; console.log(`PASS ${name}`); }
  else { failed++; console.log(`FAIL ${name} ${extra}`); }
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function api(method, path, body, token) {
  const res = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, json: await res.json().catch(() => ({})) };
}

class Client {
  constructor(ws, welcome) {
    this.ws = ws; this.welcome = welcome;
    this.pos = { x: welcome.self.x, y: welcome.self.y };
    this.stats = { ...welcome.self };
    this.quest = welcome.quest;
    this.enemies = new Map(welcome.enemies.map((e) => [e.id, e]));
    this.inbox = []; this.waiters = [];
    ws.on('message', (raw) => {
      const m = JSON.parse(raw.toString());
      this.inbox.push(m);
      if (m.type === 'enemies_state') for (const e of m.enemies) this.enemies.set(e.id, e);
      if (m.type === 'enemy_spawned') this.enemies.set(m.enemy.id, m.enemy);
      if (m.type === 'enemy_died') this.enemies.delete(m.enemyId);
      if (m.type === 'player_stats') this.stats = { ...this.stats, ...m };
      if (m.type === 'quest_update') this.quest = m.quest;
      if (m.type === 'dialog') this.quest = m.quest;
      if (m.type === 'correction') this.pos = { x: m.x, y: m.y };
      if (m.type === 'player_died') this.pos = { x: m.x, y: m.y };
      for (let i = this.waiters.length - 1; i >= 0; i--) {
        if (this.waiters[i].pred(m)) { this.waiters[i].resolve(m); this.waiters.splice(i, 1); }
      }
    });
  }
  send(obj) { this.ws.send(JSON.stringify(obj)); }
  waitFor(pred, timeoutMs = 15000) {
    const found = this.inbox.find(pred);
    if (found) return Promise.resolve(found);
    return new Promise((resolve, reject) => {
      const w = { pred, resolve };
      this.waiters.push(w);
      setTimeout(() => reject(new Error('timeout menunggu pesan WS')), timeoutMs);
    });
  }
  async walkTo(tx, ty, stopDist = 40) {
    for (let i = 0; i < 200; i++) {
      const dx = tx - this.pos.x, dy = ty - this.pos.y;
      const d = Math.hypot(dx, dy);
      if (d <= stopDist) return;
      const step = Math.min(55, d);
      this.pos = { x: this.pos.x + dx / d * step, y: this.pos.y + dy / d * step };
      this.send({ type: 'move', x: Math.round(this.pos.x), y: Math.round(this.pos.y), dir: 'right' });
      await sleep(260);
    }
    throw new Error('walkTo tidak sampai');
  }
  nearestEnemy(kind) {
    let best = null, bd = Infinity;
    for (const e of this.enemies.values()) {
      if (e.kind !== kind) continue;
      const d = Math.hypot(e.x - this.pos.x, e.y - this.pos.y);
      if (d < bd) { bd = d; best = e; }
    }
    return best;
  }
}
function connect(token, characterId) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(WSURL);
    const early = [];
    ws.on('message', (raw) => {
      const m = JSON.parse(raw.toString());
      if (m.type === 'welcome') resolve(new Client(ws, m));
      else early.push(m);
    });
    ws.on('error', reject);
    ws.on('open', () => ws.send(JSON.stringify({ type: 'auth', token, characterId })));
  });
}

async function main() {
  const stamp = Date.now().toString(36);
  const reg = await api('POST', '/api/auth/register', { username: `juang_${stamp}`, email: 'j@example.com', password: 'rahasia123' });
  const token = reg.json.token;
  const char = await api('POST', '/api/characters', { name: `Juang${stamp}`, class: 'pendekar' }, token);
  const c = await connect(token, char.json.character.id);

  check('welcome berisi musuh (tuyul/hantu/macan)', ['tuyul', 'hantu', 'macan'].every((k) => c.welcome.enemies.some((e) => e.kind === k)));
  check('welcome berisi NPC Tetua + quest available', c.welcome.npcs.some((n) => n.id === 'tetua_wirya') && c.quest.status === 'available');

  // serang dari jauh -> ditolak server
  const farMacan = c.nearestEnemy('macan');
  c.send({ type: 'attack', enemyId: farMacan.id });
  const rejected = await c.waitFor((m) => m.type === 'attack_rejected');
  check('serang di luar jangkauan ditolak', /jangkauan/.test(rejected.reason), JSON.stringify(rejected));

  // ambil quest dari Tetua (884,532; spawn 800,600 sudah dalam 110px)
  c.send({ type: 'talk_npc', npcId: 'tetua_wirya' });
  const dialog = await c.waitFor((m) => m.type === 'dialog');
  check('dialog Tetua + quest aktif tahap 1', dialog.name === 'Tetua Wirya' && c.quest.status === 'active' && c.quest.stage === 1, JSON.stringify(c.quest));

  // pilihan dialog (D01-H14): accept + tanya lore, lore tak mengubah quest
  check('dialog membawa role + 2 pilihan (accept/lore)',
    dialog.role === 'Tetua Desa' && Array.isArray(dialog.choices)
    && dialog.choices.map((x) => x.id).join(',') === 'accept,lore_hutan',
    JSON.stringify(dialog.choices));
  c.inbox.length = 0;
  c.send({ type: 'dialog_choice', npcId: 'tetua_wirya', choiceId: 'lore_hutan' });
  const lore = await c.waitFor((m) => m.type === 'dialog');
  check('pilihan lore -> dialog lanjutan, quest tetap aktif tahap 1',
    lore.text !== dialog.text && lore.choices[0].id === 'close'
    && c.quest.status === 'active' && c.quest.stage === 1,
    JSON.stringify({ text: lore.text, quest: c.quest }));
  c.inbox.length = 0;
  c.send({ type: 'dialog_choice', npcId: 'tetua_wirya', choiceId: 'close' });
  await c.waitFor((m) => m.type === 'dialog_close');
  check('pilihan close -> dialog_close dari server', true);

  // bunuh tuyul sampai quest ready (5 ekor, respawn 8 dtk di titik yang sama)
  const goldBefore = c.stats.gold;
  let kills = 0;
  const deadline = Date.now() + 150000;
  while (c.quest.status !== 'ready' && Date.now() < deadline) {
    const tuyul = c.nearestEnemy('tuyul');
    if (!tuyul) { await sleep(1000); continue; }
    const d = Math.hypot(tuyul.x - c.pos.x, tuyul.y - c.pos.y);
    if (d > 60) { await c.walkTo(tuyul.x, tuyul.y, 45); continue; }
    if (c.stats.hp < 45 && c.stats.potions > 0) { c.send({ type: 'use_potion' }); await sleep(600); }
    const before = c.inbox.filter((m) => m.type === 'enemy_died').length;
    c.send({ type: 'attack', enemyId: tuyul.id });
    await sleep(720);
    kills = c.inbox.filter((m) => m.type === 'enemy_died' && m.kind === 'tuyul').length;
    if (kills > before) console.log(`  tuyul mati ${kills}/5, quest=${c.quest.progress}/${c.quest.need} hp=${c.stats.hp}`);
  }
  check('5 Tuyul kalah, quest ready', c.quest.status === 'ready' && kills >= 5, JSON.stringify(c.quest));
  check('XP+gold dari kill masuk stats', c.stats.gold > goldBefore && (c.stats.level > 1 || c.stats.xp > 0),
    JSON.stringify({ gold: c.stats.gold, xp: c.stats.xp, level: c.stats.level }));

  // lapor ke Tetua -> reward + tahap 2
  const potionsBefore = c.stats.potions;
  await c.walkTo(884, 532, 60);
  c.inbox.length = 0;
  c.send({ type: 'talk_npc', npcId: 'tetua_wirya' });
  await c.waitFor((m) => m.type === 'dialog');
  await sleep(300);
  check('reward quest: potion +1, lanjut tahap 2 (macan)', c.stats.potions === potionsBefore + 1
    && c.quest.stage === 2 && c.quest.status === 'active',
    JSON.stringify({ potions: c.stats.potions, quest: c.quest }));

  // potion menyembuhkan (turunkan HP dulu lewat macan, lalu minum)
  let macan = c.nearestEnemy('macan');
  await c.walkTo(macan.x, macan.y, 40);
  const hurt = await c.waitFor((m) => m.type === 'combat' && m.attacker === 'enemy', 20000).catch(() => null);
  check('musuh menyerang balik (damage server)', !!hurt && hurt.damage > 0, JSON.stringify(hurt));
  await sleep(1500);
  const hpBeforePotion = c.stats.hp;
  if (hpBeforePotion < c.stats.max_hp && c.stats.potions > 0) {
    c.send({ type: 'use_potion' });
    await sleep(600);
    check('potion menyembuhkan + berkurang', c.stats.hp > hpBeforePotion, `${hpBeforePotion} -> ${c.stats.hp}`);
  } else {
    check('potion menyembuhkan + berkurang', false, `hp=${hpBeforePotion}/${c.stats.max_hp} potions=${c.stats.potions}`);
  }

  // diam di dekat macan sampai mati -> respawn alun-alun, gold berkurang 10%
  const goldBeforeDeath = c.stats.gold;
  const died = await c.waitFor((m) => m.type === 'player_died', 90000).catch(() => null);
  check('mati -> respawn alun-alun + gold hilang sebagian', !!died && died.x === 800 && died.y === 600
    && died.goldLost === Math.floor(goldBeforeDeath * 0.1),
    JSON.stringify({ died, goldBeforeDeath }));
  await sleep(400);
  check('setelah respawn HP penuh', c.stats.hp === c.stats.max_hp, JSON.stringify(c.stats));

  // data tersimpan di DB
  const fetched = await api('GET', `/api/characters/${char.json.character.id}`, null, token);
  check('level/xp/gold/potions tersimpan di DB', fetched.json.character.gold === c.stats.gold
    && fetched.json.character.level === c.stats.level
    && fetched.json.character.potions === c.stats.potions,
    JSON.stringify(fetched.json.character));

  c.ws.close();
  console.log(`\nHasil: ${passed} PASS, ${failed} FAIL`);
  process.exit(failed ? 1 : 0);
}
main().catch((err) => { console.error('ERROR', err); process.exit(1); });
