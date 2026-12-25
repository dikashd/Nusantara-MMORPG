# Timeline Sprint 14 Hari — Nusantara MMORPG

**Periode:** 26 Desember 2026 – 8 Januari 2027 (14 hari × 24 jam = 336 task per jam, lihat `docs/TASK-QUEUE.md`).
**Titik awal:** login/register, buat karakter 3 kelas, world 2D, chat, combat musuh Tuyul/Hantu/Macan, quest Tetua 2 tahap — semua authoritative di server Node.js, client Godot 4.3 GDScript, sprite masih prosedural sederhana.
**Target akhir:** MMORPG 2D pixel-art detail setara tampilan Nusantara RPG di Mystic Nusa, siap dimainkan di web (dan siap export Android), dengan skill, inventory/equipment, quest 10 tahap, party/guild, dungeon+boss, arena PvP, audio gamelan, siklus siang-malam & cuaca, teruji beban dan keamanan dasar.

## Visi & standar visual

Referensi: Nusantara RPG di Mystic Nusa. Standar yang wajib dicapai, bukan sekadar "lebih bagus":

- **Pixel-art 16-bit detail**: latar candi batu berukir dengan lumut, pohon mati, kabut berlapis, pencahayaan lentera hangat melawan biru malam.
- **Karakter pixel detail** berbusana Nusantara (ikat kepala, kain, rompi/jubah), senjata menyala (keris, tongkat, panah), animasi 4 arah: idle, jalan, serang/cast, hurt, mati.
- **UI navy gelap + aksen emas**: panel navy `#10182e`–`#1b2748`, border/ornamen emas `#d4a437`–`#f2c94c`, kartu HP merah / MP biru / XP ungu, portrait berbingkai emas.
- **Font pixel untuk judul**, font body bersih terbaca di mobile.
- **Palet dunia**: batu abu-coklat, hijau lumut & hutan dalam, merah bata genteng, kabut biru-abu, cahaya lentera oranye-emas.
- **Ukuran**: tile 32×32, sprite karakter ±48×64, musuh besar (Raksasa/boss) 96×96+, ikon item/skill 32×32, semua pixel-crisp (filter nearest, tanpa blur).
- **Aturan asset**: sprite sheet pixel detail dibuat AI dan/atau prosedural tingkat lanjut (shading berlapis, ukiran, glow), gaya konsisten satu style guide, **lisensi bersih** (buatan sendiri / lisensi bebas tercatat di docs), tidak mengambil asset berhak cipta. Setiap asset baru wajib screenshot contact sheet dan diperiksa visual sebelum dianggap selesai.
- **README selalu bergambar terbaru** (keputusan user 25 Des 2026): setiap perubahan visual besar memperbarui screenshot di README.

## Milestone per hari

| Hari | Tanggal | Milestone | Bukti selesai |
|---|---|---|---|
| 1 | 26 Des 2026 | Art direction, pipeline asset, UI theme navy-emas, login & HUD baru | Screenshot login/world gaya baru |
| 2 | 27 Des 2026 | Sprite 3 kelas 4 arah (idle/jalan/serang/hurt/mati), emote, glow senjata | Contact sheet 3 kelas × 4 arah |
| 3 | 28 Des 2026 | Peta desa detail (joglo, pasar, gerbang candi, sungai), NPC hidup, minimap | Screenshot desa + smoke collision |
| 4 | 29 Des 2026 | Zona hutan, reruntuhan, candi; musuh detail + Leak & Raksasa baru | Screenshot 3 zona + combat smoke |
| 5 | 30 Des 2026 | 9 skill aktif (3/kelas), MP, cooldown, telegraph, status effect | Test skill 9/9 + screenshot cast |
| 6 | 31 Des 2026 | Inventory, equipment, toko, loot, 30 item berikon | Smoke ekonomi + screenshot inventory/toko |
| 7 | 1 Jan 2027 | Quest berantai 10 tahap, dialog bercabang, daily quest, achievement | Quest test suite + screenshot dialog |
| 8 | 2 Jan 2027 | Party, guild, channel chat, friend/block, party finder | Social test suite + screenshot |
| 9 | 3 Jan 2027 | Dungeon instanced Candi Bawah Tanah + boss Kala 2 fase | Dungeon test end-to-end + screenshot boss |
| 10 | 4 Jan 2027 | Arena PvP 1v1/3v3, matchmaking, leaderboard, token arena | PvP test suite + screenshot arena |
| 11 | 5 Jan 2027 | Audio gamelan & SFX, siang-malam, hujan/kabut/petir, partikel, shader air/api | Screenshot siang/malam/hujan + perf test |
| 12 | 6 Jan 2027 | Export Web teruji, persiapan deploy `api.`/`game.mystical-nusa.web.id`, export Android | Build web jalan di browser + dokumen deploy |
| 13 | 7 Jan 2027 | Balance menyeluruh, load test 100–300 client, security audit & hardening | Laporan load/security + regression PASS |
| 14 | 8 Jan 2027 | Polish, tutorial, aksesibilitas, README bergambar final, paket rilis v0.2.0, buffer | Contact sheet final + tag v0.2.0 lokal |

