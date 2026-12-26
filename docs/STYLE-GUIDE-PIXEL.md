# Style Guide Pixel 16-Bit — Nusantara MMORPG

**Dikunci D01-H03, 26 Desember 2026.** Acuan wajib semua aset visual sprint:
generator prosedural (D01-H05), sprite 3 kelas (Hari 2), tileset & peta
(Hari 3–4), ikon item/skill (Hari 5–6). Warna mengikuti palet beku
`client/scripts/palette.gd` + `docs/MOODBOARD-PALET.md` (D01-H01/H02) —
dokumen ini mengatur **bentuk, ukuran, outline, dan shading**, bukan hex baru.
Bukti visual: `docs/screenshots/style-guide-pixel.png` (digenerate
`tools/make_style_specimen.py`, warna dibaca dari `palette.gd` dan
diverifikasi subset palet). Mengubah aturan di sini wajib entri
`docs/PROGRESS.md` + regen spesimen, sama seperti palet.

## 1. Skala & grid (keputusan mengikat)

- **1 pixel art = 1 unit dunia = 1 pixel layar** pada viewport 1152×648,
  zoom kamera 1. Tidak ada skala pecahan di mana pun; perbesaran hanya
  bilangan bulat (×2/×3/×4) dengan filter **nearest**, tanpa blur.
- **Tile 32×32.** Layar menampilkan ±36×20 tile. Kode lama `TILE := 64`
  (`world.gd`) dan `WORLD_SIZE 1600×1200` adalah placeholder pra-style-guide:
  migrasi ke tile 32 dilakukan task tileset Hari 3, sekalian membulatkan
  tinggi dunia ke kelipatan 32 (1200 → 1216). Sampai saat itu jangan
  menggambar aset baru di skala 64.
- **Sprite karakter/NPC: canvas 48×64** (= 1,5 × 2 tile). **Pivot di kaki
  (24, 60)** dari sudut kiri-atas canvas; posisi entity server = pivot.
  Y-sort memakai y pivot. Footprint collision **24×12** berpusat di pivot
  (badan boleh lebih lebar dari collision — itu disengaja agar bisa
  menyelinap di antara prop).
- Margin aman canvas 4px: badan tidak menyentuh tepi; senjata/efek boleh
  masuk zona tepi, tidak boleh keluar canvas (frame serangan yang butuh
  jangkauan lebih memakai canvas efek terpisah, bukan memperlebar badan).
- Bayangan elips **36×10, alpha 0,30**, layer terpisah di bawah sprite,
  berpusat di pivot. Nameplate + HP bar di **y = −14** dari tepi atas canvas.
- Posisi render di-snap ke pixel bulat (setting Godot-nya diterapkan
  D01-H04: `rendering/textures/canvas_textures/default_texture_filter=Nearest`,
  `rendering/2d/snap/snap_2d_transforms_to_pixel=true`); gerak sub-pixel
  dari server diinterpolasi lalu dibulatkan saat gambar, bukan di-simulasikan
  ulang di client.

## 2. Ukuran aset

| Aset | Canvas | Catatan |
|---|---|---|
| Karakter pemain / NPC | 48×64 | pivot (24,60), anatomi §3 |
| Musuh kecil (Tuyul) | 48×48 | pivot (24,44) |
| Musuh sedang (Hantu, Macan Kumbang) | 64×64 | pivot (32,60); Macan hitam-biru `NAVY_PANEL_3`, mata `LANTERN_FLAME` (koreksi D01-H01) |
| Musuh besar / boss (Raksasa, Kala) | 96×96 | pivot (48,92); digambar ulang native, **bukan** upscale sprite 48×64 |
| Ikon item/skill | 32×32 | isi aman 28×28, garis bentuk ≥2px, terbaca di 32px tampil |
| Portrait HUD/dialog | 64×64 | tampil 56×56 di bingkai emas; wajah dari sprite yang sama, bukan art terpisah gaya lain |
| Tile tanah/dinding/atap | 32×32 | seamless §5, 3 varian per tile dasar |
| Prop kecil (lentera, kendi, peti) | 32×64 / 32×32 | pivot dasar tengah, Y-sort |
| Pohon | 64×96 | batang di 32px bawah = zona collision 24×12 |
| Bangunan (joglo, gerbang candi) | multi-tile | footprint kelipatan 32 (joglo acuan 5×4 tile), atap layer Y-sort di atas dinding |

Semua canvas kelipatan 16 agar atlas rapi (struktur folder/atlas: D01-H04).

## 3. Anatomi karakter 48×64

Proporsi ±3,5 kepala (chibi 16-bit terbaca di layar mobile), zona vertikal:

