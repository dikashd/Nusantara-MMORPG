# UI Theme — panel navy, border emas, sudut ukiran (D01-H06)

Sumber: `client/scripts/ui_theme.gd` (`UiTheme.build()`, theme di-cache).
Semua warna dari `client/scripts/palette.gd` — file theme tidak menulis
`Color(...)` lepas. Kontrak visual: `docs/STYLE-GUIDE-PIXEL.md` §7,
palet & kontras: `docs/MOODBOARD-PALET.md`. Font (D01-H07,
`docs/FONT.md`): default theme Atkinson Hyperlegible 16px, judul
Pixelify Sans lewat `UiTheme.title_font()`.

## Cara kerja

Panel/tombol/input memakai `StyleBoxTexture` 9-slice dari tekstur
prosedural yang digenerate saat runtime (tanpa file aset):

- Tekstur panel 64×64, margin 20; tombol/input 48×48, margin 14
  (tombol setinggi 40–44px tidak menekan ornamen).
- Sudut potong 45° (chamfer 4px panel / 3px kecil), transparan di luar
  potongan — tanpa radius blur, sesuai style guide.
- Border emas **2px** mengikuti potongan sudut + garis dalam 1px
  `NAVY_LINE`.
- Ornamen sudut ukiran di dalam margin (tidak ikut meregang): cincin
  belah ketupat kawung mini `GOLD`, pusat `GOLD_BRIGHT`, titik mata
  angin + ujung salib `GOLD_BRONZE`. Keempat sudut identik (koordinat
  lokal sudut terdekat).
- Isi panel `NAVY_PANEL`; log chat `NAVY_PANEL` alpha 0,85 di atas dunia.

Bar XP & scrollbar terlalu tipis untuk 9-slice: `StyleBoxFlat` siku
potong 45° (`corner_detail = 1`, anti-aliasing mati).

## Cakupan theme

| Elemen | Normal | Hover/Focus | Pressed | Disabled |
|---|---|---|---|---|
| Panel/PanelContainer/PopupMenu | navy + emas + ukiran | — | — | — |
| Button (+ OptionButton, tombol karakter) | `NAVY_PANEL_2`, border `GOLD_BRONZE`, ukiran | `NAVY_PANEL_3`, border `GOLD_BRIGHT`; focus overlay border terang | `NAVY_PANEL`, border terang, isi turun 1px | `NAVY_PANEL`, border `GOLD_DEEP`, tanpa ukiran, teks `TEXT_DISABLED` |
| LineEdit | `NAVY_ABYSS`, border `GOLD_BRONZE` | border `GOLD_BRIGHT`, caret emas terang, seleksi `GOLD` | — | read-only `NAVY_PANEL`/`GOLD_DEEP` |
| Label | `TEXT_PARCHMENT`, bayangan `NAVY_LINE` 1px | — | — | — |
| RichTextLabel (chat) | panel tembus pandang + ukiran, teks parchment | focus overlay border `GOLD` | — | — |
| ProgressBar (XP) | latar `NAVY_ABYSS` border perunggu, isian `XP` border `XP_DARK` | — | — | — |
| HSeparator/VSeparator | garis `GOLD_BRONZE` 2px | — | — | — |
| ScrollBar | rel `NAVY_ABYSS` | grabber `GOLD` | grabber `GOLD_BRIGHT` | grabber `GOLD_BRONZE` |
| Tooltip | `NAVY_PANEL_2` border perunggu | — | — | — |

Teks tombol: parchment → `GOLD_PALE` (hover/focus) → `GOLD_BRIGHT`
(pressed). Judul layar & judul dialog/banner memakai `GOLD_BRIGHT`
(override di `main.gd`); target memakai `DANGER`; bayangan HUD
`NAVY_LINE` (bukan hitam pekat).

## Pemasangan

`CanvasLayer` memutus pewarisan theme, jadi `main.gd` memasang
`UiTheme.build()` eksplisit di root tiap lapisan: `CenterContainer`
auth/karakter (`_center_panel`) dan `game_ui`. UI baru yang dibangun di
bawah root-root itu otomatis bertema; lapisan CanvasLayer baru wajib
memasang theme sendiri. Jangan menambah stylebox ad-hoc per kontrol —
tambah/ubah di `ui_theme.gd` agar konsisten.

