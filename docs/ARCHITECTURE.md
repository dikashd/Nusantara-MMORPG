# Arsitektur Mystic Nusa MMORPG

MVP+: login/register, buat karakter, gerak online tersinkron, chat, simpan data,
combat melawan musuh (Tuyul/Hantu/Macan), quest berantai NPC, XP/level/gold/potion.
Satu project Godot 4 (GDScript) untuk **Web + Android + iOS**; backend Node.js
di subdomain domain Mystic Nusa.

```
┌─────────────────────────────┐        HTTPS / WSS         ┌──────────────────────────────┐
│ Client Godot 4 (GDScript)   │ ─────────────────────────► │ Reverse proxy (TLS)          │
│ - Web (HTML5/WebAssembly)   │                            │ api.mystical-nusa.web.id     │
│ - Android / iOS             │                            │   └─► Node.js backend :8080  │
│ game.mystical-nusa.web.id   │                            │        ├─ REST API           │
│ (file statis hasil export)  │                            │        ├─ WebSocket /ws      │
└─────────────────────────────┘                            │        └─ SQLite → PostgreSQL│
                                                           └──────────────────────────────┘
```

## Kenapa begini

- **Godot + GDScript**: export Web hanya mendukung GDScript (bukan C# di Godot 4).
  Preset Web memakai **single-thread** (`variant/thread_support=false`) supaya
  tidak wajib header COOP/COEP; bila nanti butuh thread, aktifkan header
  `Cross-Origin-Opener-Policy: same-origin` dan
  `Cross-Origin-Embedder-Policy: require-corp` di hosting web.
- **WebSocket, bukan UDP/ENet**: browser tidak bisa UDP. WebSocket (WSS)
  jalan di web dan mobile dengan jalur yang sama.
- **Server authoritative**: client mengirim niat (gerak/serang/bicara/minum
  potion); server memvalidasi kecepatan maksimum (230 px/detik + slack
  jitter), batas dunia, jangkauan + cooldown serangan, dan menghitung
  damage/HP/XP/gold/quest. Teleport ditolak dengan pesan `correction`.
  Posisi + stat tersimpan ke DB saat berubah dan saat disconnect.
- **Combat**: damage formula rasio `atk * 50/(50+def)`, variansi ±10%,
  kritis 10% x1,6 — musuh normal mati 2-4 pukulan selevel, def tidak pernah
  membuat kebal. Kelas beda jangkauan/cooldown (Pendekar dekat-cepat,
  Dukun/Pemburu jarak jauh). Mati = respawn alun-alun, gold -10%.
- **AI musuh (FSM di server, tick 5x/detik)**: idle/wander -> chase (aggro
  radius) -> attack (cooldown 1,2 dtk) -> return (leash 380px / target
  menjauh 1,7x aggro, hysteresis anti-flicker) -> dead -> respawn timer.
  Zona: hutan utara/barat (Tuyul/Macan), reruntuhan tenggara (Hantu/Macan).
- **Quest**: Tetua Wirya di alun-alun, berantai 2 tahap (5 Tuyul -> 3 Macan),
  status + counter objektif tersimpan per karakter (`quest_states`), reward
  XP/gold/potion hanya diberikan server saat lapor.

## Alur auth

1. `POST /api/auth/register` `{username, email, password}` → `{token, user}`
2. `POST /api/auth/login` `{username, password}` → `{token, user}`
3. Request berikutnya: header `Authorization: Bearer <token>`.
4. WebSocket: konek ke `/ws`, kirim pesan pertama
   `{"type":"auth","token":"...","characterId":123}` dalam 10 detik.

Token adalah JWT HS256 (secret dari env `JWT_SECRET`, masa berlaku
`TOKEN_TTL_SECONDS`, default 7 hari). Client menyimpan token **hanya di
memori** selama sesi (tidak ditulis ke disk) — konsekuensinya pemain login
lagi setiap membuka game; penyimpanan token persisten yang aman per platform
adalah pekerjaan lanjutan.

## REST API

| Method | Rute | Keterangan |
|---|---|---|
| GET | `/api/health` | status + jumlah pemain online |
| POST | `/api/auth/register` | daftar (rate-limit per IP) |
| POST | `/api/auth/login` | login (rate-limit per IP) |
| GET | `/api/me` | profil user dari token |
| GET | `/api/characters` | daftar karakter milik user |
| POST | `/api/characters` | buat karakter `{name, class}` (maks. 3/akun) |
| GET | `/api/characters/:id` | satu karakter (hanya milik sendiri) |
| PATCH | `/api/characters/:id/save` | simpan `pos_x/pos_y/hp` (server clamp) |
| DELETE | `/api/characters/:id` | hapus karakter |

Kelas: `pendekar` (HP 140, ATK 16, DEF 6, jangkauan 78), `dukun` (90/20/3/160),
`pemburu` (110/18/4/190). XP ke level berikut: `40*L + 20*L^2`.

Catatan anti-cheat: endpoint save sengaja **hanya** menerima posisi + HP,
meng-clamp posisi, dan HP hanya boleh turun (heal hanya dari gameplay
server). Level/XP/gold/potion tidak bisa diubah lewat API — hanya berubah
lewat combat/quest yang dihitung server, bukan dari client.

## Protokol WebSocket (JSON)

Client → server:

```json
{"type":"auth","token":"<jwt>","characterId":1}
{"type":"move","x":830,"y":600,"dir":"right"}
{"type":"chat","text":"Halo!"}
{"type":"attack","enemyId":"e2"}
{"type":"talk_npc","npcId":"tetua_wirya"}
{"type":"use_potion"}
{"type":"ping"}
```

Server → client:

```json
{"type":"welcome","self":{...},"players":[...],"enemies":[...],"npcs":[...],"quest":{...},"world":{"width":1600,"height":1200,"maxSpeed":230}}
{"type":"enemies_state","enemies":[...]}
{"type":"enemy_spawned","enemy":{...}}
{"type":"enemy_died","enemyId":"e2","kind":"tuyul","killerId":1,"xp":18,"gold":11,"x":1150,"y":250}
{"type":"combat","attacker":"player","characterId":1,"enemyId":"e2","damage":16,"crit":false,"targetHp":20,"targetMaxHp":36,"x":1150,"y":250}
{"type":"combat","attacker":"enemy","enemyId":"e9","characterId":1,"damage":11,"crit":false,"targetHp":129,"targetMaxHp":140,"x":830,"y":600}
{"type":"attack_rejected","reason":"di luar jangkauan","dist":420,"range":78}
{"type":"player_stats","characterId":1,"level":2,"xp":30,"xp_next":160,"hp":152,"max_hp":152,"gold":120,"potions":2,"levelUp":true}
{"type":"player_hp","characterId":2,"hp":80,"max_hp":102,"level":2}
{"type":"player_died","characterId":1,"goldLost":12,"x":800,"y":600}
{"type":"quest_update","quest":{"id":"tetua_pusaka","stage":1,"progress":3,"need":5,"status":"active","label":"Kalahkan 5 Tuyul di hutan"}}
{"type":"dialog","npcId":"tetua_wirya","name":"Tetua Wirya","text":"...","quest":{...}}
{"type":"player_joined","player":{...}}
{"type":"player_left","characterId":2}
{"type":"player_moved","characterId":2,"x":830,"y":600,"dir":"right"}
{"type":"chat","characterId":2,"name":"Sinta","text":"Halo!","at":"..."}
{"type":"correction","x":800,"y":600}
{"type":"system","text":"Terlalu cepat mengirim chat."}
{"type":"pong","at":1234567890}
```

Chat: maks. 200 karakter, karakter kontrol dan `<`/`>` dibuang, rate-limit
5 pesan / 5 detik per pemain. Satu karakter hanya boleh online satu sesi —
login kedua menendang sesi lama.

## Keamanan & enkripsi

- **Transit**: TLS di reverse proxy — client produksi wajib `https://` +
  `wss://`. Backend sendiri bicara HTTP/WS polos dan hanya boleh terekspos
  ke localhost di belakang proxy.
- **Password**: hash scrypt + salt acak per user; tidak pernah disimpan polos.
- **At-rest**: field sensitif (email, kolom `email_enc`) dienkripsi
  **AES-256-GCM** dengan kunci 32 byte dari env `DATA_ENCRYPTION_KEY`
  (format simpan `iv.tag.ciphertext`, base64url). Kunci tidak ada di repo.
- **Secret** hanya dari env (`server/.env`, di-gitignore; contoh di
  `server/.env.example`). Tanpa env, server memakai secret ephemeral dan
  memperingatkan di log — token/data terenkripsi tidak bertahan restart.
- **Kenapa bukan enkripsi payload di client**: kunci di client bisa diekstrak
  siapa pun yang mengunduh game, jadi tidak menambah keamanan. Keamanan
  MMORPG datang dari TLS + server authoritative + validasi server, bukan
  dari menyembunyikan format pesan.

## Database

Dev memakai SQLite via `node:sqlite` (tanpa dependensi native). Skema di
`server/schema.sql` ditulis portabel; jalur migrasi ke PostgreSQL:

1. `INTEGER PRIMARY KEY AUTOINCREMENT` → `BIGINT GENERATED ALWAYS AS IDENTITY`
2. Timestamp TEXT ISO-8601 → `TIMESTAMPTZ`; `REAL` → `DOUBLE PRECISION`
3. Ganti lapisan query di `server/src/index.js` ke driver `pg` + connection pool
4. Pindahkan state pemain online ke Redis bila server di-scale >1 proses

## Rencana deploy (belum dilakukan)

1. DNS: `api.mystical-nusa.web.id` → server backend;
   `game.mystical-nusa.web.id` → hosting statis hasil export Web Godot.
2. Di `client/project.godot` ubah `[mystic] api_base` menjadi
   `https://api.mystical-nusa.web.id` dan `ws_url` menjadi
   `wss://api.mystical-nusa.web.id/ws`, lalu export ulang.
3. Reverse proxy (Caddy/Nginx) terminasi TLS (Let's Encrypt), teruskan
   `/api/*` dan `/ws` (upgrade WebSocket) ke `localhost:8080`.
4. Set env produksi (`JWT_SECRET`, `DATA_ENCRYPTION_KEY` hasil
   `openssl rand -hex 32`), jalankan backend via systemd/pm2, backup DB.
5. Android: export AAB dari preset Android (butuh Android SDK + keystore
   rilis). iOS: butuh Mac + Xcode + akun Apple Developer untuk signing.

## Belum ada

Inventory/equipment (selain potion), skill aktif per kelas, guild,
marketplace, party, peta kedua/dungeon, boss, animasi sprite (karakter &
musuh masih digambar prosedural), suara, penyimpanan token persisten,
verifikasi email/reset password, panel admin, export Web/Android/iOS yang
sudah dibuild.