## Definisi selesai sprint

1. Pemain baru bisa: daftar → buat karakter → tutorial → quest 1–10 → dungeon boss Kala, tanpa blocker, di client web.
2. Visual memenuhi standar di atas pada screenshot login, desa, hutan, dungeon, arena (diperiksa user).
3. Semua test suite hijau: auth, gerak/chat, combat/skill, quest, ekonomi, sosial, dungeon, PvP, regression.
4. Load test ≥100 client bersamaan tanpa error server; temuan keamanan kritis tertutup.
5. Build Web ter-export dan teruji lokal; dokumen deploy subdomain + rollback siap; APK debug ter-build atau blocker-nya terdokumentasi persis.
6. README menampilkan screenshot terbaru; changelog v0.2.0 terbit; repo ter-push (oleh parent/user sesuai jalur yang berlaku).

## Aturan kerja per run scheduler (tiap 1 jam)

1. Ambil **satu** task pertama yang belum tercentang di `docs/TASK-QUEUE.md` (urutan D01-H00 → D14-H23). Jangan melompat, jangan mengerjakan dua task sekaligus.
2. Kerjakan dalam ±45–55 menit. Bila task ternyata lebih besar, selesaikan bagian yang bisa diverifikasi, catat sisa sebagai catatan di `docs/PROGRESS.md`, dan tetap centang hanya bila definisi selesai terpenuhi — bila tidak, biarkan belum tercentang dan jelaskan blocker-nya.
3. **Uji sebelum klaim**: smoke/headless test terkait harus PASS; perubahan visual wajib screenshot dan diperiksa.
4. **Commit lokal** per task (pesan jelas, tanpa secret). Push bukan tugas run per jam kecuali diarahkan parent.
5. Centang task di `TASK-QUEUE.md`, tulis entri di `docs/PROGRESS.md` (waktu WIB, kode task, hasil, hasil uji, hash commit).
6. Jam **02:00, 08:00, 22:00 WIB** hanya task RINGAN (review, catatan, laporan): 02:00 build video Realita Engine, 08:00 sesi Nusantara RPG, 22:00 build Ashabul Ummah. Jangan render/export/load-test berat di jam itu.
7. Terapkan skill gamedev terpasang yang relevan (`rpg`, `game-ai`, `godot-*`, `create-game-assets`, `game-feel`, `game-ui-ux`, `save-systems`, `dialogue-systems`, `game-loop`). Multiplayer tetap WebSocket + server authoritative Node.js (bukan ENet — tidak jalan di web). Project Godot 4.3; skill menargetkan 4.8, periksa perbedaan API.
8. Keamanan data tetap: password scrypt, JWT dari env, email AES-256-GCM at-rest, TLS di reverse proxy saat deploy. Jangan commit `.env`/secret/database.

## Risiko & mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Kuota disk home (pernah EDQUOT) | Export/render gagal di tengah | Cek disk sebelum task berat (Hari 12 H02 khusus), asset atlas terkompresi, hapus hanya derivatif regenerable, jangan unduh templates sebelum cek ruang |
| Export templates Godot besar (~1 GB) | Disk penuh, unduhan lama | Satu kali unduh Hari 12, verifikasi checksum, simpan di `~/workspace/tools/`, build web single-thread |
| Tabrakan jadwal cron video 02:00/22:00 & RPG 08:00 | CPU/disk berebut, build video gagal | Task jam itu RINGAN by design; task berat (export, load test, render screenshot massal) dijadwalkan di jam lain |
| Scope membengkak (fitur baru di tengah) | 14 hari tidak cukup | Antrean 336 task adalah kontrak; ide baru masuk buffer Hari 14 H18–H19 atau sprint berikutnya |
| Asset AI tidak konsisten gaya | Visual belang | Style guide Hari 1 + contact sheet per batch + satu palet; tolak asset yang menyimpang |
| Balance/economy rusak oleh fitur baru | Game tidak enak/exploit | Simulasi & test suite di Hari 5, 6, 13; server authoritative untuk semua angka |
| Deploy subdomain butuh akses DNS/hosting user | Rilis publik tertunda | Hari 12 menyiapkan semua dokumen & config; langkah DNS/TLS ditandai jelas sebagai aksi user, tidak menghalangi build lokal |
| Android SDK/iOS toolchain tidak ada di VM | Export mobile gagal | APK debug dicoba Hari 12; iOS butuh Mac/Xcode — didokumentasikan, bukan dipaksakan |
| Server Node satu proses jadi bottleneck | Lag saat ramai | Spatial grid + profil Hari 13; jalur migrasi PostgreSQL/Redis sudah di `docs/ARCHITECTURE.md` |

## Cara membaca antrean (untuk scheduler)

- File: `docs/TASK-QUEUE.md`, format `- [ ] D<hari>-H<jam> | judul | Selesai bila: …`.
- Task berikutnya = baris `- [ ]` pertama dari atas. Setelah selesai ubah menjadi `- [x]` dalam commit yang sama dengan hasil kerja + entri `docs/PROGRESS.md`.
- Progres sprint = jumlah `- [x]` / 336. Laporan harian ada di task H22 tiap hari (ringan).