## Verifikasi (D01-H06, 26 Des 2026)

- Godot 4.3 headless `--check-only` ui_theme.gd + main.gd exit 0;
  run headless `--quit-after 5` exit 0.
- Assert headless: 14 stylebox wajib ada, warna label/hover/caret =
  token palet, piksel tekstur panel: sudut transparan, border atas
  `GOLD` 2px, garis dalam `NAVY_LINE`, isi `NAVY_PANEL`, pusat ornamen
  `GOLD_BRIGHT`, cincin `GOLD` — SEMUA PASS.
- Screenshot render asli (xvfb, mode `--shot`) login/world/combat/dialog
  diperiksa visual + crop sudut panel ×4: panel navy border emas,
  ornamen belah ketupat terbaca, tidak kosong/tumpang tindih/tofu.
  Screenshot README diperbarui dari render ini.
- Server smoke PASS 21/21 (tidak ada perubahan server).

## Latar login (D01-H09, 26 Des 2026)

`client/scripts/login_background.gd` — latar prosedural di belakang panel
auth + pilih karakter (disembunyikan saat masuk world oleh
`main.gd._show_only`): langit malam bergradasi pita + bintang berkelip +
bulan berawan tipis, siluet hutan, menara candi berundak 7 tingkat
berukir belah ketupat kawung dengan pintu cahaya hangat di belakang
panel, gerbang belah (candi bentar) 6 undakan berpanel relief + lumut
mengapit kiri-kanan dengan rim cahaya lentera di tepi belahan,
pelataran batu + jalan slab bertepi emas menuju tangga candi, 4 lentera
batu menyala (api menari, glow berlapis alpha rendah, genangan cahaya di
pelataran), 3 lapisan kabut melayang, kunang-kunang, vignette. Semua
warna token `palette.gd`; animasi dari `_process` + `queue_redraw`
(api/kabut/kunang/bintang). Catatan Godot: `set_anchors_preset(
PRESET_FULL_RECT)` WAJIB sebelum `add_child` ke `CanvasLayer`, kalau
tidak `size` tetap (0,0) dan latar tidak tergambar. Screenshot README
login diganti render latar baru.

## Kartu pilih karakter (D01-H10, 26 Des 2026)

Perbandingan sebelum/sesudah: `docs/screenshots/karakter-sebelum-sesudah.png`
(render `--shot=char` yang sama, data contoh sama).

| Aspek | Sebelum | Sesudah |
|---|---|---|
| Karakter tersimpan | Tombol teks satu baris "Arka — Pendekar Lv.3 (HP 118/140)" | Kartu portrait + nama Pixelify + kelas/Lv/HP + tombol "Masuk Dunia" |
| Pilih kelas baru | `OptionButton` dropdown nama saja, tanpa stat/visual | 3 kartu berdampingan: portrait pixel berbusana Nusantara, peran, HP/ATK/jarak (angka = `CLASSES` server), klik untuk memilih |
| Keadaan terpilih | Nilai dropdown | Border `GOLD_BRIGHT` 3px + latar `NAVY_PANEL_3`; hover cerah 1,12x, kursor tangan |
| Lebar panel | 340px (sempit, latar candi dominan) | 780px, input nama + tombol buat satu baris agar muat 1152x648 |

Portrait: `client/scripts/class_portrait.gd`, grid pixel 32x40 digambar
prosedural (run horizontal digabung), skala bilangan bulat (kartu kelas x3,
kartu karakter x2), semua warna token `palette.gd` (+ turunan
darkened/lightened). Busana: Pendekar ikat kepala merah + selempang batik
indigo + keris luk di pinggang + jarik kawung; Dukun rambut perak panjang +
jubah ungu + kalung kristal + tongkat kristal; Pemburu ikat hijau berdaun +
rompi kulit + busur + tabung panah. Relung lengkung emas + halo warna kelas
+ bulan/bintang di latar portrait. Komponen yang sama dipakai ulang HUD
D01-H11. Mode screenshot baru: `--shot=char`.

## Kartu HUD (D01-H11, 26 Des 2026)