| Zona y | Isi | Aturan |
|---|---|---|
| 0–11 | ikat kepala / rambut / tudung | ciri kelas/NPC paling atas; simpul ikat boleh menjorok ke samping |
| 12–23 | wajah | mata **2×3** gelap, jarak antar mata 4px; alis 3×1; mulut 4×1 bayangan kulit; tanpa hidung (noise di skala ini) |
| 24–26 | leher | `SKIN_SHADOW`, lebar 4px |
| 27–43 | torso + lengan | warna kelas dominan (`CLASS_*`) terbaca dari jauh; selempang/sabuk aksen emas; lengan lebar 5px, tangan di y 42–44 |
| 44–55 | kain / celana / jubah bawah | motif batik cluster ≥2px, bukan titik 1px acak |
| 56–63 | kaki + sandal | kaki terpisah jelas (celah ≥3px) agar frame jalan terbaca; sandal gelap |

- **Siluet dulu, detail kemudian**: kelas harus bisa dibedakan dari siluet +
  satu warna dominan pada ukuran tampil 1:1 (Pendekar merah + keris,
  Dukun ungu + tongkat, Pemburu hijau + busur). Bila tidak, perbesar ciri,
  bukan menambah detail kecil.
- Busana Nusantara wajib per kelas: ikat kepala, kain, rompi/jubah;
  senjata menyala = bilah terang (`MOON`/`LANTERN_CORE`) + **glow layer
  terpisah** alpha ≤0,18 satu overlay (konvensi alpha D01-H02), bukan
  pixel semi-transparan di badan sprite.
- Kulit dasar `SKIN`/`SKIN_SHADOW`, variasi NPC ±10% hanya lewat token baru
  di palet bila benar-benar perlu — jangan hex lepas di aset.

## 4. Outline & shading

- **Outline 1px selektif**: warna tergelap ramp material yang bersebelahan
  (batu/rambut/kain/kulit → `STONE_CARVED`; daun → `FOREST_DEEP`;
  genteng → `BRICK_DARK`; emas → `GOLD_DEEP`). **Dilarang** hitam pekat
  `#000` dan `NAVY_LINE` (itu garis UI) di dunia. Spesimen panel C
  menunjukkan bedanya.
- Garis interior (lipatan kain, sambungan batu, motif ukiran) memakai
  langkah ramp satu tingkat lebih gelap dari isi, **bukan** warna outline —
  interior yang sekeras outline membuat sprite terlihat seperti stiker.
- Tepi yang kena cahaya boleh **putus outline** + rim light 1px
  (`STONE_HIGHLIGHT`/`BRICK_LIGHT`/`LEAF_HIGHLIGHT` sesuai material).
- **Sumber cahaya tetap kiri-atas** (bulan) untuk semua aset dunia;
  lentera menambah aksen hangat lokal (`LANTERN_*`) di sisi yang menghadap
  lentera, tidak membalik arah shading dasar. **Pillow shading dilarang**
  (terang di tengah, gelap merata ke tepi — spesimen panel C).
- Shading **3–4 langkah ramp palet** per material (batu 5 langkah tersedia,
  pakai 3–4 per permukaan). Tanpa gradasi halus, tanpa anti-aliasing,
  tanpa dither — kecuali kabut/air yang memakai overlay alpha/dither 2×2
  terpisah (Hari 11), bukan di tekstur dasar.
- **Cluster minimal 2px**: detail 1px hanya untuk kilau mata/bros/bara.
  Noise titik tunggal di tile/sprite = ditolak (terlihat seperti kotoran
  di skala 1:1, bukan tekstur).
- Alpha badan sprite **hanya 0 atau 255**. Semi-transparan hanya di layer
  glow/bayangan/kabut/telegraph dengan konvensi alpha D01-H02.
- Pemisahan nilai: latar (tile/prop) lebih gelap & kurang jenuh daripada
  karakter; titik terang tertinggi dunia (`STONE_HIGHLIGHT`,
  `LANTERN_CORE`) dicadangkan untuk tepi kena cahaya dan senjata, bukan
  permukaan luas. Karakter harus tetap terbaca di atas rumput, batu, dan
  jalan sekaligus — uji di tiga tile itu sebelum aset diterima.

## 5. Tile 32×32

- **Seamless empat tepi**: pola yang menyentuh tepi kanan wajib menyambung
  di tepi kiri tile yang sama (uji ulang 3×3 seperti spesimen panel B;
  garis sambungan atau pola berulang yang kentara = gagal).
- **3 varian** per tile dasar (rumput/batu/jalan) dipilih hash posisi agar
  hamparan tidak terlihat seperti wallpaper; varian berbeda di cluster
  detail, bukan di warna dasar.
