# Mystic Nusa MMORPG

Game MMORPG 2D top-down bertema Nusantara. Client **Godot 4 (GDScript)** satu
project untuk **Web + Android + iOS**; backend **Node.js** (REST API +
WebSocket authoritative) yang nanti tinggal di `api.mystical-nusa.web.id`.

![Jelajah hutan desa bersama pemain lain, musuh Tuyul/Hantu/Macan, minimap, quest tracker, panel chat](docs/screenshots/world.svg)

*Hutan desa: pemain lain, Tuyul, Hantu, Macan Kumbang, NPC Tetua Wirya,
minimap + quest tracker navy-emas di kanan, panel chat di kiri bawah. Semua gambar di README ini adalah screenshot render game
sebenarnya (mode `--shot`, lihat bagian Uji), bukan mockup.*

**Status: MVP+** — register/login, buat karakter (Pendekar/Dukun/Pemburu),
masuk world bersama, gerak tersinkron, chat, **combat melawan Tuyul, Hantu,
dan Macan Kumbang**, **quest berantai dari Tetua Wirya**, XP/level/gold/
potion, mati-respawn, semua data tersimpan di server. Server yang menghitung
damage/HP/XP (anti-cheat); client hanya mengirim niat.

| Login | Pilih Karakter |
|---|---|
| ![Layar login berlatar candi batu berukir, kabut, dan lentera menyala](docs/screenshots/login.svg) | ![Kartu pilih karakter: portrait Pendekar, Dukun, Pemburu berbusana Nusantara](docs/screenshots/karakter.svg) |

| Combat | Dialog |
|---|---|
| ![Combat melawan Macan Kumbang, damage number kritis](docs/screenshots/combat.svg) | ![Panel dialog NPC Tetua Wirya: portrait, nama, tombol pilihan](docs/screenshots/dialog.svg) |

*Dialog NPC: lapor quest tahap 1, terima reward, lanjut buru Macan.*

![Tooltip skill Epik dan potion Jarang berbingkai warna rarity](docs/screenshots/tooltip.svg)

*Tooltip item/skill: frame + judul + chip label mengikuti warna rarity
(Umum/Jarang/Langka/Epik/Legendaris), baris stat, dan petunjuk aksi.*

![Layar loading art candi malam dengan panel status dan tips bermain](docs/screenshots/loading.svg)

*Layar loading: art candi bentar + menara berundak berlentera, status
nyata (memeriksa akun / menyambung ke dunia), bar segmen emas, dan
tips bermain yang berganti tiap 4,5 detik.*

## Fitur

- **Akun & karakter**: register/login (password scrypt, email terenkripsi
  AES-256-GCM at-rest), maks. 3 karakter/akun, 3 kelas beda stat & jangkauan
  serangan (Pendekar dekat-cepat, Dukun/Pemburu jarak jauh).
- **World bersama**: satu peta desa + hutan + reruntuhan, gerak WASD/panah/
  ketuk-klik, pemain lain terlihat bergerak, chat, posisi tersimpan.
- **Musuh AI (server)**: Tuyul, Hantu, Macan Kumbang — wander, aggro, kejar,
  serang, leash pulang, respawn. Klik musuh untuk target + auto-attack,
  tombol **SERANG** besar untuk sentuh, hotkey Space/F.
- **Combat authoritative**: range + cooldown + damage divalidasi/dihitung
  server (formula rasio, kritis, damage number melayang). HP regen di luar
  combat, potion menyembuhkan 40%, mati = respawn alun-alun gold -10%.
- **Quest**: Tetua Wirya (!) di alun-alun — kalahkan 5 Tuyul, lapor, lalu
  3 Macan Kumbang. Progress tersimpan per karakter, reward XP/gold/potion.
- **Progresi**: XP curve, naik level = max HP naik + pulih penuh, HUD
  HP/XP bar/gold/potion, banner naik level.
- **Tooltip item/skill**: hover tombol Serang/Skill/Potion menampilkan
  panel berbingkai warna rarity (Umum/Jarang/Langka/Epik/Legendaris)
  berisi stat + deskripsi + petunjuk aksi.
- **Layar loading**: art candi malam + status nyata + tips bermain
  berganti saat login/register/buat karakter/masuk dunia; koneksi
  putus sebelum welcome mengembalikan pemain ke pilih karakter.
