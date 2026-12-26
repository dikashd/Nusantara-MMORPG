// Smoke test end-to-end backend: register -> login -> karakter -> save ->
// 2 client WebSocket join/gerak/chat -> teleport curang ditolak.
// Jalankan server dulu (PORT & DB_PATH bebas), lalu: BASE=http://localhost:18080 node test/smoke.mjs
import WebSocket from 'ws';

const BASE = process.env.BASE || 'http://localhost:8080';
const WSURL = BASE.replace(/^http/, 'ws') + '/ws';
let passed = 0, failed = 0;
function check(name, cond, extra = '') {
  if (cond) { passed++; console.log(`PASS ${name}`); }
  else { failed++; console.log(`FAIL ${name} ${extra}`); }
}
async function api(method, path, body, token) {
  const res = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, json: await res.json().catch(() => ({})) };
}
function wsClient(token, characterId) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(WSURL);
    const inbox = [];
    const waiters = [];
    ws.on('message', (raw) => {
      const msg = JSON.parse(raw.toString());
      inbox.push(msg);
      for (let i = waiters.length - 1; i >= 0; i--) {
        if (waiters[i].pred(msg)) { waiters[i].resolve(msg); waiters.splice(i, 1); }
      }
    });
    ws.on('error', reject);
    ws.on('open', () => ws.send(JSON.stringify({ type: 'auth', token, characterId })));
    const waitFor = (pred, timeoutMs = 4000) => new Promise((res, rej) => {
      const found = inbox.find(pred);
      if (found) return res(found);
      const w = { pred, resolve: res };
      waiters.push(w);
      setTimeout(() => rej(new Error('timeout menunggu pesan WS')), timeoutMs);
    });
    waitFor((m) => m.type === 'welcome').then((welcome) => resolve({ ws, welcome, waitFor })).catch(reject);
  });
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const stamp = Date.now().toString(36);

async function main() {
  const health = await api('GET', '/api/health');
  check('health', health.status === 200 && health.json.ok === true);

  // --- akun A ---
  const regA = await api('POST', '/api/auth/register', { username: `alice_${stamp}`, email: 'alice@example.com', password: 'rahasia123' });
  check('register A', regA.status === 201 && !!regA.json.token, JSON.stringify(regA.json));
  check('email kembali utuh (enkripsi at-rest transparan)', regA.json.user?.email === 'alice@example.com');
  const dup = await api('POST', '/api/auth/register', { username: `alice_${stamp}`, email: 'x@example.com', password: 'rahasia123' });
  check('register duplikat ditolak 409', dup.status === 409);
  const badLogin = await api('POST', '/api/auth/login', { username: `alice_${stamp}`, password: 'salah-password' });
  check('login password salah 401', badLogin.status === 401);
  const loginA = await api('POST', '/api/auth/login', { username: `alice_${stamp}`, password: 'rahasia123' });
  check('login A', loginA.status === 200 && !!loginA.json.token);
  const tokenA = loginA.json.token;

  const me = await api('GET', '/api/me', null, tokenA);
  check('GET /api/me', me.status === 200 && me.json.user.username === `alice_${stamp}`);
  const noAuth = await api('GET', '/api/me');
  check('tanpa token 401', noAuth.status === 401);

  const charA = await api('POST', '/api/characters', { name: `Arka${stamp}`, class: 'pendekar' }, tokenA);
  check('buat karakter A', charA.status === 201 && charA.json.character.max_hp === 140, JSON.stringify(charA.json));

  // --- akun B ---
  const regB = await api('POST', '/api/auth/register', { username: `bima_${stamp}`, email: 'bima@example.com', password: 'rahasia456' });
  const tokenB = regB.json.token;
  const charB = await api('POST', '/api/characters', { name: `Sinta${stamp}`, class: 'dukun' }, tokenB);
  check('buat karakter B', charB.status === 201 && charB.json.character.max_hp === 90);
  check('MP awal per kelas (pendekar 50, dukun 100, penuh)', charA.json.character.mp === 50 && charA.json.character.max_mp === 50 && charB.json.character.mp === 100 && charB.json.character.max_mp === 100, JSON.stringify({a: charA.json.character, b: charB.json.character}));

  // --- save & ambil lagi (clamp posisi di luar dunia) ---
  const idA = charA.json.character.id;
  const saved = await api('PATCH', `/api/characters/${idA}/save`, { pos_x: 99999, pos_y: 640, hp: 99999 }, tokenA);
  check('save ter-clamp server', saved.json.character.pos_x === 1600 && saved.json.character.hp === 140, JSON.stringify(saved.json.character));
  await api('PATCH', `/api/characters/${idA}/save`, { pos_x: 800, pos_y: 600, hp: 140 }, tokenA);
  const fetched = await api('GET', `/api/characters/${idA}`, null, tokenA);
  check('ambil karakter tersimpan', fetched.json.character.pos_x === 800 && fetched.json.character.pos_y === 600);
  const steal = await api('GET', `/api/characters/${idA}`, null, tokenB);
  check('karakter orang lain tidak bisa diakses (404)', steal.status === 404);

  // --- WebSocket: dua pemain ---
  const a = await wsClient(tokenA, idA);
  check('WS A welcome + posisi spawn dari save', a.welcome.self.x === 800 && a.welcome.self.y === 600);
  check('welcome self membawa mp/max_mp', a.welcome.self.mp === 50 && a.welcome.self.max_mp === 50, JSON.stringify(a.welcome.self));
  const b = await wsClient(tokenB, charB.json.character.id);
  check('WS B melihat A di daftar pemain', b.welcome.players.some((p) => p.characterId === idA));
  const joined = await a.waitFor((m) => m.type === 'player_joined' && m.player.characterId === charB.json.character.id);
  check('A menerima player_joined B', !!joined);

  // gerak sah A (kecil, sesuai kecepatan) -> B menerima
  await sleep(300);
  a.ws.send(JSON.stringify({ type: 'move', x: 830, y: 600, dir: 'right' }));
  const moved = await b.waitFor((m) => m.type === 'player_moved' && m.characterId === idA && m.x === 830);
  check('gerak A tersinkron ke B', !!moved);

  // teleport curang -> correction, posisi server tidak berubah
  a.ws.send(JSON.stringify({ type: 'move', x: 100, y: 100, dir: 'left' }));
  const correction = await a.waitFor((m) => m.type === 'correction');
  check('teleport ditolak + correction ke posisi server', correction.x === 830 && correction.y === 600, JSON.stringify(correction));

  // chat A -> B menerima, tag HTML dibersihkan
  a.ws.send(JSON.stringify({ type: 'chat', text: 'Halo <b>dunia</b>!' }));
  const chat = await b.waitFor((m) => m.type === 'chat' && m.characterId === idA);
  check('chat terkirim & tersanitasi', chat.text === 'Halo b dunia /b!' || !chat.text.includes('<'), chat.text);

  // posisi A tersimpan saat disconnect
  a.ws.close();
  const left = await b.waitFor((m) => m.type === 'player_left' && m.characterId === idA);
  check('B menerima player_left A', !!left);
  await sleep(200);
  const afterDc = await api('GET', `/api/characters/${idA}`, null, tokenA);
  check('posisi tersimpan di DB setelah disconnect', afterDc.json.character.pos_x === 830, JSON.stringify(afterDc.json.character));
  b.ws.close();

  console.log(`\nHasil: ${passed} PASS, ${failed} FAIL`);
  process.exit(failed ? 1 : 0);
}
main().catch((err) => { console.error('ERROR', err); process.exit(1); });
