# Katalog Lisensi Aset & Dependensi — Nusantara MMORPG

Dicatat D01-H08 (26 Des 2026). Ini daftar **seluruh** aset/dependensi
pihak ketiga di repo; semua yang tidak tercantum di sini adalah karya
sendiri proyek ini (kode, sprite prosedural, screenshot render).
Aturan: aset eksternal baru **wajib** ditambahkan ke katalog ini pada
commit yang sama dengan penambahannya — sumber, lisensi, dan hash bila
berupa file biner. Tanpa entri katalog = aset tidak boleh masuk repo.

## Font (satu-satunya aset biner pihak ketiga)

Keduanya SIL Open Font License 1.1, tanpa modifikasi, dari repo resmi
`google/fonts`. Detail pemakaian + SHA-256 di `docs/FONT.md`; teks
lisensi lengkap ikut di repo dan **wajib menyertai distribusi game**:

| File | Pemegang hak | Lisensi | Teks lisensi |
|---|---|---|---|
| `client/assets/fonts/PixelifySans-Variable.ttf` | Copyright 2021 The Pixelify Sans Project Authors | OFL 1.1 | `client/assets/fonts/LICENSE-PixelifySans.txt` |
| `client/assets/fonts/AtkinsonHyperlegible-Regular.ttf` | Copyright 2020 Braille Institute of America, Inc. | OFL 1.1 | `client/assets/fonts/LICENSE-AtkinsonHyperlegible.txt` |
| `client/assets/fonts/AtkinsonHyperlegible-Bold.ttf` | Copyright 2020 Braille Institute of America, Inc. | OFL 1.1 | (file yang sama) |

OFL mengizinkan embed + redistribusi bersama game komersial; dilarang
hanya menjual file font-nya sendiri. Nama font bukan Reserved Font Name
yang dilanggar karena file tidak dimodifikasi (Pixelify hanya diganti
nama file dari `PixelifySans[wght].ttf` agar aman di path `res://`).
SHA-256 ketiga file terverifikasi ulang cocok dengan `docs/FONT.md`
pada D01-H08.

## Aset visual — semua buatan sendiri, tanpa lisensi pihak ketiga

- Sprite/tile/prop/fx/ikon/portrait: digenerate prosedural oleh
  `tools/spritegen.py` dari palet sendiri (`client/scripts/palette.gd`)
  — lihat `docs/GENERATOR-SPRITE.md`. Belum ada satu pun sprite eksternal
  di `client/assets/sprites|tiles|props|fx|ui/` (baru `.gitkeep`).
- `client/assets/debug/pixel_test_pattern_32.png`: pola uji prosedural
  sendiri (D01-H04).
- Tekstur panel/tombol UI: digenerate runtime oleh
  `client/scripts/ui_theme.gd`, tidak ada file gambar UI eksternal.
- `client/icon.svg`: gambar vektor sederhana buatan sendiri.
- `docs/screenshots/*.png/.svg`: render game sendiri + lembar bukti
  prosedural (`tools/make_*.py`); font di dalam screenshot ter-render
  sebagai gambar, bukan redistribusi file font.
- Motif ukiran (kawung, tumpal, sulur, parang): motif batik/arsitektur
  tradisional Nusantara, digambar ulang prosedural sebagai himpunan
  titik — bukan menyalin karya seniman tertentu.

## Dependensi runtime

| Dependensi | Versi terkunci | Lisensi | Catatan |
|---|---|---|---|
| `ws` (server, satu-satunya dependensi npm) | 8.23.4 (`server/package-lock.json`) | MIT | Server saja, tidak ikut client |
| Godot Engine 4.3 (client) | 4.3 | MIT | Engine tidak ada di repo; build ekspor menyertakan engine — sertakan pemberitahuan lisensi Godot di layar kredit saat rilis |
| Node.js (server) | >= 22.5 | MIT | Runtime server, tidak didistribusikan ke pemain |

Tidak ada dependensi lain: client GDScript murni tanpa addon/plugin
pihak ketiga, server tanpa framework selain `ws`, tools Python hanya
stdlib + Pillow (alat build lokal, tidak didistribusikan).

## Aturan menambah aset eksternal (mengikat)

1. Lisensi yang diterima: karya sendiri, OFL, MIT/BSD/Apache-2.0,
   CC0, atau CC-BY (dengan atribusi tertulis di katalog ini + layar
   kredit). **Ditolak:** CC-BY-NC, CC-BY-ND, "free for personal use",
   aset tanpa lisensi jelas, dan rip dari game lain.
2. Entri katalog pada commit yang sama: nama file, sumber (URL/repo),
   pemegang hak, lisensi, tanggal diambil, SHA-256 untuk biner, dan
   apakah dimodifikasi.
3. Teks lisensi ikut di repo di samping aset (pola `LICENSE-*.txt` di
   folder font) dan ikut dalam paket distribusi.
4. Audio mendatang (musik/sfx, folder `client/assets/audio/` masih
   kosong): aturan sama; rekaman/generate sendiri dicatat sebagai
   karya sendiri beserta alat pembuatnya.
5. Aset hasil generate AI (bila kelak dipakai, mis. ilustrasi):
   catat alat + tanggal + prompt ringkas di katalog; pastikan syarat
   layanan alatnya mengizinkan pemakaian komersial sebelum masuk repo.