`client/scripts/hud.gd` menggantikan label teks + bar XP polos di kiri
atas: panel theme navy-emas berisi portrait kelas (komponen D01-H10,
skala x2, bingkai `GOLD` 2px), ikon koin prosedural + jumlah gold,
nama (Atkinson Bold 19 `GOLD_BRIGHT`), badge level (latar `GOLD`, teks
`NAVY_LINE`), label kelas, dan tiga bar berangka tengah ber-outline:
HP 19px (`HP`/`HP_DARK`, berubah `DANGER` saat <=25%), MP 15px
(`MP`/`MP_DARK`), XP 13px (`XP`/`XP_DARK`); latar bar `NAVY_ABYSS`
border `GOLD_BRONZE`. Nilai bar dianimasikan tween 0,35 detik tiap
`player_stats`; seluruh kartu `MOUSE_FILTER_IGNORE` agar tidak menelan
klik dunia. MP kini authoritative di server: basis per kelas
(Pendekar 50, Dukun 100, Pemburu 70) +6/level, regen 5/detik, pulih
penuh saat naik level/respawn, tersimpan di DB (kolom `mp`/`max_mp` +
migrasi backfill DB lama); konsumsi MP menunggu sistem skill.
Screenshot README world/combat/dialog diganti render ber-HUD baru.

## Tombol aksi berikon pixel (D01-H12, 26 Des 2026)

`client/scripts/action_icons.gd`: ikon pixel prosedural grid 24x24
(skala bulat, outline `NAVY_LINE` 1px otomatis, warna token
`palette.gd`) — serang = keris luk diagonal berbusur sabetan emas +
mendak + gagang ukir; skill per kelas = jurus api (Pendekar), mantra
kristal ungu (Dukun), panah melesat berbulu merah-krem (Pemburu);
potion = botol kaca bulat cairan merah berlabel krem motif kawung +
gelembung + kilau. Klaster kanan bawah menggantikan tombol teks polos:
SERANG 112x112 (ikon x3 + label Pixelify), kolom Skill/Potion 80x80
(ikon x2) di kirinya — tidak menutupi panel dialog bawah tengah.
Potion: badge emas jumlah di pojok tombol (menggantikan teks
"Potion (n)"), tombol nonaktif + ikon redup saat jumlah 0. Skill:
ikon mengikuti kelas karakter, tampil redup (alpha 0,7) + tooltip
"segera hadir" dan klik memberi info chat, sampai sistem skill +
konsumsi MP tiba (MP authoritative sudah ada sejak D01-H11).
Screenshot README world/combat/dialog diganti render berklaster baru.

## Panel chat, quest tracker, minimap (D01-H13, 26 Des 2026)

Tiga komponen baru, semua panel theme navy-emas + warna `palette.gd`:

- `client/scripts/minimap.gd` — minimap fungsional (sebelumnya belum
  ada) di kolom kanan atas: peta 188x141 (rasio dunia 1600x1200) dengan
  medan zona hutan/reruntuhan, jalan, kolam, alun-alun, titik pohon
  (dari `world.tree_positions()`), kotak area pandang kamera, kompas
  utara, nama zona posisi pemain (Hutan Desa/Desa/Reruntuhan), dan
  legenda bentuk+warna. Penanda: diri = panah emas arah hadap + cincin
  berdenyut, pemain lain = lingkaran biru, musuh = titik merah (target
  berlingkar emas), NPC = belah ketupat emas + tanda !/? quest. Redraw
  dibatasi ~12x/detik.
- `client/scripts/quest_tracker.gd` — di bawah minimap: header "QUEST"
  + chip status (BARU ! emas / AKTIF navy / LAPOR ! hijau / SELESAI
  redup), judul, objektif, bar progres emas berangka ber-outline
  (tampil saat active/ready), dan label tahap. Menggantikan label teks
  "Quest: ..." lama; lebar kolom kanan disatukan 212px.
- `client/scripts/chat_panel.gd` — satu bingkai untuk header "CHAT" +
  petunjuk Enter, log cekungan navy, dan baris input (sebelumnya log
  dan input terpisah tanpa header). Warna per jenis pesan: [Sistem]
  emas, nama pemain lain biru, nama sendiri hijau; teks pemain
  di-escape dari BBCode; log dibatasi 200 baris. Panel tetap
  disembunyikan saat dialog NPC terbuka.

