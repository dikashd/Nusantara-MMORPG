# Generator Sprite Prosedural Tingkat Lanjut — Nusantara MMORPG

**Dibangun D01-H05, 26 Desember 2026.** Library `tools/spritegen.py` adalah
alat bersama semua aset prosedural sprint (sprite 3 kelas Hari 2, tileset
Hari 3–4, ikon Hari 5–6, prop/FX sesudahnya): shading berlapis, ukiran
Nusantara, dan glow layer terpisah, semuanya mengikat
`docs/STYLE-GUIDE-PIXEL.md` §4–§5 dan palet beku
`client/scripts/palette.gd`. Bukti visual:
`docs/screenshots/spritegen-advanced.png` (digenerate
`tools/make_spritegen_proof.py`). Uji mandiri:
`python3 tools/spritegen.py --selftest`.

## Prinsip (tidak bisa ditawar generator)

- Warna dibaca dari `palette.gd` saat import — tidak ada hex lepas di
  generator/aset; warna opak hasil **wajib** subset palet
  (`validate()` melempar assert bila melanggar, checklist style guide §9).
- Alpha badan sprite hanya **0/255**. Semi-transparan hanya layer
  glow/bayangan/kabut dengan konvensi D01-H02: glow maks **46/255
  (~0,18)**, satu overlay, composite sekali (alpha menumpuk = blob,
  pelajaran moodboard D01-H01).
- Cahaya tetap **kiri-atas**; shading di-quantize ke langkah ramp
  material (3–5 token), tanpa gradasi halus/AA/pillow/dither di badan.
- Detail cluster **≥2px**; scatter tekstur deterministik per seed
  (seed sama = byte sama) dan bisa `wrap` untuk tile seamless.
- Outline **selektif** per material (`OUTLINE_FOR`: batu→`STONE_CARVED`,
  daun→`FOREST_DEEP`, genteng→`BRICK_DARK`, emas→`GOLD_DEEP`), boleh
  putus di sisi cahaya agar rim light terbaca. Dilarang `#000`/`NAVY_LINE`
  di dunia.

## API ringkas

```python
from spritegen import Sprite, RAMPS, carve_motif, motif_kawung, validate

s = Sprite(48, 64)                 # canvas sesuai style guide §2
s.rect(13, 18, 18, 52, "STONE")    # primitif: rect/hline/vline/ellipse/
                                   # polygon/line/px — semua token palet
s.shade_cylinder(RAMPS["stone"])   # shading berlapis (di bawah)
carve_motif(s, motif_kawung(24, 34, 10))
s.add_outline("STONE_CARVED", break_light=True)
validate(s.img, "nama_aset")       # subset palet + alpha 0/255
```

### Shading berlapis (`RAMPS`: stone/moss/brick/gold/navy/maroon/indigo/skin/lantern)

| Fungsi | Untuk | Cara |
|---|---|---|
| `shade_cylinder(ramp, bands=…)` | tiang, batang, badan, kendi | posisi relatif per baris di-quantize ke ramp, terang kiri → gelap kanan; `bands` mengatur lebar tiap langkah (bidang rata = bands ekstrem) |
| `shade_sphere(ramp, cx, cy, r)` | bola, buah, helm, kendi bulat | jarak dari titik cahaya kiri-atas di-quantize |
| `shade_bevel(ramp, hi, sh)` | panel batu, peti, lempeng, kotak api | highlight tepi atas/kiri, bayangan tepi bawah/kanan di atas isi |
| `rim_light(token, sides)` | tepi menghadap cahaya/bulan | 1px terang, outline putus di sisi itu |
| `scatter(token, n, seed, region, mask, wrap)` | lumut, bintik batu, helai rumput | cluster 2×1–3×2 deterministik, hanya di atas mask, `wrap` = seamless |
| `add_outline(token, break_light)` | semua sprite dunia | outline 1px selektif |

Mask per bagian: tangkap `s.mask()` (atau subset per warna/region)
**sebelum** shading untuk mengarsir bagian berbeda dengan teknik berbeda
— contoh kotak api lentera di-bevel sementara batangnya di-silinder
(`make_spritegen_proof.py: make_lantern`).

### Ukiran (motif = himpunan titik, diukir ke mask permukaan)

- `motif_kawung(cx, cy, r)` — 4 kelopak + ketupat tengah.
- `motif_tumpal(x, y, w, h, n, point_up)` — deret segitiga pucuk rebung.
- `motif_sulur(x, y, length, amp, vertical, phase)` — batang gelombang +
  daun 2×1 selang-seling + ujung melingkar.
- `motif_parang(x, y, w, h, gap)` — garis diagonal lereng untuk kain.
- `motif_frame(x, y, w, h, corner)` — bingkai ganda + ketupat sudut
  (panel batu & panel UI navy-emas).
- `carve_motif(sprite, pts, dark, hi)` — **carve-emboss**: garis gelap
  1px + highlight 1px tepat di bawahnya, sehingga ukiran terbaca relief
  kena cahaya kiri-atas, bukan gambar tempel. Interior ukiran memakai
  langkah ramp tergelap material, bukan hitam.
- `inlay_motif(sprite, pts)` — tatahan emas di permukaan gelap
  (panel UI, sabuk, peti): isi `GOLD`, sisi atas `GOLD_BRIGHT`.

Motif baru ditambah sebagai fungsi pengembali himpunan titik di
`spritegen.py` + contoh di lembar bukti; jangan menggambar motif ad-hoc
di script aset.

### Glow (layer terpisah, alpha bertingkat 46/34/22/12)

- `make_glow(w, h, cx, cy, radius, color, ry)` — glow radial elips
  cincin bertingkat tepi keras ala pixel-art (lentera, api, portal).
- `glow_from_mask(sprite, color, radius)` — glow mengikuti bentuk
  sprite (bilah keris menyala, tongkat dukun): dilasi mask bertahap,
  alpha menurun per cincin jarak; badan sprite tidak ikut terisi.
  **Beri padding canvas** ≥ radius agar cincin tidak terpotong tepi.
- Hasil glow adalah `Image` RGBA terpisah: simpan sebagai file FX
  sendiri (`fx_*`, pipeline D01-H04) atau composite sekali saat
  render bukti. Di Godot, tampilkan sebagai sprite aditif/overlay di
  atas badan — jangan dibakar ke tekstur badan (alpha badan 0/255).

## Alur membuat aset baru

1. Canvas + pivot sesuai style guide §2; siluet dulu (isi token tengah
   ramp), terbaca 1:1 sebelum detail.
2. Shading per bagian (mask), lalu ukiran/tatahan, scatter tekstur,
   rim light, outline selektif terakhir.
3. Glow sebagai layer/file terpisah bila senjata/api menyala.
4. `validate()` + contact sheet diperiksa visual (checklist §9);
   catat seed & fungsi yang dipakai di entri PROGRESS task-nya
   (lisensi bersih: prosedural buatan sendiri dari palet).
5. Simpan mengikuti penamaan/folder `docs/PIPELINE-ASSET.md`
   (`chr_/enemy_/npc_/tile_/prop_/fx_/icon_…`), import pixel-crisp
   sudah jadi default project (D01-H04).

## Batas yang disengaja

Generator ini menggambar bentuk geometris + motif; anatomi karakter
Hari 2 tetap digambar per kelas memakai primitif + shading di sini
(bukan figur acak). Variasi NPC/musuh dibuat dari parameter (ramp,
motif, seed scatter, proporsi), bukan noise acak — siluet dan warna
kelas harus tetap terbaca (style guide §3).
