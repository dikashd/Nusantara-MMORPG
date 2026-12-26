# Pipeline Asset — Nusantara MMORPG

**Dikunci D01-H04, 26 Desember 2026.** Mengatur **di mana aset tinggal,
bagaimana namanya, bagaimana di-pack (atlas), dan setting import/render
pixel-crisp**. Bentuk/ukuran/outline: `docs/STYLE-GUIDE-PIXEL.md`;
warna: `client/scripts/palette.gd` + `docs/MOODBOARD-PALET.md`.
Bukti visual sebelum/sesudah: `docs/screenshots/pipeline-pixel-crisp.png`
(digenerate `tools/make_pipeline_proof.py`).

## 1. Struktur folder (`client/assets/`)

```
assets/
  sprites/
    characters/   sheet 3 kelas pemain (Hari 2)
    enemies/      sheet musuh & boss
    npcs/         sheet NPC
  tiles/          atlas tileset 32x32 (Hari 3-4)
  props/          lentera, kendi, peti, pohon, bangunan
  fx/             glow, projectile, efek skill (layer terpisah)
  ui/
    icons/        ikon item/skill/tombol 32x32
    portraits/    portrait HUD/dialog 64x64
    panels/       panel & frame 9-slice navy-emas
  fonts/          Pixelify Sans + Atkinson Hyperlegible + LICENSE-*.txt (docs/FONT.md)
  audio/
    music/        BGM
    sfx/          efek suara
  debug/          pola uji pipeline (jangan dihapus, lihat §5)
```

Folder kosong ditandai `.gitkeep`. Aset **tidak** ditaruh di `scenes/`
atau `scripts/`; screenshot/README tetap di `docs/screenshots/`
(bukan aset game, tidak ikut export).

## 2. Penamaan (mengikat)

- `snake_case` huruf kecil ASCII saja, tanpa spasi — filesystem
  case-sensitive + export Web tidak memaafkan beda kapital.
- Pola: `<prefix>_<subjek>[_<varian>][_<nn>].png`, varian dua digit
  mulai `01` (`tile_grass_01`, bukan `tile_grass_final2`).
- Prefix per jenis:

  | Prefix | Isi | Contoh |
  |---|---|---|
  | `chr_` | sheet kelas pemain | `chr_pendekar_sheet.png` |
  | `enemy_` | sheet musuh/boss | `enemy_macan_kumbang_sheet.png` |
  | `npc_` | sheet NPC | `npc_tetua_wirya_sheet.png` |
  | `tile_` | atlas tileset | `tile_desa_atlas.png` |
  | `prop_` | prop dunia | `prop_lentera_01.png`, `prop_pohon_beringin.png` |
  | `fx_` | efek/glow | `fx_glow_lentera.png`, `fx_slash_keris.png` |
  | `icon_` | ikon UI/item/skill | `icon_skill_keris.png`, `icon_item_potion.png` |
  | `portrait_` | portrait | `portrait_tetua_wirya.png` |
  | `ui_` | panel/frame 9-slice | `ui_panel_navy.png` |
  | `bg_` | latar layar penuh | `bg_login_candi.png` |

- Frame tunggal (bila tidak sheet): tambah arah + nomor frame,
  `chr_pendekar_walk_down_00.png` — arah selalu
  `down|left|right|up` (urutan baris sheet style guide §6).
- Nama file = identitas aset: mengganti nama = entri PROGRESS +
  update semua referensi `.tscn`/`.gd` di commit yang sama.

## 3. Atlas & sheet (keputusan)

Tanpa packer eksternal: Godot membaca grid langsung.

- **Karakter/NPC/musuh: satu sheet grid per subjek**
  (`*_sheet.png`). Sel tetap sesuai style guide §2 (karakter 48×64,
  musuh sedang 64×64, boss 96×96), baris = arah
  (down,left,right,up), kolom = indeks frame; urutan animasi di
  dalam baris mengikuti kontrak style guide §6 (idle, walk, attack,
  hurt, death — jumlah frame final dikunci spec D02-H00).
  Dibaca via `AtlasTexture`/`SpriteFrames` region, padding 0.
- **Tiles: satu atlas per biome/area** (`tile_<area>_atlas.png`),
  sel 32×32, separation 0, dipakai sebagai `TileSetAtlasSource`.
  Varian tile = sel bersebelahan, bukan file terpisah.
- **Ikon & portrait: file individual** dulu (sederhana, import per
  file); packing atlas UI dievaluasi ulang di D02-H21 (optimasi
  atlas) bila jumlah file/draw call terbukti masalah — bukan
  ditebak sekarang.
