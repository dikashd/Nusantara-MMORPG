class_name Palette
extends RefCounted
## Palet final Nusantara MMORPG (D01-H01, 26 Des 2026).
## SATU-SATUNYA sumber kebenaran warna client: kode baru WAJIB memakai
## konstanta di sini, jangan menulis Color(...) lepas. Dokumen + moodboard:
## docs/MOODBOARD-PALET.md dan docs/screenshots/moodboard-palet.png.
## Arah visual: UI navy gelap + ornamen emas, dunia batu coklat berukir,
## hijau lumut, merah bata genteng, kabut biru-abu, lentera oranye-emas
## melawan biru malam (setara referensi Nusantara RPG di Mystic Nusa).

# --- UI navy (panel, latar, garis) ---
const NAVY_ABYSS := Color("0a0f1f") ## latar terdalam / vignette
const NAVY_PANEL := Color("10182e") ## panel utama
const NAVY_PANEL_2 := Color("1b2748") ## panel terangkat / header
const NAVY_PANEL_3 := Color("27355c") ## hover / elemen aktif
const NAVY_LINE := Color("060a16") ## garis pemisah & outline UI

# --- Emas (border, ornamen, aksen) ---
const GOLD_DEEP := Color("8a6414") ## bayangan ornamen
const GOLD_BRONZE := Color("a87b1f") ## border redup / nonaktif
const GOLD := Color("d4a437") ## border & aksen utama
const GOLD_BRIGHT := Color("f2c94c") ## highlight, judul, legendary
const GOLD_PALE := Color("ffe9a8") ## kilau tertinggi / teks di atas emas gelap

# --- Teks ---
const TEXT_PARCHMENT := Color("f2e8d5") ## teks utama di atas navy
const TEXT_MUTED := Color("b9c0d4") ## teks sekunder
const TEXT_DISABLED := Color("828cab") ## nonaktif (bukan untuk info penting)

# --- Batu candi (coklat batu) ---
const STONE_CARVED := Color("2a221c") ## ukiran / celah terdalam
const STONE_SHADOW := Color("3b312a") ## sisi bayangan
const STONE := Color("6b5a4a") ## badan batu utama
const STONE_LIGHT := Color("9a8468") ## sisi terang
const STONE_HIGHLIGHT := Color("c9b18c") ## tepi kena cahaya lentera/bulan

# --- Lumut & hutan (hijau lumut) ---
const FOREST_DEEP := Color("16281c") ## hutan malam / bayangan pohon
const MOSS := Color("3e6b3a") ## lumut di batu & rumput teduh
const GRASS := Color("4e7a3e") ## rumput desa siang
const MOSS_LIGHT := Color("6fa055") ## lumut kena cahaya
const LEAF_HIGHLIGHT := Color("a8c686") ## pucuk daun / kunang-kunang redup

# --- Merah bata (genteng & bata) ---
const BRICK_DARK := Color("6e2b20") ## genteng bayangan
const BRICK := Color("9c4030") ## bata utama
const ROOF := Color("b5502f") ## genteng joglo kena cahaya
const BRICK_LIGHT := Color("d17a4a") ## tepi genteng / tanah liat terang

# --- Malam, kabut, bulan ---
const NIGHT_SKY := Color("0d1526") ## langit malam
const FOG := Color("8fa3bc") ## kabut berlapis (pakai dengan alpha)
const MIST := Color("c7d2e0") ## kabut tipis dekat tanah
const MOON := Color("e8eef7") ## bulan & kilau air

# --- Lentera (cahaya hangat) ---
const LANTERN_EMBER := Color("e07b2a") ## bara / glow luar
const LANTERN_FLAME := Color("ffb84d") ## api lentera
const LANTERN_CORE := Color("ffe3a3") ## inti api terpanas

# --- Bar status ---
const HP := Color("d64541")
const HP_DARK := Color("7e2320")
const MP := Color("3a7bd5")
const MP_DARK := Color("1e4a86")
const XP := Color("8b5cf6")
const XP_DARK := Color("55309e")
const STAMINA := Color("57b25e")

# --- Kelas karakter ---
const CLASS_PENDEKAR := Color("c0392b") ## merah kain pendekar
const CLASS_DUKUN := Color("7d5ba6") ## ungu jubah dukun
const CLASS_PEMBURU := Color("3f8f5f") ## hijau hutan pemburu

# --- Busana & kain ---
const CLOTH_INDIGO := Color("2e4370") ## batik indigo
const CLOTH_MAROON := Color("7a2e35") ## kain marun
const CLOTH_CREAM := Color("e8dcc0") ## kain krem / ikat kepala terang
const SKIN := Color("c98d64") ## kulit dasar (variasikan ±10% per NPC)
const SKIN_SHADOW := Color("9c6a48")

# --- Rarity item (tooltip D01-H15) ---
const RARITY_COMMON := Color("b9c0d4")
const RARITY_UNCOMMON := Color("57b25e")
const RARITY_RARE := Color("63a4f5")
const RARITY_EPIC := Color("a87ff5")
const RARITY_LEGENDARY := Color("f2c94c")

# --- Sinyal gameplay (jangan dipakai dekoratif) ---
const DANGER := Color("e5484d") ## telegraph musuh, aggro
const HEAL := Color("6fce62") ## angka heal
const CRIT := Color("ff8c42") ## damage kritis
