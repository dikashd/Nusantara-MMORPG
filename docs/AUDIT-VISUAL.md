# Audit Visual D01-H00 — Screenshot Sekarang vs Referensi Nusantara RPG

**Tanggal audit:** 25 Desember 2026, 23:30 WIB (run pembuka sprint, mendahului
jadwal Hari 1 pada 26 Des 2026 atas persetujuan user).
**Bahan yang diperiksa visual satu per satu:** `docs/screenshots/login.png`,
`world.png`, `combat.png`, `dialog.png` (semua 1152×648, render game asli mode
`--shot`), plus kode gambar di `client/scripts/{world,entity,enemy,npc,main}.gd`
dan `client/project.godot`.
**Standar pembanding:** visi visual di `docs/TIMELINE-14-HARI.md` — pixel-art
16-bit detail setara Nusantara RPG di Mystic Nusa (candi batu berukir ber­lumut,
pohon mati, kabut berlapis, lentera hangat vs biru malam), karakter berbusana
Nusantara dengan senjata menyala dan animasi 4 arah, UI navy `#10182e`–`#1b2748`
+ border/ornamen emas `#d4a437`–`#f2c94c`, kartu HP merah/MP biru/XP ungu,
portrait berbingkai emas, font pixel untuk judul, tile 32×32, sprite karakter
±48×64, ikon 32×32, semua pixel-crisp.

## Ringkasan eksekutif

Fondasi gameplay sudah jalan, tetapi **belum ada satu pun aset gambar** di
client: tidak ada folder `assets/`, tidak ada `Sprite2D`/`AnimatedSprite2D`/
texture/light/particle di seluruh `client/scripts` — semua visual adalah
67 panggilan primitif `draw_circle/draw_rect/draw_arc/draw_line/
draw_colored_polygon/draw_string` di `_draw()`. Akibatnya jarak ke referensi
bukan "kurang poles" melainkan **belum mulai di hampir semua lapisan**:
tile, sprite, UI theme, font, pencahayaan, dan atmosfer semuanya masih
placeholder prosedural datar. Kabar baiknya: tidak ada yang perlu dibongkar
dari sisi gameplay; seluruh gap di bawah tertutup oleh task yang sudah ada di
antrean Hari 1–4, tanpa task baru.

Yang sudah benar dan dipertahankan: keterbacaan dasar (nama + HP bar di atas
kepala, damage number kritis oranye `24!`, quest tracker kanan atas, marker
`!`/`?` NPC, cincin target merah & cincin diri emas), bayangan elips di bawah
karakter/musuh, dan screenshot README yang jujur dari render asli.

## Gap per area

Skala: **Kritis** = langsung terlihat bukan pixel-art/UI referensi;
**Besar** = terasa placeholder; **Sedang** = poles/konsistensi.

### 1. Layar login (`login.png`) — Kritis

- Latar hijau-hitam polos (`default_clear_color` di `project.godot`), panel
  hitam pekat tanpa border; tidak ada candi, kabut, lentera, logo, atau
  ornamen apa pun. Target: latar candi batu berukir + kabut + lentera menyala
  (D01-H09), panel navy berbingkai emas (D01-H06).
- Judul "Mystic Nusa MMORPG" memakai font fallback bawaan Godot, bukan font
  pixel (D01-H07). Seluruh teks game memakai `ThemeDB.fallback_font`.
- Input hanya garis bawah, tombol Login/Register hanya teks tanpa StyleBox,
  tanpa state hover/pressed/disabled yang terlihat, tanpa ikon.
- Tidak ada kartu/portrait pilihan karakter di alur masuk (D01-H10), tidak ada
  indikator versi/server.

### 2. HUD & UI in-game (`world.png`, `combat.png`) — Kritis

- Kiri atas hanya teks lepas "Arka — Pendekar Lv.3  HP 118/164  Gold 237" di
  atas dunia, tanpa panel, portrait, ikon gold, dan **tanpa bar HP/MP** —
  satu-satunya bar adalah XP ungu lebar tanpa bingkai/label/angka, melayang
  menimpa jalan. Target kartu HP merah/MP biru/XP ungu + portrait emas
  (D01-H11).
- Quest tracker kanan atas: kotak hitam transparan polos, teks putih biasa,
  tanpa frame emas/ikon quest (D01-H13). Belum ada minimap sama sekali
  (frame D01-H13, isi D03-H18).
