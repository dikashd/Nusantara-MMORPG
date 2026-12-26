#!/usr/bin/env python3
"""Lembar spesimen style guide pixel 16-bit (D01-H03).

Membuktikan aturan docs/STYLE-GUIDE-PIXEL.md secara visual: anatomi sprite
karakter 48x64, tile 32x32 (rumput/batu candi/genteng/jalan + uji seam 3x3),
outline selektif vs hitam pekat vs pillow shading, ramp shading dari palet,
dan tangga skala ikon/karakter/musuh/boss. Semua warna art dibaca dari
client/scripts/palette.gd dan diverifikasi subset palet (pixel opak).
Bukan aset game final — spesimen acuan untuk generator (D01-H05) & sprite
Hari 2. Jalankan: python3 tools/make_style_specimen.py
"""
import base64
import random
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
PALETTE_GD = ROOT / "client/scripts/palette.gd"
OUT_PNG = ROOT / "docs/screenshots/style-guide-pixel.png"
OUT_SVG = ROOT / "docs/screenshots/style-guide-pixel.svg"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

PAL = {}
for name, hexv in re.findall(r'const (\w+) := Color\("([0-9a-f]{6})"\)',
                             PALETTE_GD.read_text()):
    PAL[name] = tuple(int(hexv[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def C(name, a=255):
    r, g, b, _ = PAL[name]
    return (r, g, b, a)


def check_palette(img, label):
    """Pixel opak art wajib subset palet; alpha hanya 0/255 di badan sprite."""
    bad = [px for px in img.getdata() if px[3] == 255 and px not in PAL.values()]
    semi = sum(1 for px in img.getdata() if 0 < px[3] < 255)
    assert not bad, f"{label}: warna di luar palet {set(bad)}"
    assert semi == 0, f"{label}: {semi} pixel semi-transparan di badan art"
    return len({px for px in img.getdata() if px[3] == 255})


def add_outline(img, color_name):
    """Outline 1px: pixel transparan yang bersebelahan pixel opak."""
    w, h = img.size
    px = img.load()
    solid = {(x, y) for y in range(h) for x in range(w) if px[x, y][3] == 255}
    for x, y in list(solid):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in solid:
                px[nx, ny] = C(color_name)
    return img


# ---------- Sprite karakter contoh 48x64 (Pendekar, hadap depan) ----------
def make_character():
    img = Image.new("RGBA", (48, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def r(x, y, w, h, name):
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=C(name))

    # Ikat kepala marun + simpul samping + pita emas
    r(16, 4, 16, 7, "CLOTH_MAROON"); r(16, 4, 16, 2, "BRICK")
    r(31, 6, 5, 8, "CLOTH_MAROON"); r(16, 10, 16, 2, "GOLD")
    r(22, 6, 4, 4, "GOLD_BRIGHT")                       # bros tengah
    # Kepala & wajah
    r(17, 12, 14, 12, "SKIN"); r(17, 21, 14, 3, "SKIN_SHADOW")
    r(19, 16, 3, 1, "STONE_CARVED"); r(26, 16, 3, 1, "STONE_CARVED")  # alis
    r(20, 18, 2, 3, "STONE_CARVED"); r(26, 18, 2, 3, "STONE_CARVED")  # mata 2x3
    r(22, 22, 4, 1, "SKIN_SHADOW")                       # mulut
    r(22, 24, 4, 3, "SKIN_SHADOW")                       # leher
    # Torso: rompi merah pendekar, dada krem, selempang emas diagonal
    r(15, 27, 18, 16, "CLASS_PENDEKAR"); r(15, 27, 3, 16, "BRICK")
    r(21, 27, 6, 8, "CLOTH_CREAM")
    for i in range(9):
        r(16 + i * 2, 36 - i, 3, 2, "GOLD")
    r(15, 41, 18, 3, "STONE_SHADOW"); r(22, 41, 4, 3, "GOLD_BRIGHT")  # sabuk
    # Lengan: lengan baju + kulit + tangan
    r(10, 28, 5, 7, "CLASS_PENDEKAR"); r(33, 28, 5, 7, "CLASS_PENDEKAR")
    r(11, 35, 4, 7, "SKIN"); r(33, 35, 4, 7, "SKIN")
    r(11, 42, 4, 3, "SKIN_SHADOW"); r(33, 42, 4, 3, "SKIN_SHADOW")
    # Keris di tangan kanan: gagang emas, bilah terang (glow = layer terpisah)
    r(37, 40, 3, 4, "GOLD"); r(38, 44, 2, 9, "MOON"); r(38, 53, 1, 3, "MOON")
    # Kain indigo bermotif titik batik
    r(16, 44, 16, 12, "CLOTH_INDIGO"); r(16, 44, 16, 2, "NAVY_PANEL_3")
    for yy in (48, 52):
        for xx in (19, 24, 29):
            r(xx, yy, 2, 2, "GOLD")
    r(16, 54, 16, 2, "GOLD_BRONZE")
    # Kaki & sandal
    r(18, 56, 5, 5, "SKIN"); r(26, 56, 5, 5, "SKIN")
    r(17, 61, 7, 3, "STONE_SHADOW"); r(25, 61, 7, 3, "STONE_SHADOW")
    # Rim light 1px sisi kiri-atas (cahaya bulan/lentera dari kiri atas)
    r(16, 4, 2, 7, "BRICK_LIGHT"); r(15, 27, 1, 16, "BRICK_LIGHT")
    return add_outline(img, "STONE_CARVED")


# ---------- Tile 32x32 ----------
def tile_grass():
    img = Image.new("RGBA", (32, 32), C("GRASS"))
    d = ImageDraw.Draw(img)
    rng = random.Random(11)
    for _ in range(26):  # bercak lumut teduh, wrap agar seamless
        x, y = rng.randrange(32), rng.randrange(32)
        for dx in range(rng.choice((2, 3, 4))):
            for dy in range(2):
                d.point(((x + dx) % 32, (y + dy) % 32), fill=C("MOSS"))
    for _ in range(46):  # helai rumput 1x2-3px, ujung terang
        x, y = rng.randrange(32), rng.randrange(32)
        d.point((x, y), fill=C("MOSS_LIGHT"))
        d.point((x, (y + 1) % 32), fill=C("MOSS"))
        if rng.random() < 0.25:
            d.point((x, (y - 1) % 32), fill=C("LEAF_HIGHLIGHT"))
    return img


def tile_stone():
    img = Image.new("RGBA", (32, 32), C("STONE"))
    d = ImageDraw.Draw(img)
    rng = random.Random(22)
    for row in range(4):  # susunan bata batu 16x8, sambungan selang-seling
        y = row * 8
        d.line([(0, y), (31, y)], fill=C("STONE_LIGHT"))       # bibir terang
        d.line([(0, y + 7), (31, y + 7)], fill=C("STONE_SHADOW"))
        off = 0 if row % 2 == 0 else 8
        for x in (off, off + 16):
            d.line([(x % 32, y), (x % 32, y + 7)], fill=C("STONE_SHADOW"))
    for _ in range(30):  # bintik lumut di celah bawah
        x, y = rng.randrange(32), rng.choice((6, 7, 14, 15, 22, 23, 30, 31))
        d.point((x, y), fill=C("MOSS"))
    d.ellipse([12, 12, 19, 19], outline=C("STONE_CARVED"))     # motif ukiran
    d.point((15, 15), fill=C("STONE_HIGHLIGHT"))
    d.point((16, 15), fill=C("STONE_HIGHLIGHT"))
    return img


def tile_roof():
    img = Image.new("RGBA", (32, 32), C("ROOF"))
    d = ImageDraw.Draw(img)
    for row in range(5):  # baris genteng 32x7 tumpang tindih
        y = row * 7 - 3
        d.rectangle([0, max(0, y), 31, min(31, y + 6)],
                    fill=C("ROOF" if row % 2 == 0 else "BRICK"))
        if 0 <= y + 6 < 32:
            d.line([(0, y + 6), (31, y + 6)], fill=C("BRICK_DARK"))
        if 0 <= y < 32:
            d.line([(0, y), (31, y)], fill=C("BRICK_LIGHT"))
        off = 0 if row % 2 == 0 else 3
        for x in range(off, 32, 6):  # alur vertikal genteng
            d.line([(x, max(0, y + 1)), (x, min(31, y + 5))],
                   fill=C("BRICK_DARK"))
    return img


def tile_path():
    # Token tanah khusus belum ada (ditunda D01-H02) -> ramp batu terang.
    img = Image.new("RGBA", (32, 32), C("STONE_LIGHT"))
    d = ImageDraw.Draw(img)
    rng = random.Random(33)
    for _ in range(20):
        x, y = rng.randrange(32), rng.randrange(32)
        for dx in range(rng.choice((2, 3))):
            d.point(((x + dx) % 32, y), fill=C("STONE"))
    for _ in range(24):  # kerikil terang 2px
        x, y = rng.randrange(31), rng.randrange(32)
        d.point((x, y), fill=C("STONE_HIGHLIGHT"))
        d.point((x + 1, y), fill=C("STONE_HIGHLIGHT"))
    for _ in range(8):   # lumut tipis tepi jalan
        d.point((rng.randrange(32), rng.choice((0, 31))), fill=C("MOSS"))
    return img


# ---------- Blob uji outline & shading 40x40 ----------
def blob(mode):
    img = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([4, 6, 35, 37], fill=C("STONE"))
    if mode == "pillow":  # SALAH: terang di tengah, gelap merata ke tepi
        d.ellipse([8, 10, 31, 33], fill=C("STONE_LIGHT"))
        d.ellipse([14, 15, 25, 28], fill=C("STONE_HIGHLIGHT"))
    else:                 # BENAR: cahaya kiri-atas, bayangan kanan-bawah
        d.ellipse([6, 8, 26, 26], fill=C("STONE_LIGHT"))
        d.ellipse([9, 10, 19, 19], fill=C("STONE_HIGHLIGHT"))
        d.chord([4, 6, 35, 37], 20, 110, fill=C("STONE_SHADOW"))
        d.ellipse([6, 8, 26, 26], fill=C("STONE_LIGHT"))
        d.ellipse([9, 10, 19, 19], fill=C("STONE_HIGHLIGHT"))
    if mode == "black":   # SALAH: outline hitam pekat #000
        w, h = img.size
        px = img.load()
        solid = {(x, y) for y in range(h) for x in range(w) if px[x, y][3]}
        for x, y in list(solid):
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in solid:
                    px[nx, ny] = (0, 0, 0, 255)
        return img
    return add_outline(img, "STONE_CARVED")


char = make_character()
tiles = [("RUMPUT 32x32", tile_grass()), ("BATU CANDI 32x32", tile_stone()),
         ("GENTENG 32x32", tile_roof()), ("JALAN 32x32", tile_path())]
blobs = [("SELEKTIF\nCAHAYA KIRI-ATAS", blob("good"), True),
         ("HITAM\nPEKAT #000", blob("black"), False),
         ("PILLOW\nSHADING", blob("pillow"), False)]
counts = {"karakter 48x64": check_palette(char, "karakter")}
for label, t in tiles:
    counts[label] = check_palette(t, label)
counts["blob selektif"] = check_palette(blobs[0][1], "blob selektif")
counts["blob pillow"] = check_palette(blobs[2][1], "blob pillow")

# ---------- Susun lembar 1536x1024 ----------
W, H = 1536, 1024
img = Image.new("RGBA", (W, H), C("NAVY_ABYSS"))
d = ImageDraw.Draw(img, "RGBA")
f_title = ImageFont.truetype(FONT_B, 34)
f_head = ImageFont.truetype(FONT_B, 21)
f_body = ImageFont.truetype(FONT, 18)
f_small = ImageFont.truetype(FONT, 16)


def panel(x, y, w, h, title):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=C("NAVY_PANEL"),
                outline=C("GOLD"), width=2)
    d.text((x + 18, y + 12), title, font=f_head, fill=C("GOLD_BRIGHT"))


def paste(src, x, y, scale):
    img.alpha_composite(src.resize((src.width * scale, src.height * scale),
                                   Image.NEAREST), (x, y))


d.text((36, 24), "STYLE GUIDE PIXEL 16-BIT — SPESIMEN D01-H03",
       font=f_title, fill=C("GOLD_BRIGHT"))
d.text((36, 70), "Sprite karakter 48x64 · tile 32x32 · outline selektif · "
       "shading ramp palet · cahaya kiri-atas", font=f_body,
       fill=C("TEXT_MUTED"))

# Panel A: anatomi karakter
panel(36, 112, 470, 560, "A. ANATOMI KARAKTER 48x64 (x4)")
ax, ay = 70, 170
for gy in range(0, 65, 8):  # grid tiap 8px art
    d.line([(ax, ay + gy * 4), (ax + 192, ay + gy * 4)],
           fill=C("NAVY_PANEL_3"), width=1)
paste(char, ax, ay, 4)
d.rectangle([ax, ay, ax + 191, ay + 255], outline=C("GOLD_BRONZE"))
# Pivot kaki (24,60) + footprint collision 24x12
px_, py_ = ax + 24 * 4, ay + 60 * 4
d.ellipse([px_ - 48, py_ - 24, px_ + 48, py_ + 24], outline=C("DANGER"),
          width=2)
d.line([(px_ - 10, py_), (px_ + 10, py_)], fill=C("DANGER"), width=2)
d.line([(px_, py_ - 10), (px_, py_ + 10)], fill=C("DANGER"), width=2)
zones = [("0-11 ikat kepala", 6), ("12-23 wajah (mata 2x3)", 18),
         ("24-43 torso + lengan", 34), ("44-55 kain", 50),
         ("56-63 kaki, pivot y=60", 60)]
for label, zy in zones:
    ly = ay + zy * 4
    d.line([(ax + 196, ly), (ax + 216, ly)], fill=C("GOLD_BRONZE"))
    d.text((ax + 222, ly - 10), label, font=f_small, fill=C("TEXT_PARCHMENT"))
d.text((54, 462), "Canvas 48x64 = 1,5 x 2 tile. Margin aman 4px;\n"
       "senjata boleh masuk zona tepi, badan tidak.\n"
       "Lingkaran merah = footprint collision 24x12\n"
       "di pivot kaki (24,60); Y-sort dari pivot.\n"
       "Bayangan elips 36x10 alpha 0,30 (layer terpisah).\n"
       "Nameplate/HP bar di y=-14 dari tepi atas canvas.",
       font=f_body, fill=C("TEXT_MUTED"))

# Panel B: tile
panel(530, 112, 470, 560, "B. TILE 32x32 (x3) + UJI SEAM 3x3")
for i, (label, t) in enumerate(tiles):
    tx = 562 + (i % 2) * 226
    ty = 162 + (i // 2) * 150
    paste(t, tx, ty, 3)
    d.rectangle([tx, ty, tx + 95, ty + 95], outline=C("GOLD_BRONZE"))
    d.text((tx, ty + 102), label, font=f_small, fill=C("TEXT_PARCHMENT"))
sx, sy = 562, 456
for ry in range(3):
    for rx in range(3):
        paste(tiles[0][1], sx + rx * 64, sy + ry * 64, 2)
d.rectangle([sx, sy, sx + 191, sy + 191], outline=C("GOLD_BRONZE"))
d.text((sx + 212, sy + 8), "Rumput diulang 3x3:\ntepi wajib seamless,\ntanpa garis sambungan\n"
       "atau pola berulang\nyang kentara.\n\nVarian: 3 per tile\ndasar + transisi\n(autotile Hari 3).",
       font=f_body, fill=C("TEXT_MUTED"))

# Panel C: outline & shading
panel(1024, 112, 476, 560, "C. OUTLINE & SHADING")
for i, (label, b, ok) in enumerate(blobs):
    bx = 1056 + i * 152
    paste(b, bx, 168, 3)
    mark = "BENAR" if ok else "SALAH"
    d.text((bx, 296), mark, font=f_head,
           fill=C("HEAL" if ok else "DANGER"))
    d.text((bx, 324), label, font=f_small,
           fill=C("TEXT_PARCHMENT"))
d.text((1056, 386), "Outline 1px = warna tergelap ramp material\n"
       "(STONE_CARVED), bukan #000 / NAVY_LINE UI.\n"
       "Garis interior lebih terang dari outline;\n"
       "tepi kena cahaya boleh putus + rim light 1px.\n"
       "Shading 3-4 langkah ramp, cluster min 2px,\n"
       "tanpa gradasi/blur.",
       font=f_body, fill=C("TEXT_MUTED"))
ramps = [("BATU", ["STONE_CARVED", "STONE_SHADOW", "STONE",
                   "STONE_LIGHT", "STONE_HIGHLIGHT"]),
         ("LUMUT", ["FOREST_DEEP", "MOSS", "GRASS", "MOSS_LIGHT",
                    "LEAF_HIGHLIGHT"]),
         ("BATA", ["BRICK_DARK", "BRICK", "ROOF", "BRICK_LIGHT"]),
         ("EMAS", ["GOLD_DEEP", "GOLD_BRONZE", "GOLD", "GOLD_BRIGHT",
                   "GOLD_PALE"])]
for i, (label, names) in enumerate(ramps):
    ry = 540 + i * 32
    d.text((1056, ry), label, font=f_small, fill=C("TEXT_PARCHMENT"))
    for j, name in enumerate(names):
        d.rectangle([1136 + j * 56, ry, 1188 + j * 56, ry + 22],
                    fill=C(name), outline=C("NAVY_LINE"))

# Panel D: tangga skala
panel(36, 696, 1464, 292, "D. TANGGA SKALA (x2, baseline = pivot kaki, "
      "garis vertikal = batas tile 32px)")
base = 940
for gx in range(70, 1470, 64):
    d.line([(gx, 760), (gx, base)], fill=C("NAVY_PANEL_3"))
d.line([(60, base), (1480, base)], fill=C("GOLD_BRONZE"), width=2)
# Ikon 32x32: keris dalam kotak aman 28
icon = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
id_ = ImageDraw.Draw(icon)
id_.rectangle([14, 3, 17, 20], fill=C("MOON"))
id_.rectangle([15, 21, 16, 24], fill=C("MOON"))
id_.rectangle([9, 24, 22, 26], fill=C("GOLD"))
id_.rectangle([14, 27, 17, 30], fill=C("STONE_SHADOW"))
icon = add_outline(icon, "STONE_CARVED")
counts["ikon 32x32"] = check_palette(icon, "ikon")
paste(icon, 110, base - 64, 2)
d.rectangle([110, base - 64, 173, base - 1], outline=C("GOLD_BRONZE"))
d.text((96, base + 10), "IKON 32x32", font=f_small, fill=C("TEXT_PARCHMENT"))
# Karakter 48x64
paste(char, 300, base - 128, 2)
d.text((286, base + 10), "KARAKTER/NPC 48x64", font=f_small,
       fill=C("TEXT_PARCHMENT"))
# Musuh sedang 64x64: siluet macan berkaki empat
macan = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
md = ImageDraw.Draw(macan)
md.ellipse([10, 26, 48, 44], fill=C("NAVY_PANEL_3"))       # badan hitam-biru
md.ellipse([42, 18, 58, 36], fill=C("NAVY_PANEL_3"))       # kepala
md.polygon([(44, 20), (47, 12), (50, 20)], fill=C("NAVY_PANEL_3"))
md.polygon([(52, 20), (55, 12), (58, 20)], fill=C("NAVY_PANEL_3"))
for lx in (14, 22, 38, 46):
    md.rectangle([lx, 42, lx + 4, 58], fill=C("NAVY_PANEL_3"))
md.line([(11, 30), (3, 16)], fill=C("NAVY_PANEL_3"), width=4)  # ekor
md.point((52, 27), fill=C("LANTERN_FLAME"))                # mata menyala
md.point((53, 27), fill=C("LANTERN_FLAME"))
macan = add_outline(macan, "STONE_CARVED")
counts["musuh 64x64"] = check_palette(macan, "musuh")
paste(macan, 540, base - 128, 2)
d.text((540, base + 10), "MUSUH SEDANG 64x64", font=f_small,
       fill=C("TEXT_PARCHMENT"))
# Boss 96x96: siluet raksasa (char diskala 1,5 nearest = bukti grid kasar,
# aset final digambar ulang di resolusi native, bukan upscale)
boss = char.resize((72, 96), Image.NEAREST)
boss_canvas = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
boss_canvas.alpha_composite(boss, (12, 0))
paste(boss_canvas, 820, base - 192, 2)
d.text((820, base + 10), "BOSS/RAKSASA 96x96", font=f_small,
       fill=C("TEXT_PARCHMENT"))
d.text((1064, 748), "Musuh kecil (Tuyul) 48x48 · portrait 64x64\n"
       "(tampil 56) · pohon 64x96 · lentera 32x64 ·\n"
       "bangunan multi-tile (joglo 5x4 tile).\n\n"
       "Tampil 1:1 di viewport 1152x648 (zoom 1);\n"
       "skala hanya bilangan bulat, filter nearest.\n"
       "Alpha badan sprite hanya 0/255; glow &\n"
       "bayangan layer terpisah.\n"
       "Detail: docs/STYLE-GUIDE-PIXEL.md",
       font=f_body, fill=C("TEXT_MUTED"))

img.convert("RGB").save(OUT_PNG, optimize=True)
b64 = base64.b64encode(OUT_PNG.read_bytes()).decode()
OUT_SVG.write_text(
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
    f'viewBox="0 0 {W} {H}"><image width="{W}" height="{H}" '
    f'href="data:image/png;base64,{b64}"/></svg>\n')
print(f"OK {OUT_PNG} {OUT_PNG.stat().st_size} bytes")
for label, n in counts.items():
    print(f"  {label}: {n} warna, semua subset palet, alpha badan 0/255")
