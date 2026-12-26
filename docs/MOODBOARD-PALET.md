# Moodboard & Palet Final — D01-H01

**Tanggal:** 26 Desember 2026, 00:10 WIB (Hari 1 sprint 14 hari).
**Sumber kebenaran warna:** `client/scripts/palette.gd` (57 konstanta).
Kode client baru **wajib** memakai konstanta `Palette.*`, bukan `Color(...)`
lepas — warna lepas adalah penyebab utama visual belang antar-task.
**Moodboard:** `docs/screenshots/moodboard-palet.png` (scene prosedural
pembuktian palet + contoh panel UI + swatch), digenerate ulang kapan pun
dengan `python3 tools/make_moodboard.py` — script membaca hex langsung dari
`palette.gd`, jadi moodboard tidak bisa drift dari kode.

![Moodboard & palet final](screenshots/moodboard-palet.svg)

## Arah visual (keputusan)

Satu kalimat: **lentera hangat melawan biru malam di atas batu candi
berlumut, dibingkai UI navy-emas.** Ini menerjemahkan referensi Nusantara RPG
(Mystic Nusa) ke token warna yang bisa dipakai semua task Hari 1–4 tanpa
menebak ulang:

- **UI navy gelap + emas** — panel `#10182E`–`#1B2748`, border/ornamen emas
  `#D4A437`–`#F2C94C`. Emas adalah aksen, bukan isian: border, ornamen
  sudut, judul, angka gold, rarity legendary. Panel tidak pernah diisi emas.
- **Batu coklat berukir** — ramp 5 tingkat `STONE_CARVED #2A221C` →
  `STONE_HIGHLIGHT #C9B18C` untuk candi, paving, pilar. Ukiran selalu
  `STONE_CARVED` di atas badan `STONE`, tepi kena cahaya `STONE_HIGHLIGHT`.
- **Hijau lumut** — `FOREST_DEEP #16281C` (hutan malam), `MOSS #3E6B3A`
  (lumut di batu, rumput teduh), `GRASS #4E7A3E` (desa siang),
  `MOSS_LIGHT/LEAF_HIGHLIGHT` hanya untuk titik kena cahaya. Hijau jenuh
  papan-catur lama (audit D01-H00) **pensiun**.
- **Merah bata** — genteng joglo `ROOF #B5502F` dengan bayangan
  `BRICK_DARK #6E2B20` dan tepi `BRICK_LIGHT #D17A4A`. Satu-satunya merah
  besar di dunia; merah lain hanya sinyal (HP, danger, kelas Pendekar).
- **Kabut biru-abu** — `FOG #8FA3BC` / `MIST #C7D2E0` selalu dengan alpha
  rendah (moodboard: 30–64/255, pita putus-putus). Kabut pekat menelan
  scene — terbukti di draf moodboard pertama, diperbaiki jadi overlay tipis.
- **Lentera oranye-emas** — tiga tingkat `LANTERN_EMBER #E07B2A` (glow
  luar) → `LANTERN_FLAME #FFB84D` → `LANTERN_CORE #FFE3A3` (inti). Glow
  digambar sekali sebagai overlay alpha rendah; menumpuk alpha berulang
  menghasilkan blob oranye pekat (juga terbukti di draf pertama).

## Proporsi pemakaian (panduan 70/20/10)

| Lapisan | ±Porsi layar | Warna |
|---|---|---|
| Latar & dunia gelap | 70% | navy malam, `FOREST_DEEP`, `STONE_SHADOW`, kabut |
| Badan utama | 20% | `STONE`, `MOSS/GRASS`, `BRICK/ROOF`, panel navy |
| Aksen & sinyal | 10% | emas, lentera, bar HP/MP/XP, warna kelas/rarity |

Kalau emas/lentera sudah >10% layar, scene terasa ramai dan sinyal gameplay
(HP merah, telegraph `DANGER`) kehilangan daya beda.

## Aturan pakai

1. **Teks di atas navy:** `TEXT_PARCHMENT` utama, `TEXT_MUTED` sekunder,
   `GOLD_BRIGHT` untuk judul/angka penting. `TEXT_DISABLED` hanya untuk
   elemen nonaktif, tidak pernah untuk info yang harus dibaca.
2. **Bar status:** HP merah `#D64541`, MP biru `#3A7BD5`, XP ungu `#8B5CF6`,
   masing-masing di atas versi gelapnya (`HP_DARK` dll.) + highlight putih
   tipis di tepi atas. Angka di dalam bar wajib outline `NAVY_LINE` 1px
   (kontras mentah parchment-di-HP hanya 3,61:1 — lihat tabel).
3. **Kelas:** Pendekar merah `#C0392B`, Dukun ungu `#7D5BA6`, Pemburu hijau
   `#3F8F5F` — dipakai di ikat kepala/kain aksen + kartu karakter, bukan
   mengecat seluruh badan.