- **Atmosfer & transisi**: vignette navy + kabut melayang di tepi
  layar saat di dunia (di bawah HUD agar teks tetap tajam); fade
  antar scene saat membuka aplikasi, masuk pilih karakter, dan
  masuk dunia; denyut gelap merah saat tumbang lalu bangun.
- **Pencahayaan lentera**: dunia bersenja biru (CanvasModulate)
  dengan 12 lentera batu di titik kunci (alun-alun, jalan, gerbang
  hutan, kolam, reruntuhan) — PointLight2D hangat berkedip halus
  (flicker) melawan biru malam.
- **Partikel ambient**: 110 debu emas hanyut tertiup angin di
  seluruh peta (kedip + kilau salib saat paling terang) dan 44
  kunang-kunang berdenyut lambat mengelilingi kolam, hutan,
  reruntuhan, dan alun-alun — blend aditif melawan senja biru.

## Struktur

```
client/   Project Godot 4 (project.godot, scenes/, scripts/, assets/, export_presets.cfg)
server/   Backend Node.js (src/index.js, schema.sql, test/smoke.mjs, test/combat.mjs)
docs/     ARCHITECTURE.md, MOODBOARD-PALET.md (palet final navy-emas),
         STYLE-GUIDE-PIXEL.md (sprite 48x64, tile 32x32, outline/shading),
         PIPELINE-ASSET.md (folder/penamaan/atlas/import pixel-crisp),
         GENERATOR-SPRITE.md (shading berlapis/ukiran/glow),
         UI-THEME.md (panel navy, border emas, sudut ukiran),
         FONT.md (judul Pixelify Sans + body Atkinson, OFL),
         LISENSI-ASET.md (katalog lisensi aset/dependensi) + screenshots/
tools/    spritegen.py (library generator prosedural) + make_moodboard.py,
         make_style_specimen.py, make_pipeline_proof.py,
         make_spritegen_proof.py (generate dari client/scripts/palette.gd)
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

Kontrol: WASD/panah atau ketuk-klik untuk gerak; **klik musuh** untuk
menyerang (karakter mengejar sampai jangkauan), **Space/F** atau tombol
**SERANG** untuk serang target/terdekat, **klik Tetua Wirya** untuk quest,
tombol **Potion** untuk menyembuhkan, chat di kotak kiri bawah (Enter kirim).

Export Web/Android/iOS: preset sudah ada di `client/export_presets.cfg`
(Web single-thread). Export butuh export templates Godot; Android butuh
SDK + keystore, iOS butuh Mac/Xcode + Apple Developer. Belum dibuild di repo
ini — lihat rencana deploy di `docs/ARCHITECTURE.md`.

## Uji

```bash
cd server
PORT=18080 DB_PATH=/tmp/test.db JWT_SECRET=$(openssl rand -hex 32) \
  DATA_ENCRYPTION_KEY=$(openssl rand -hex 32) node src/index.js &
BASE=http://localhost:18080 node test/smoke.mjs    # 21 cek: auth/karakter/gerak/chat
BASE=http://localhost:18080 node test/combat.mjs   # 12 cek: combat/quest/potion/mati (~1 mnt)
```

Terakhir dijalankan: **smoke 23/23 PASS, combat 15/15 PASS** (termasuk
serang di luar jangkauan ditolak, 5 Tuyul -> quest ready -> reward,
potion menyembuhkan, mati oleh Macan -> respawn + gold hilang 10%,
data tersimpan di DB).

Client divalidasi Godot 4.3 headless (`--import` + jalan tanpa error
script). Screenshot README diambil dari render game asli:

```bash
xvfb-run godot --path client --resolution 1152x648 -- --shot=world --out=$PWD/docs/screenshots/world.png
# --shot=login|char|world|combat|dialog|tooltip|loading|fade
```

## Keamanan singkat

Password scrypt, token JWT HS256, email terenkripsi AES-256-GCM at-rest,
secret hanya dari env, TLS (HTTPS/WSS) di reverse proxy saat produksi,
gerak + combat divalidasi server (anti-teleport, anti damage karangan).
Detail: `docs/ARCHITECTURE.md`.