- Chat kiri bawah: teks langsung di atas rumput tanpa panel; kotak input +
  tombol "Kirim" gaya default gelap (D01-H13).
- Tombol SERANG dan Potion (2): persegi panjang hitam default, teks saja,
  tanpa ikon pixel, tanpa cooldown/count badge bergaya (D01-H12).
- Label target "Target: Macan Kumbang" teks polos di tengah atas, tanpa
  frame/portrait/HP bar target.
- Tidak ada tooltip, loading screen, vignette, atau transisi fade
  (D01-H15/H16/H17).

### 3. Dunia & tile (`world.png`, `dialog.png`) — Kritis

- Tanah = papan catur dua hijau datar, tile **64×64** (`TILE := 64` di
  `world.gd`) vs target tile 32×32 bertekstur; tidak ada variasi rumput,
  bunga, batu, atau tepi (autotile) antar zona — zona hutan/reruntuhan hanya
  overlay persegi transparan + label watermark "DESA"/"RERUNTUHAN" yang
  bertabrakan dengan chat dan panel dialog di screenshot.
- Jalan = dua pita cokelat polos menyilang selebar 64 px, tanpa paving batu,
  tepi, atau jejak; alun-alun = lingkaran tan besar berbingkai emas tipis
  yang mendominasi layar dialog; kolam = dua lingkaran biru datar tanpa
  riak/tepi pasir (D03-H01/H07).
- Pohon: ±90 lingkaran hijau identik dua nada, batang nyaris tak terlihat,
  tanpa variasi beringin/bambu/pohon mati, tanpa semak/pagar (D03-H06,
  D04-H01). Pohon digambar di `_draw()` world sehingga **selalu di bawah**
  karakter — tidak ada y-sort/depth, karakter tak pernah tertutup pohon/rumah
  (D03-H09). Belum ada bangunan sama sekali: joglo, warung/pasar, gerbang
  candi (D03-H03/H04/H05).
- Tepi dunia terlihat sebagai garis emas + kehampaan gelap di kanan layar
  combat; kamera belum dibatasi/clamp ke batas peta dan belum ada kabut tepi
  untuk menyamarkannya (D01-H17, D04-H17).
- Puing reruntuhan hanya 7 persegi abu-abu; belum ada pilar patah, patung,
  lantai retak, tangga/altar/relief candi (D04-H03/H04).

### 4. Karakter pemain & NPC (`entity.gd`, `npc.gd`) — Kritis

- Karakter = lingkaran badan Ø30 + lingkaran kepala Ø18 + garis ikat pinggang
  emas + titik putih penunjuk arah. Ukuran efektif ±30×46 px vs target sprite
  48×64; tidak ada kaki/lengan, busana (ikat kepala hanya busur warna kelas),
  kain, rompi/jubah, atau senjata yang terlihat — kelas hanya dibedakan warna
  lingkaran (merah/ungu/hijau). Target: sprite 3 kelas berbusana Nusantara +
  keris/tongkat/busur menyala (D02-H01/H06/H11, glow D02-H18).
- Animasi hanya bob `sin()` ±2 px saat jalan; tidak ada frame idle/walk/
  attack/hurt/death, tidak ada arah hadap visual selain titik putih
  (D02-H00–H16). Ayunan serang = busur putih generik, bukan trail keris.
- NPC Tetua Wirya memakai cetakan lingkaran yang sama + jenggot segitiga +
  tongkat garis; belum ada sprite/portrait detail (D03-H10), dan belum ada
  NPC lain (pedagang, tabib, penjaga, warga — D03-H11–H13).
- Nameplate font fallback 14 px dengan bayangan; HP bar hijau tipis 36×5
  tanpa bingkai — gaya baru nameplate/HP bar di D02-H17.

### 5. Musuh (`enemy.gd`) — Besar

- Tuyul: kepala pucat besar + mata titik, terbaca tapi mirip ikon tengkorak
  lucu; Hantu: siluet hantu generik ala emoji, putih datar tanpa glow/
  transparansi berlapis; **Macan Kumbang digambar oranye loreng seperti
  harimau**, padahal macan kumbang adalah panther hitam — warna/siluet perlu
  dibetulkan saat sprite detail dibuat (D04-H06/H07/H09).
- Belum ada animasi jalan/serang per musuh (hanya bob, flash putih, lunge
  geser), belum ada indikator aggro/elite (D04-H13), dan belum ada musuh
  besar Leak/Raksasa 96×96+ (D04-H10/H11).