4. **Rarity:** common abu-biru → uncommon hijau → rare biru → epic ungu →
   legendary emas terang. Warna rarity hanya untuk nama/border item.
5. **Sinyal gameplay tidak dekoratif:** `DANGER` hanya telegraph/aggro,
   `HEAL` hanya angka heal, `CRIT` hanya damage kritis.
6. **Siang vs malam:** palet yang sama; siang = naikkan porsi
   `GRASS/STONE_LIGHT/MIST`, malam = `NAVY_*`/`FOREST_DEEP` + lentera.
   Jangan membuat palet siang terpisah (siklus Hari 11 memakai modulasi).
7. **Macan Kumbang** (koreksi audit): badan hitam-biru `NAVY_ABYSS`/
   `STONE_CARVED` dengan kilau `NAVY_PANEL_3`, mata `LANTERN_FLAME` —
   bukan oranye harimau. Dikerjakan saat sprite musuh Hari 4.

## Kontras terukur (WCAG, dihitung dari hex final)

| Pasangan | Rasio | Putusan |
|---|---|---|
| `TEXT_PARCHMENT` di `NAVY_PANEL` | 14,49:1 | teks utama ✓ |
| `TEXT_PARCHMENT` di `NAVY_PANEL_2` | 12,08:1 | header panel ✓ |
| `GOLD_BRIGHT` di `NAVY_PANEL` | 11,10:1 | judul/angka ✓ |
| `TEXT_MUTED` di `NAVY_PANEL` | 9,69:1 | teks sekunder ✓ |
| `GOLD` di `NAVY_PANEL` | 7,69:1 | label aksen ✓ |
| `NAVY_ABYSS` di `GOLD_BRIGHT` | 12,02:1 | teks di tombol emas ✓ |
| `TEXT_DISABLED` di `NAVY_PANEL` | 3,97:1 | hanya nonaktif |
| `TEXT_PARCHMENT` di `HP` | 3,61:1 | wajib outline gelap |

## Pemetaan ke task berikutnya

- D01-H02 (RINGAN): review palet ini, catat keputusan — tanpa render berat.
- D01-H03: style guide pixel memakai ramp shading di sini (tiap material
  punya gelap→terang; outline sprite `STONE_CARVED`/`NAVY_LINE`, bukan hitam
  murni).
- D01-H06/H09/H11/H13/H14: UI theme, login, HUD, chat/dialog dibangun dari
  token navy-emas + bar di atas persis seperti contoh panel moodboard.
- D01-H17–H19: vignette `NAVY_ABYSS`, kabut `FOG` alpha rendah, lentera
  3 tingkat, kunang-kunang `GOLD_BRIGHT`.
- Hari 2–4: sprite kelas/busana (`CLASS_*`, `CLOTH_*`, `SKIN`), tileset
  desa/hutan/candi (`STONE_*`, `MOSS/GRASS`, `BRICK/ROOF`).

## Catatan lisensi

Seluruh warna dipilih sendiri untuk project ini (tanpa mengambil palet/asset
berhak cipta); moodboard digambar prosedural oleh `tools/make_moodboard.py`
(seed tetap). Tidak ada asset eksternal pada task ini.

## Review D01-H02 (26 Des 2026, 01:10 WIB) — keputusan mengikat

Review ringan tanpa render: 57 token diukur ulang (kontras WCAG pasangan
tambahan, luminansi ramp, jarak warna yang rawan tertukar) dan pemakaian di
kode diperiksa. **Keputusan utama: seluruh hex DIBEKUKAN sebagai palet v1** —
tidak ada perubahan warna di task ini. Mengubah hex sesudah ini wajib lewat
entri `docs/PROGRESS.md` + generate ulang moodboard di commit yang sama.

### Terverifikasi baik

- Semua ramp luminansinya monoton naik: navy 5 tingkat, emas 5, batu 5,
  hijau 5, bata 4, lentera 3, dan pasangan gelap/terang HP/MP/XP. Shading
  sprite/tile (D01-H03) aman memakai urutan ramp apa adanya.
- Teks sekunder aman lebih jauh dari tabel awal: `TEXT_MUTED` di
  `NAVY_PANEL_2` 8,08:1 dan di `NAVY_PANEL_3` (hover) 6,60:1; `GOLD` di
  `NAVY_PANEL_2` 6,41:1. Teks di tombol emas: `NAVY_ABYSS` di `GOLD` 8,32:1.
- `LANTERN_FLAME` di `NIGHT_SKY` 10,60:1 dan `FOG` di `NIGHT_SKY` 7,06:1 —
  lentera/kabut terbaca di latar malam tanpa perlu dinaikkan.

### Aturan pakai tambahan (dari hasil ukur)