Screenshot README world/combat/dialog diganti render baru.

## Panel dialog NPC (D01-H14, 26 Des 2026)

- `client/scripts/dialog_panel.gd` — panel bawah tengah 720x240:
  portrait berbingkai emas 2px di kiri, nama (Pixelify 26 GOLD_BRIGHT)
  + peran muted di kanan atas, pemisah emas, teks mesin-ketik
  70 karakter/detik (klik panel/tombol pilihan saat mengetik =
  tampil penuh dulu), tombol pilihan bernomor rata kiri muncul
  setelah teks selesai, petunjuk "1–9 pilih • Esc tutup".
- `client/scripts/npc_portrait.gd` — portrait pixel 32x40 pola
  class_portrait: Tetua Wirya (blangkon berlis emas, alis + jenggot
  putih meruncing, jubah marun selempang emas, tongkat bola emas,
  jarik kawung) + warga generik untuk NPC masa depan. Jenggot
  digambar SETELAH jubah agar tidak tertutup.
- Pilihan authoritative dari server: payload `dialog` kini membawa
  `role` + `choices[{id,label}]` per status quest (tutup + tanya
  lore/tips); client mengirim `dialog_choice`, server membalas
  dialog lanjutan (lore, tanpa mengubah state quest) atau
  `dialog_close`. Tanpa choices dari server, client fallback satu
  tombol "Tutup". Chat tetap sembunyi selama dialog terbuka.
Screenshot README dialog diganti render panel baru.

## Tooltip item/skill (D01-H15, 26 Des 2026)

- `client/scripts/item_tooltip.gd` — panel tooltip 272px: ikon +
  judul warna rarity + chip label rarity (teks, bukan warna saja),
  subtitle jenis, pemisah warna rarity, baris stat label/nilai,
  deskripsi wrap, footer petunjuk aksi emas pucat. Rarity:
  common Umum / uncommon Jarang / rare Langka / epic Epik /
  legendary Legendaris (warna `RARITY_*` di palette.gd); id tak
  dikenal jatuh ke common; rarity "" = aksi dasar, border emas
  tanpa chip.
- Frame = `UiTheme.tooltip_style(border)` — StyleBoxTexture 9-slice
  panel navy berornamen sudut dengan border diganti warna rarity,
  di-cache per warna. Saat hover, panel ini tampil di dalam bingkai
  luar TooltipPanel perunggu dari theme (PopupPanel Godot), jadi
  terbaca sebagai bingkai ganda perunggu + rarity.
- `client/scripts/tooltip_button.gd` (extends Button) —
  `set_tooltip_data(dict)` + `_make_custom_tooltip`; tanpa data,
  perilaku Button biasa. Tombol aksi Serang/Skill/Potion memakainya;
  data diperbarui `_refresh_tooltips()` di main.gd tiap
  `_refresh_hud` (kelas + jumlah potion selalu mutakhir). Angka
  mengikuti server: ATK/jangkauan/cooldown CLASSES, potion pulih
  40% HP maks cooldown 1 detik. Skill per kelas (Jurus Api Membara /
  Mantra Kristal Roh / Panah Melesat, Epik) jujur berstatus
  "Segera hadir" sampai sistem skill + konsumsi MP tiba.
- Jebakan: label deskripsi/footer autowrap WAJIB
  `custom_minimum_size.x = WIDTH - 28`; tanpa itu tinggi minimum
  dihitung pada lebar kata terpanjang dan panel jadi raksasa
  (ketahuan di screenshot pertama).
Screenshot README tooltip ditambah render baru (`--shot=tooltip`).

## Layar loading art candi + tips berganti (D01-H16, 26 Des 2026)

- `client/scripts/loading_screen.gd` — overlay full-rect paling atas
  (menelan klik): art candi yang sama dengan layar login
  (`login_background.gd`: candi bentar, menara berundak, lentera,
  kabut, kunang-kunang) + redup NAVY_ABYSS 0,22 + judul MYSTIC NUSA
  Pixelify 58 GOLD_BRIGHT + panel bawah 760px berisi status nyata
  berdenyut titik, bar progres, tips, dan indikator titik belah
  ketupat (aktif GOLD_BRIGHT).