- HP bar musuh merah 38×6 tanpa bingkai; nama merah muda font fallback.

### 6. Combat feedback (`combat.png`) — Sedang

- Damage number sudah ada dan kritis dibedakan warna/ukuran — dipertahankan.
  Tetapi angka `-11`/`24!` bertabrakan dengan nameplate "Arka Lv.3" /
  "Macan Kumbang" yang saling menimpa saat berdekatan; belum ada partikel
  hit, screen shake/hitstop, atau efek skill (Hari 5).
- Cincin target merah dan cincin diri emas sudah jelas; belum ada telegraph
  serangan musuh.

### 7. Dialog & quest (`dialog.png`) — Besar

- Panel dialog hitam transparan lebar menimpa tombol Potion/SERANG di kanan
  bawah (teks "RERUNTUHAN" dan tombol terlihat menembus panel). Target panel
  navy-emas dengan portrait NPC, nama, dan tombol pilihan yang tidak
  bertabrakan dengan HUD (D01-H14, portrait D03-H10).
- Marker `!`/`?` sudah bekerja dan terbaca; gaya lingkaran hitamnya belum
  menyatu dengan tema emas.

### 8. Cahaya, atmosfer, palet — Kritis

- Tidak ada `CanvasModulate`, `PointLight2D`, partikel, kabut, vignette,
  siang-malam, atau cuaca di client; pencahayaan datar merata siang hari di
  semua screenshot. Target: lentera hangat vs biru malam, kabut berlapis,
  kunang-kunang/debu emas (D01-H17/H18/H19, D03-H15, D04-H17/H18, Hari 11).
- Palet sekarang: hijau rumput jenuh + cokelat jalan + hitam UI. Belum ada
  navy/emas UI, cokelat batu, hijau lumut, merah bata genteng — palet final
  adalah task berikutnya D01-H01, style guide D01-H03.

### 9. Pipeline aset & ketajaman pixel — Kritis (fondasi)

- Belum ada struktur folder aset, penamaan, atlas, atau setting import
  pixel-crisp; `project.godot` tidak mengatur texture filter nearest (karena
  belum ada texture). Viewport 1152×648 `stretch=expand` membuat area pandang
  berubah mengikuti jendela — perlu keputusan scaling agar sprite 48×64 tetap
  tajam di web/mobile (D01-H04, D01-H21, D02-H21).
- Generator prosedural saat ini menggambar primitif vektor halus (lingkaran
  anti-alias), berlawanan dengan pixel-art; generator tingkat lanjut
  (shading berlapis, ukiran, glow) di D01-H05 harus menghasilkan raster
  pixel, bukan primitif `_draw()`.

## Prioritas penutupan (sesuai urutan antrean, tanpa task baru)

1. **Fondasi dulu (D01-H01–H05):** palet final, style guide 48×64/32×32,
   pipeline aset + import pixel-crisp, generator sprite raster. Tanpa ini,
   asset berikutnya akan belang.
2. **UI theme + font (D01-H06/H07), lalu permukaan yang paling sering dilihat:**
   login (H09), kartu karakter (H10), HUD (H11), ikon tombol (H12),
   chat/quest/minimap frame (H13), dialog (H14).
3. **Atmosfer murah tapi berdampak besar (D01-H17–H19):** vignette/kabut tepi
   (sekalian menyamarkan tepi dunia), lentera flicker, partikel ambient.
4. **Sprite karakter 3 kelas 4 arah (Hari 2)** menggantikan lingkaran
   `entity.gd`, termasuk betulkan siluet/warna Macan Kumbang saat giliran
   musuh di Hari 4.
5. **Peta desa & zona (Hari 3–4):** tileset bertekstur, joglo/pasar/gerbang,
   y-sort, sungai, hutan/reruntuhan/candi, NPC hidup.

## Catatan verifikasi audit

- Keempat screenshot dibuka dan diperiksa visual; tidak ada yang kosong,
  tofu, atau gagal render — semua gap di atas adalah gap gaya/detail, bukan
  kerusakan render.
- Klaim "tanpa aset/sprite/light/particle" diverifikasi dengan pencarian di
  `client/scripts`, `client/scenes`, dan `client/project.godot` (0 hasil),
  dan hitungan 67 panggilan primitif gambar.
- Audit ini tidak mengubah kode game; screenshot README belum perlu diganti
  karena tampilan belum berubah (diganti pada D01-H20 setelah UI baru).
