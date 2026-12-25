# Mystic Nusa MMORPG

Game MMORPG 2D top-down bertema Nusantara. Client **Godot 4 (GDScript)** satu
project untuk **Web + Android + iOS**; backend **Node.js** (REST API +
WebSocket authoritative) yang nanti tinggal di `api.mystical-nusa.web.id`.

**Status: MVP** — register/login, buat karakter (Pendekar/Dukun/Pemburu),
masuk world bersama, gerak tersinkron antar pemain, chat, posisi tersimpan
di server. Combat/quest/guild belum ada (lihat `docs/ARCHITECTURE.md`).

## Struktur

```
client/   Project Godot 4 (project.godot, scenes/, scripts/, export_presets.cfg)
server/   Backend Node.js (src/index.js, schema.sql, test/smoke.mjs)
docs/     ARCHITECTURE.md — arsitektur, protokol, keamanan, rencana deploy
```

## Menjalankan lokal

Backend (butuh Node ≥ 22.5):

```bash
cd server
npm install
cp .env.example .env   # isi JWT_SECRET & DATA_ENCRYPTION_KEY: openssl rand -hex 32
npm start              # http://localhost:8080, WS ws://localhost:8080/ws
```

Tanpa `.env` server tetap jalan untuk coba-coba (secret ephemeral, ada
peringatan di log), tapi token & data terenkripsi tidak bertahan restart.

Client: buka folder `client/` di Godot 4.3+ lalu Play (F5). URL backend
diatur di `client/project.godot` bagian `[mystic]` (default localhost:8080).
Untuk main berdua, jalankan dua instance client / dua akun.

Kontrol: WASD/panah atau ketuk-klik tujuan untuk gerak; chat di kotak kiri
bawah, Enter untuk kirim.

Export Web/Android/iOS: preset sudah ada di `client/export_presets.cfg`
(Web single-thread). Export butuh export templates Godot; Android butuh
SDK + keystore, iOS butuh Mac/Xcode + Apple Developer. Belum dibuild di repo
ini — lihat rencana deploy di `docs/ARCHITECTURE.md`.

## Uji

```bash
cd server
PORT=18080 DB_PATH=/tmp/test.db JWT_SECRET=$(openssl rand -hex 32) \
  DATA_ENCRYPTION_KEY=$(openssl rand -hex 32) node src/index.js &
BASE=http://localhost:18080 node test/smoke.mjs
```

Smoke test mensimulasikan register → login → karakter → save → dua client
WebSocket (join, gerak tersinkron, chat, teleport curang ditolak, posisi
tersimpan setelah disconnect). Terakhir dijalankan: **21/21 PASS**.

Client divalidasi dengan Godot 4.3 headless (`--import` + jalan 10 frame,
tanpa error script). Export web/mobile belum dibuild (templates tidak
diunduh).

## Keamanan singkat

Password scrypt, token JWT HS256, email terenkripsi AES-256-GCM at-rest,
secret hanya dari env, TLS (HTTPS/WSS) di reverse proxy saat produksi,
gerak divalidasi server (anti-teleport). Detail: `docs/ARCHITECTURE.md`.
