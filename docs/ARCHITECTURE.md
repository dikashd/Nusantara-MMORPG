# Arsitektur Mystic Nusa MMORPG

MVP: login/register, buat karakter, gerak online tersinkron, chat, simpan data.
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
- **Server authoritative ringan**: client mengirim niat gerak; server
  memvalidasi kecepatan maksimum (230 px/detik + slack jitter) dan batas
  dunia, menolak teleport dengan pesan `correction`, dan menjadi sumber
  kebenaran posisi yang dibroadcast ke pemain lain. Posisi tersimpan ke DB
  saat disconnect.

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

Kelas: `pendekar` (HP 140), `dukun` (90), `pemburu` (110).

Catatan anti-cheat: endpoint save sengaja **hanya** menerima posisi + HP dan
meng-clamp keduanya. Level/XP/gold tidak bisa diubah lewat API — nanti hanya
berubah lewat gameplay yang dihitung server (combat/quest), bukan dari client.

## Protokol WebSocket (JSON)

Client → server:

```json
{"type":"auth","token":"<jwt>","characterId":1}
{"type":"move","x":830,"y":600,"dir":"right"}
{"type":"chat","text":"Halo!"}
{"type":"ping"}
```

Server → client:

```json
{"type":"welcome","self":{...},"players":[...],"world":{"width":1600,"height":1200,"maxSpeed":230}}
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

## Belum ada di MVP

Combat, musuh/NPC, quest, inventory/equipment, guild, marketplace, party,
peta kedua, animasi sprite (karakter masih digambar prosedural), suara,
penyimpanan token persisten, verifikasi email/reset password, panel admin.