- Bar jujur tanpa persen karangan: menunggu server = segmen emas
  46px berjalan (tak tentu, terpotong rapi di tepi cekungan);
  `set_progress(0..1)` hanya untuk tahap terukur. Visibilitas
  fill/segmen diatur walau layout belum terukur (size 0).
- Tips: 8 tips sesuai gameplay nyata (quest Tetua, target klik,
  potion 40%, Macan timur, tooltip, Enter chat, jarak kelas, penalti
  tumbang), berganti tiap 4,5 detik dengan fade-in 0,45 detik,
  mulai dari indeks acak tiap tampil.
- Wiring `main.gd`: tampil saat login ("Memeriksa akun"), register,
  buat karakter, dan masuk dunia ("Menyambung ke dunia"); status
  berganti "Memuat daftar karakter" setelah auth sukses; sembunyi
  saat panel karakter tampil / welcome tiba. Koneksi putus selagi
  loading tampil = kembali ke pilih karakter + pesan, bukan layar
  kosong. Perbandingan sebelum/sesudah:
  `docs/screenshots/loading-sebelum-sesudah.png/.svg` (sebelum = HUD
  melayang di layar kosong gelap menunggu welcome).
Screenshot README loading ditambah render baru (`--shot=loading`).

## Overlay vignette, kabut tepi & transisi fade (D01-H17, 26 Des 2026)

- `client/scripts/screen_overlay.gd` — satu script, dua peran via
  `mode`. `"atmosphere"`: vignette radial `GradientTexture2D`
  (bening s.d. 55% radius, NAVY_ABYSS alpha 0,20 di 82%, 0,46 di
  sudut) + 15 gumpalan kabut tepi (bawah 6, kiri/kanan 3, atas 3;
  pusat di luar layar, 4 lapis elips FOG alpha dasar 0,09–0,20,
  drift pelan + napas alpha, seed tetap agar screenshot konsisten).
  Dipasang di `ui_layer` sesudah latar login, SEBELUM `game_ui`:
  di atas dunia, di bawah HUD/chat/minimap/dialog agar teks UI
  tidak ikut gelap/berkabut. Hanya aktif di world
  (`_show_only(null)`); login/karakter sudah punya vignette +
  kabut sendiri (D01-H09).
- `"fade"`: paling atas, di atas loading. `fade_in` membuka dari
  NAVY_ABYSS, `fade_out` menutup + sinyal `fade_out_finished`,
  `pulse(warna)` denyut gelap sesaat. Selama alpha > 0,03 overlay
  menelan klik (input tidak nyasar di tengah transisi). Wiring:
  pembuka aplikasi fade-in 0,6 dtk; `_fade_reveal()` sesudah
  loading sembunyi saat auth sukses (-> pilih karakter), welcome
  (-> dunia), dan koneksi putus selagi loading (-> pilih
  karakter); tumbang = pulse HP_DARK dicampur NAVY_ABYSS.
  Mode screenshot melewati fade (`shot_mode`) agar render
  menangkap layar akhir; `--shot=fade` menangkap tengah transisi
  untuk verifikasi (bukan screenshot README).
Screenshot README world/combat/dialog diganti render ber-atmosfer
(PNG+SVG); login tidak berubah.

## Pencahayaan lentera dunia (D01-H18)

- `client/scripts/lantern.gd`: prop lentera batu prosedural (alas
  berundak, tiang, kotak api berjeruji, atap bata, puncak emas;
  pivot dasar tiang, api y=-38) + `PointLight2D` warna
  `LANTERN_FLAME`, energi dasar 1,35, tekstur gradien radial
  256px bersama (satu resource untuk semua lentera), radius
  cahaya ~185px. Genangan cahaya elips alpha rendah di tanah.
- Flicker = jumlah tiga sinus tak selaras (7,3/13,7/2,9 rad/s),
  amplitudo energi ±10% dan skala ±3,5%, fase beda per lentera
  (indeks × 1,618); tinggi/ayunan api mengikuti nilai yang sama.
  Laju tertinggi ~2,2 Hz, di bawah batas fotosensitivitas.
