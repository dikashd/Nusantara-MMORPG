# Font — judul pixel + body terbaca (D01-H07)

Sumber kebenaran di kode: `client/scripts/ui_theme.gd`
(`UiTheme.title_font()` / `body_font()` / `body_bold_font()`).
Jangan memakai `ThemeDB.fallback_font` di kode game — tampilan harus
identik di web/Android/iOS; fallback sistem hanya untuk glyph yang
tidak ada di font (mis. emoji di chat/nama pemain, diaktifkan lewat
`allow_system_fallback=true` di file `.import`).

## Pilihan

| Peran | Font | File | Ukuran |
|---|---|---|---|
| Judul | **Pixelify Sans** (variabel, wght 400–700) | `client/assets/fonts/PixelifySans-Variable.ttf` | 79.160 B |
| Body | **Atkinson Hyperlegible** Regular + Bold | `client/assets/fonts/AtkinsonHyperlegible-{Regular,Bold}.ttf` | 54.348 + 55.256 B |

Kandidat yang dibandingkan lewat spesimen render sebelum dipilih
(26 Des 2026): Silkscreen & Press Start 2P untuk judul (keduanya
terlalu lebar/teknis-arcade untuk judul "Mystic Nusa MMORPG";
Pixelify Sans mixed-case, terbaca, dan punya bobot variabel),
Inter variabel untuk body (877 KB dan digit/`Il1`/`O0` kurang berbeda
di 13px dibanding Atkinson yang memang dirancang untuk keterbacaan
rendah — penting untuk angka HP/gold di mobile).

## Lisensi (bersih, komersial boleh)

Keduanya **SIL Open Font License 1.1**, diambil tanpa modifikasi dari
repo resmi `google/fonts` (folder `ofl/pixelifysans/` dan
`ofl/atkinsonhyperlegible/`; file Pixelify upstream bernama
`PixelifySans[wght].ttf`, diganti nama file saja agar aman di path
`res://`). Teks lisensi lengkap ikut di repo dan wajib menyertai
distribusi game:

- `client/assets/fonts/LICENSE-PixelifySans.txt`
  (Copyright 2021 The Pixelify Sans Project Authors)
- `client/assets/fonts/LICENSE-AtkinsonHyperlegible.txt`
  (Copyright 2020 Braille Institute of America, Inc.)

OFL mengizinkan pemakaian, penanaman (embed) di game komersial, dan
redistribusi bersama game; yang dilarang hanya menjual file font-nya
sendiri. SHA-256 file terpasang:

```
9ba86cd010a4de309d263ceff8e8044092c9db7efda869620cb9ff1c4389e8a5  PixelifySans-Variable.ttf
7fb917c89019896d0b52ee84b7cbb3304c18cb90b19a62f5e32712bd23e97669  AtkinsonHyperlegible-Regular.ttf
5a3b0c8cc8ca545155150b4512a1fa248298df121c50d6557e651e61fbdab92f  AtkinsonHyperlegible-Bold.ttf
```

Katalog lisensi seluruh aset ada di `docs/LISENSI-ASET.md` (D01-H08).

## Aturan pakai

- **Judul pixel** (`title_font(700)`): judul layar login/karakter
  (32px), banner level-up/tumbang (40px), tombol SERANG (22px),
  angka damage, penanda quest `!`/`?`. `title_font(600)`: judul
  dialog NPC (24px), label zona di peta. `title_font(500)`: subjudul
  mendatang. Jangan untuk kalimat panjang/chat — keterbacaan kalah.
- **Body reguler** (default theme, 16px): label, input, tombol,
  chat, quest tracker, isi dialog. **Body tebal**: HUD, label target,
  tombol Potion, nameplate pemain/musuh/NPC (14px).
- Tidak ada file italic (hemat ukuran): `italics_font` RichTextLabel
  jatuh ke reguler, `bold_italics_font` ke tebal.
- Import judul: `antialiasing=0`, `hinting=0`,
  `subpixel_positioning=0` (tepi pixel kotak tegas). Body:
  anti-aliasing grayscale + hinting ringan (terbaca di ukuran kecil).
  Jangan mengubah tanpa alasan tertulis di `docs/PROGRESS.md`.
- Bobot variabel diatur lewat `variation_opentype` dengan kunci tag
  int `2003265652` (`wght`); kunci String `"wght"` diabaikan diam-diam
  oleh Godot 4.3 (terverifikasi probe D01-H07).

## Verifikasi (D01-H07, 26 Des 2026)

- Assert headless SEMUA PASS: `default_font` + font Button/LineEdit/
  Label/TooltipLabel/PopupMenu/ProgressBar/RichTextLabel = Atkinson
  Hyperlegible, judul = Pixelify Sans wght 700/600 ter-cache terpisah
  + clamp 400–700, cakupan glyph A–Z a–z 0–9 dan tanda baca UI
  (`.,!?/()[]%+-:;—–…'`) lengkap di ketiga file, lebar judul login
  331px dan "SERANG" 80px muat panel/tombolnya.
- Screenshot render asli (xvfb, mode `--shot`) login/world/combat/
  dialog diperiksa visual: judul pixel emas terbaca, body/HUD/
  nameplate/chat jelas, angka damage pixel ber-outline navy,
  tidak kosong/tumpang tindih baru/tofu. Screenshot README diperbarui.
- Godot 4.3 headless `--check-only` 6 script tersentuh exit 0,
  run headless `--quit-after 5` exit 0; server smoke PASS 21/21
  (tidak ada perubahan server).