- Transisi antar-material (rumput↔jalan, tanah↔air) memakai tile transisi/
  autotile (Hari 3), bukan garis keras 1px dan bukan blur.
- Detail tile hemat: aksen (helai rumput terang, lumut, kerikil) ≤±15%
  luas tile; sisanya bidang warna dasar + satu langkah shading. Tile yang
  terlalu ramai mengalahkan sprite di atasnya.
- Dinding/atap: bibir terang 1px di tepi atas tiap susunan (bata batu
  16×8 selang-seling, genteng baris 7px tumpang tindih — spesimen panel B),
  bayangan 1px di tepi bawah; lumut hanya di celah bawah, bukan merata.
- Collision dari **data peta**, bukan dari art: tile yang terlihat bisa
  dilewati wajib bisa dilewati, dan sebaliknya.

## 6. Animasi (kontrak untuk Hari 2)

- Sheet per karakter: baris = arah (**bawah, kiri, kanan, atas**),
  kolom = frame; ukuran frame = canvas §2, tanpa padding antar-frame
  (atlas D01-H04 yang mengatur packing).
- Frame minimum: idle 4, jalan 4/arah, serang/cast 4, hurt 2, mati 4.
  Durasi acuan: jalan 120ms/frame, idle 240ms, serang 90ms, hurt 100ms.
- Pivot kaki **tidak bergeser** antar-frame kecuali bob jalan ±1–2px;
  kaki menyentuh baseline yang sama di frame kontak. Squash/stretch
  maksimal 1px — pixel art pecah bila diskala, gerak dibuat dari pose.
- Arah kiri/kanan boleh mirror **hanya** bila busana/senjata simetris;
  selempang dan keris Pendekar tidak simetris → gambar dua arah.
  Sprite tidak pernah dirotasi untuk arah diagonal; diagonal memakai
  arah horizontal terdekat.

## 7. UI pixel (kontrak D01-H06/H07)

- Panel navy `NAVY_PANEL`/`NAVY_PANEL_2`, border emas **2px** `GOLD` +
  garis dalam 1px `NAVY_LINE`, ornamen sudut ukiran dari cluster emas
  (bukan ikon vektor halus). Sudut panel siku atau potong 45° 4px —
  tanpa radius blur.
- Ikon UI mengikuti §2 (32×32, isi aman 28). Bar HP/MP/XP: isian warna
  palet + 1px highlight atas + angka ber-outline (aturan D01-H02).
- Font judul pixel, font body bersih (dipilih D01-H07); teks tidak pernah
  di-render sebagai bagian dari sprite.

## 8. Larangan ringkas

Hitam pekat `#000` di dunia · outline `NAVY_LINE` di sprite · pillow
shading · gradasi/blur/anti-aliasing di tekstur · alpha badan selain 0/255 ·
skala pecahan · rotasi sprite untuk arah · upscale sprite kecil jadi boss ·
detail noise 1px · warna di luar `palette.gd` (tambah token dulu, catat di
PROGRESS) · aset berhak cipta / gaya meniru artis tertentu · JPEG untuk art.

## 9. Checklist penerimaan aset (cek manual terstruktur)

Setiap batch aset (generator, AI, atau tangan) wajib lolos semua ini dan
hasilnya dicatat di entri PROGRESS task-nya, disertai contact sheet:

1. Ukuran canvas & pivot sesuai §2; frame sheet sesuai §6.
2. Warna pixel opak ⊆ `palette.gd`; alpha badan hanya 0/255
   (terverifikasi script, bukan mata — pola `check_palette` di
   `tools/make_style_specimen.py`).
3. Siluet + warna kelas terbaca pada tampil 1:1 di atas rumput/batu/jalan.
4. Outline selektif 1px, interior lebih terang, cahaya kiri-atas,
   tanpa pillow/gradasi/noise 1px.
5. Tile lolos ulang 3×3 tanpa seam kentara; 3 varian tersedia.
6. Contact sheet diperiksa visual: tidak kosong, tidak tumpang tindih,
   tidak tofu, label terbaca.
7. Lisensi bersih tercatat (buatan sendiri/prosedural/AI + prompt/tool
   dicatat di PROGRESS atau manifest D01-H04).

## Pemetaan ke task berikutnya

- **D01-H04** pipeline: folder/atlas/penamaan + setting import nearest &
  snap pixel (§1) diterapkan & diverifikasi di Godot.
- **D01-H05** generator prosedural tingkat lanjut: wajib menghasilkan
  shading berlapis/ukiran/glow sesuai §4–§5 dan lolos checklist §9.
- **Hari 2** sprite 3 kelas: anatomi §3 + animasi §6, contact sheet 3×4 arah.
- **Hari 3** tileset/peta desa: migrasi `TILE 64 → 32`, autotile §5.