- `world.gd` memasang `CanvasModulate` senja biru
  (`NIGHT_SKY.lerp(MOON, 0,58)` ≈ 0,55/0,58/0,62) — hanya kanvas
  dunia, UI CanvasLayer tidak ikut redup — dan 12 lentera di
  titik kunci tetap: 4 sisi alun-alun, jalan barat/timur, gerbang
  hutan utara, jalan selatan, tepi kolam, hutan timur, mulut +
  dalam reruntuhan. Empat lentera alun-alun diskala energi 0,62
  agar tumpang tindihnya tidak membakar tengah plaza (terbukti
  overexposed pada render pertama).
Screenshot README world/combat/dialog diganti render berlentera
(PNG+SVG); login tidak berubah (latar login di CanvasLayer UI).

## Partikel ambient dunia (D01-H19)

- `client/scripts/ambient_particles.gd`: dua sistem murni visual
  client (tidak authoritative), seed tetap agar sebaran sama di
  semua client, blend aditif (`CanvasItemMaterial` ADD) agar
  menyala melawan senja biru tanpa mencuci tanah, `z_index` 6
  (di atas tanah/lentera/karakter, di bawah teks melayang 50).
- Debu emas: 110 butir di seluruh peta, hanyut angin 5–13 px/detik
  membungkus tepi dunia (wrap) + goyangan sinus, kedip alpha
  0,30–1,0 (kuadrat sinus), inti `GOLD_PALE` r 1,6–3,2 + halo
  `GOLD`; alpha > 0,82 mendapat kilau salib `GOLD_BRIGHT`.
- Kunang-kunang: 44 ekor dalam 5 gugus (kolam 10, hutan utara 10,
  hutan timur 10, reruntuhan 8, alun-alun 6), mengembara Lissajous
  mengelilingi jangkar, denyut kuadrat sinus periode 3,5–7 detik
  (terang singkat, redup lama), halo berlapis `LEAF_HIGHLIGHT`,
  inti memutih ke `LANTERN_CORE` saat denyut puncak.
Screenshot README world/combat/dialog diganti render berpartikel
(PNG+SVG); login tidak berubah.

## Kontras teks & scaling layar kecil (D01-H21)

- Audit kontras WCAG terstruktur (rasio vs `NAVY_PANEL`): teks utama
  `TEXT_PARCHMENT` 14,5:1, `TEXT_MUTED` 9,7:1, `GOLD` 7,7:1 — semua
  jauh di atas 4,5:1. Yang di bawah ambang diperbaiki di palette.gd:
  `RARITY_RARE` 3a7bd5 (4,2:1) -> 63a4f5 (6,8:1), `RARITY_EPIC`
  8b5cf6 (4,2:1) -> a87ff5 (5,9:1), `TEXT_DISABLED` 6e7794 (4,0:1)
  -> 828cab (5,3:1). Warna kelas hanya untuk portrait/ikon, bukan
  teks, jadi tidak diubah.
- Angka bar HP/MP/XP (`hud.gd`): parchment di atas fill terang hanya
  ~3,6:1, kini ber-outline `NAVY_LINE` 4px selain shadow.
- Scaling layar kecil/mobile (`main.gd` `_apply_small_screen_scale`,
  dipanggil saat ready + `size_changed`): stretch canvas_items+expand
  membuat skala fisik min(win/1152, win/648) — di 800x450 teks 11px
  tinggal 7,6px, di browser HP landscape 800x360 hanya 6,1px.
  `content_scale_factor` dinaikkan agar skala efektif mendekati 0,8,
  dibatasi viewport logis >= 880x560 agar panel tidak tumpang tindih
  (batas 500 terbukti membuat quest tracker menimpa tombol Skill di
  800x360). Layar >= 960x540 tidak berubah (faktor 1).
- Panel Pilih Karakter (~612px) kini di dalam `ScrollContainer`
  vertikal dengan batas tinggi dinamis (viewport logis - 32): di
  layar kecil di-scroll, bukan terpotong; di 1152x648 tampil penuh
  tanpa scrollbar. Batas dihitung ulang setelah daftar karakter
  terisi (`_render_characters`).
- Cek manual terstruktur: render world/login/char/dialog pada
  800x360, 800x450, 960x540, 1024x768, 1152x648, 1680x720,
  2340x1080 diperiksa visual — tidak ada panel terpotong/tumpang
  tindih/tofu sesudah perbaikan; screenshot README
  world/combat/dialog/tooltip/karakter diganti render baru.