1. **Outline angka bar berlaku untuk SEMUA bar**, bukan hanya HP:
   parchment di `MP` 3,47:1 dan di `XP` 3,48:1 (HP 3,61:1). Angka di dalam
   bar HP/MP/XP/stamina wajib outline `NAVY_LINE` 1px atau ditaruh di
   segmen gelap bar (`HP_DARK` 8,04:1).
2. **Warna kelas bukan warna teks kecil.** Di `NAVY_PANEL`: Pendekar 3,24:1,
   Dukun 3,29:1, Pemburu 4,45:1. Nama kelas ditulis parchment/emas dengan
   chip/kain warna kelas di sampingnya; warna kelas murni hanya untuk aksen
   besar (kain, kartu, portrait frame).
3. **`GOLD_BRONZE` (4,63:1) dan `TEXT_DISABLED` (3,31–3,97:1) bukan teks
   info** — bronze hanya border redup/ornamen, disabled hanya elemen mati.
4. **Telegraph `DANGER` tidak boleh mengandalkan warna saja.** `DANGER`
   nyaris identik dengan `HP` (jarak RGB 0,076) dan kontras luminansinya di
   atas `GRASS` hanya 1,28:1, di atas `STONE` 1,68:1. Telegraph wajib:
   isian `DANGER` alpha + tepi `NAVY_LINE`/putih tegas + denyut/animasi,
   supaya terbaca di rumput maupun batu dan beda dari bar HP.
5. **Keluarga oranye dipisah konteks:** `CRIT` #FF8C42, `LANTERN_EMBER`
   #E07B2A, `BRICK_LIGHT` #D17A4A satu rumpun hue 21–27°. `CRIT` hanya teks
   melayang besar + outline; lentera hanya glow dunia; bata hanya genteng.
   Begitu pula hijau `HEAL`/`STAMINA`/`CLASS_PEMBURU`/`MOSS`/`GRASS`:
   bedakan lewat ikon, posisi, dan label — bukan hue semata (juga aman
   untuk pemain buta warna merah-hijau: HP vs stamina/heal wajib beda
   posisi + label, MP vs XP wajib label).
6. **Pasangan nyaris sama itu disengaja, wajib pemisah:** `NAVY_PANEL`
   ≈ `NIGHT_SKY` (jarak 0,036) → panel di atas langit malam wajib border
   emas/`NAVY_LINE`, tidak pernah polos. `GOLD_PALE` ≈ `LANTERN_CORE`
   (0,031) → pale hanya teks/kilau UI, core hanya inti api dunia.
   `MOSS` ≈ `GRASS` (0,087) → tileset membedakan lewat tekstur/pola
   (lumut = bercak di batu, rumput = bidang tanah), bukan hue.
7. **Alias rarity adalah duplikat hex yang disengaja** (`RARITY_RARE`=`MP`,
   `EPIC`=`XP`, `UNCOMMON`=`STAMINA`, `COMMON`=`TEXT_MUTED`,
   `LEGENDARY`=`GOLD_BRIGHT`): token semantik terpisah supaya bisa
   menyimpang nanti; mengubah warna bar tidak otomatis mengubah rarity —
   review keduanya.
8. **Konvensi alpha:** bayangan tanah hitam alpha 0,30; kabut `FOG`/`MIST`
   alpha 0,12–0,25 per pita; glow lentera satu overlay alpha ≤0,18 (jangan
   ditumpuk berulang — blob pekat, terbukti di draf moodboard pertama).

### Token yang belum ada — ditambah di task pemiliknya, bukan sekarang

Air sungai, kayu, jalan tanah/pasir (tileset D01-H03/H04 & Hari 3); token
musuh Tuyul/Hantu/Macan Kumbang (Hari 4, Macan sudah diputuskan hitam-biru
di atas); toast sukses/error dan latar input (UI D01-H06/H13 — coba dulu
`HEAL`/`DANGER` + `NAVY_ABYSS`, token baru hanya bila terbukti kurang).
Penanda quest `!` memakai `GOLD_BRIGHT`, `?` memakai `TEXT_MUTED`, ring
target memakai `GOLD` (kawan) / `DANGER` + tepi gelap (musuh) — tanpa token
baru. Token baru wajib masuk ramp yang ada dan dicatat di PROGRESS.

### Utang migrasi (dicatat, dikerjakan bertahap)

`Palette.*` saat ini dipakai **0 kali** di kode; masih ada 75 `Color(...)`
lepas di `world.gd` (22), `enemy.gd` (19), `npc.gd` (13), `entity.gd` (12),
`main.gd` (9). Tidak ada rewrite besar-besaran: tiap task redesign
memigrasi file yang disentuhnya (UI theme/login/HUD → `main.gd`, sprite
Hari 2 → `entity.gd`/`npc.gd`, peta Hari 3–4 → `world.gd`/`enemy.gd`), dan
grep `Color(` di file itu harus bersih dari warna lepas saat task-nya
selesai (alpha hitam/putih untuk bayangan/flash dikecualikan).