- **Panel UI: PNG 9-slice** (`ui_*.png`), margin slice dicatat di
  nama scene/theme yang memakainya (D01-H06), bukan di nama file.
- Batas ukuran sheet/atlas **maks 2048×2048** (aman WebGL2/GLES3
  mobile lama); power-of-two **tidak wajib** karena mipmap mati
  (§4) — NPOT legal di target kita. Padding 0 aman karena filter
  Nearest + snap pixel: tidak ada bleeding antar sel; bila suatu
  hari mipmap/linear dihidupkan untuk aset tertentu, aset itu
  wajib padding ≥2px + alasan tertulis.
- Glow/efek selalu file `fx_` terpisah, tidak dibakar ke sprite
  badan (style guide: alpha badan hanya 0/255).

## 4. Setting pixel-crisp (sudah diterapkan)

Di `client/project.godot`:

```ini
[rendering]
textures/canvas_textures/default_texture_filter=0   ; 0 = Nearest
2d/snap/snap_2d_transforms_to_pixel=true

[importer_defaults]
texture={ "compress/mode": 0,          ; Lossless, bukan VRAM/lossy
          "mipmaps/generate": false,   ; skala hanya bilangan bulat
          "process/fix_alpha_border": true,
          "detect_3d/compress_to": 0,  ; jangan auto-VRAM dari deteksi 3D
          ... }
```

- `importer_defaults` berlaku otomatis untuk **setiap texture baru**
  yang masuk `assets/` — tidak perlu klik Import dock per file.
  File `.import` hasil generate **ikut di-commit** bersama PNG-nya.
- Override per file hanya dengan alasan tertulis di
  `docs/PROGRESS.md` (mis. latar `bg_` besar yang boleh lossy).
- `snap_2d_vertices_to_pixel` sengaja **tidak** dihidupkan:
  primitif `draw_*` lama (lingkaran/poligon HUD) akan bergerigi
  kasar; yang di-snap cukup transform (posisi sprite), sesuai
  style guide §1. Ditinjau ulang setelah HUD/sprite Hari 1-2 jadi.
- Stretch window masih `canvas_items` + `expand`; skala integer
  murni di jendela ganjil adalah urusan D01-H21 (kontras & scaling
  layar kecil), bukan diam-diam diubah di sini.

### Perbandingan sebelum / sesudah (D01-H04)

| Aspek | Sebelum | Sesudah |
|---|---|---|
| Folder aset | tidak ada; 0 texture di client | `client/assets/` 14 folder per jenis (§1) |
| Filter texture canvas | Linear (default Godot, tidak diset) | **Nearest** (`default_texture_filter=0`) |
| Snap posisi ke pixel | mati (default) | **hidup** (`snap_2d_transforms_to_pixel=true`) |
| Import texture baru | default editor: deteksi 3D bisa auto-VRAM, mipmap mengikuti preset | **lossless, mipmap mati, fix alpha border** via `importer_defaults` |
| Penamaan/atlas | tidak ada aturan | prefix + sheet grid + atlas tile (§2-3) |
| Bukti visual | — | `pipeline-pixel-crisp.png`: pola 32×32 ×8, Linear meleleh vs Nearest tegas |

Verifikasi nyata run ini: Godot 4.3 headless `--import` mengimpor
pola uji dengan `compress/mode=0`, `mipmaps/generate=false`,
`fix_alpha_border=true`, `detect_3d/compress_to=0` (dibaca dari
`.import` hasil generate); script headless membaca balik
`filter=0`, `snap=true`, pola termuat 32×32; run headless
`--quit-after 5` exit 0; server smoke 21/21 PASS.

## 5. Pola uji permanen

`client/assets/debug/pixel_test_pattern_32.png` (checker 1px, garis
1px, diagonal, blok palet, margin transparan) digenerate
`tools/make_pipeline_proof.py` dari `palette.gd`. Gunanya:
memverifikasi filter/snap/alpha di export Web/Android dan di device
nyata — tampilkan ×8, checker harus tetap kotak tegas. Jangan
dihapus/di-rename; regen hanya lewat tool-nya.

## 6. Checklist aset baru (sebelum commit)

1. Folder & nama sesuai §1-2; ukuran canvas sesuai style guide §2.
2. Warna subset `palette.gd` (token baru = keputusan palet dulu).
3. Alpha badan 0/255; glow di file `fx_` terpisah.
4. `.import` ikut ter-commit dan isinya lossless/tanpa mipmap
   (kecuali override beralasan tertulis).
5. Sheet/atlas ≤2048, sel grid persis, pivot sesuai style guide.
6. Lisensi tercatat (prosedural buatan sendiri / sumber + lisensi
   di docs) — aset tanpa lisensi jelas tidak masuk repo.
