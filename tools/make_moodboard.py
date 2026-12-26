#!/usr/bin/env python3
"""Moodboard & palet final Nusantara MMORPG (D01-H01).

Menghasilkan docs/screenshots/moodboard-palet.png (+ .svg pembungkus untuk
GitHub, pola yang sama dengan screenshot lain). Warna HARUS sama dengan
client/scripts/palette.gd — script ini membaca hex dari file itu agar tidak
drift. Scene digambar prosedural gaya pixel (blok 4px, seed tetap) hanya
untuk membuktikan palet bekerja bersama; bukan aset game final.
Jalankan: python3 tools/make_moodboard.py
"""
import base64
import random
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
PALETTE_GD = ROOT / "client/scripts/palette.gd"
OUT_PNG = ROOT / "docs/screenshots/moodboard-palet.png"
OUT_SVG = ROOT / "docs/screenshots/moodboard-palet.svg"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_M = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"

# Baca konstanta warna dari palette.gd (sumber kebenaran tunggal).
PAL = {}
for name, hexv in re.findall(r'const (\w+) := Color\("([0-9a-f]{6})"\)',
                             PALETTE_GD.read_text()):
    PAL[name] = tuple(int(hexv[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def C(name, a=255):
    r, g, b, _ = PAL[name]
    return (r, g, b, a)


def hx(name):
    return "#%02X%02X%02X" % PAL[name][:3]


W, H = 1536, 1024
SCENE_H = 576
img = Image.new("RGBA", (W, H), C("NAVY_ABYSS"))
d = ImageDraw.Draw(img, "RGBA")
rng = random.Random(20261226)
PX = 4  # ukuran blok pixel scene


def rect(x, y, w, h, color):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=color)


def blocks(x, y, w, h, color):
    """Persegi tersnap ke grid pixel scene."""
    rect(x // PX * PX, y // PX * PX, max(PX, w // PX * PX),
         max(PX, h // PX * PX), color)


# ---------- Scene: langit malam berlapis ----------
def lerp(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))

for i in range(16):  # gradasi banded pixel: abyss -> panel_2 di horizon
    t = i / 15
    col = lerp(C("NAVY_ABYSS")[:3], C("NAVY_PANEL_2")[:3], t * t) + (255,)
    rect(0, i * 32, W, 34, col)
for _ in range(140):  # bintang
    x, y = rng.randrange(0, W // PX) * PX, rng.randrange(0, 300 // PX) * PX
    blocks(x, y, PX, PX, C("MOON", rng.choice([90, 140, 200, 255])))
# Bulan sabit
for dy in range(-44, 48, PX):
    for dx in range(-44, 48, PX):
        if dx * dx + dy * dy < 44 * 44 and (dx - 20) ** 2 + dy * dy > 38 * 38:
            blocks(1160 + dx, 104 + dy, PX, PX, C("MOON"))


def candi(cx, base_y, w, tiers, body, shadow, light, moss=True):
    """Candi bertingkat (siluet berundak) dari blok pixel."""
    tier_h = 34
    for t in range(tiers):
        tw = w - t * (w // (tiers + 1))
        y = base_y - (t + 1) * tier_h
        blocks(cx - tw // 2, y, tw, tier_h, C(body))
        blocks(cx - tw // 2, y, tw, 8, C(light))          # bibir atas terang
        blocks(cx + tw // 2 - 16, y, 16, tier_h, C(shadow))  # sisi bayangan
        for x in range(cx - tw // 2 + 12, cx + tw // 2 - 20, 28):  # ukiran
            blocks(x, y + 16, 8, 8, C("STONE_CARVED", 160))
        if moss:
            for _ in range(tw // 46):
                mx = cx - tw // 2 + rng.randrange(0, max(8, tw - 24))
                blocks(mx, y + rng.choice([8, 24]), rng.choice([12, 20, 28]),
                       8, C(rng.choice(["MOSS", "MOSS_LIGHT"]), 220))
    top_y = base_y - tiers * tier_h
    blocks(cx - 14, top_y - 36, 28, 36, C(body))          # puncak / stupa
    blocks(cx - 6, top_y - 52, 12, 16, C(light))


# Candi jauh berkabut (biru-abu) + candi utama batu
candi(300, 470, 320, 5, "NAVY_PANEL_3", "NAVY_PANEL_2", "FOG", moss=False)
candi(1080, 500, 430, 6, "STONE", "STONE_SHADOW", "STONE_LIGHT")
# Pintu candi utama + cahaya lentera dari dalam
blocks(1044, 404, 72, 96, C("STONE_CARVED"))
blocks(1060, 420, 40, 80, C("LANTERN_EMBER"))
blocks(1072, 436, 16, 64, C("LANTERN_FLAME"))
blocks(1076, 452, 8, 48, C("LANTERN_CORE"))


def joglo(x, base_y, w):
    """Atap joglo merah bata bertingkat + dinding kayu gelap."""
    blocks(x + 24, base_y - 84, w - 48, 84, C("BRICK_DARK"))
    for tx in range(x + 36, x + w - 36, 44):
        blocks(tx, base_y - 84, 8, 84, C("STONE_CARVED"))
    blocks(x + w // 2 - 18, base_y - 64, 36, 64, C("LANTERN_EMBER"))
    blocks(x + w // 2 - 8, base_y - 52, 16, 52, C("LANTERN_FLAME"))
    for i, (rw, ry) in enumerate([(w, base_y - 108), (w - 84, base_y - 148),
                                  (w - 168, base_y - 184)]):
        rx = x + (w - rw) // 2
        blocks(rx, ry, rw, 26, C("ROOF" if i < 2 else "BRICK"))
        blocks(rx, ry + 18, rw, 8, C("BRICK_DARK"))
        for tx in range(rx + 8, rx + rw - 8, 24):  # garis genteng
            blocks(tx, ry + 4, 4, 14, C("BRICK_DARK", 170))
        blocks(rx, ry, rw, 4, C("BRICK_LIGHT"))


joglo(500, 528, 360)


def dead_tree(x, base_y, h):
    blocks(x, base_y - h, 12, h, C("STONE_CARVED"))
    branches = [(-70, -h + 30, 70, 8), (8, -h + 60, 84, 8),
                (-52, -h + 96, 52, 8), (8, -h + 130, 60, 8),
                (-70, -h + 2, 8, 32), (84, -h + 34, 8, 30)]
    for dx, dy, bw, bh in branches:
        blocks(x + dx, base_y + dy, bw, bh, C("STONE_CARVED"))


dead_tree(930, 520, 240)
dead_tree(1420, 530, 200)

# ---------- Tanah: rumput lumut + jalan batu ----------
rect(0, 500, W, SCENE_H - 500, C("FOREST_DEEP"))
for _ in range(260):
    x, y = rng.randrange(0, W), rng.randrange(500, SCENE_H)
    blocks(x, y, rng.choice([12, 20, 32]), 8,
           C(rng.choice(["MOSS", "GRASS", "MOSS_LIGHT"]), 200))
for i in range(9):  # jalan batu menuju pintu candi, makin lebar ke depan
    y = 500 + i * 9
    w = 90 + i * 26
    blocks(1080 - w // 2, y, w, 8, C("STONE" if i % 2 else "STONE_LIGHT"))
    blocks(1080 - w // 2, y, 8, 8, C("STONE_SHADOW"))
    blocks(1080 + w // 2 - 8, y, 8, 8, C("STONE_SHADOW"))


glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)


def lantern(x, y, scale=1):
    """Lentera tiang: glow berlapis pixel (overlay) + inti api."""
    for r, a in [(72, 18), (52, 26), (34, 38), (20, 54)]:
        r = int(r * scale)
        gd.ellipse([x - r, y - r, x + r, y + r], fill=C("LANTERN_EMBER", a))
def lantern_body(x, y, scale=1):
    blocks(x - 4, y + 8, 8, int(64 * scale), C("STONE_CARVED"))  # tiang
    blocks(x - 12, y - 16, 24, 28, C("STONE_SHADOW"))            # rumah lentera
    blocks(x - 8, y - 12, 16, 20, C("LANTERN_FLAME"))
    blocks(x - 4, y - 8, 8, 12, C("LANTERN_CORE"))
    blocks(x - 16, y - 22, 32, 6, C("BRICK_DARK"))               # atap kecil


lantern(880, 452, 0.8)
lantern(1280, 452, 0.8)
lantern(760, 512, 1.1)
lantern(1400, 512, 1.1)
img.alpha_composite(glow)
d = ImageDraw.Draw(img, "RGBA")
for x, y, sc in [(880, 452, 0.8), (1280, 452, 0.8), (760, 512, 1.1),
                 (1400, 512, 1.1)]:  # badan lentera di atas glow-nya
    lantern_body(x, y, sc)

# Kabut berlapis: pita putus-putus tipis di overlay, composite sekali
fog = Image.new("RGBA", (W, H), (0, 0, 0, 0))
fd = ImageDraw.Draw(fog)
for y, a, h in [(404, 30, 16), (462, 40, 20), (522, 52, 22), (552, 64, 18)]:
    x = -rng.randrange(0, 120)
    while x < W:
        seg = rng.choice([180, 260, 380])
        fd.rectangle([x, y + rng.choice([-6, 0, 6]), x + seg, y + h],
                     fill=C("FOG", a))
        x += seg + rng.choice([70, 130, 200])
img.alpha_composite(fog)
d = ImageDraw.Draw(img, "RGBA")
for _ in range(46):
    x, y = rng.randrange(0, W), rng.randrange(330, SCENE_H)
    blocks(x, y, PX, PX, C("GOLD_BRIGHT", rng.choice([140, 200, 255])))

# ---------- Contoh UI: panel navy border emas + bar HP/MP/XP ----------
f_title = ImageFont.truetype(FONT_B, 30)
f_head = ImageFont.truetype(FONT_B, 19)
f_body = ImageFont.truetype(FONT, 17)
f_small = ImageFont.truetype(FONT, 14)
f_mono = ImageFont.truetype(FONT_M, 14)

px_, py_, pw, ph = 36, 372, 400, 168
rect(px_, py_, pw, ph, C("NAVY_PANEL", 242))
d.rectangle([px_, py_, px_ + pw - 1, py_ + ph - 1], outline=C("GOLD"), width=3)
d.rectangle([px_ + 7, py_ + 7, px_ + pw - 8, py_ + ph - 8],
            outline=C("GOLD_BRONZE"), width=1)
for cx_, cy_ in [(px_, py_), (px_ + pw, py_), (px_, py_ + ph),
                 (px_ + pw, py_ + ph)]:  # ornamen sudut
    d.rectangle([cx_ - 6, cy_ - 6, cx_ + 5, cy_ + 5], fill=C("GOLD_BRIGHT"))
rect(px_ + 20, py_ + 20, 76, 76, C("NAVY_PANEL_2"))  # portrait
d.rectangle([px_ + 20, py_ + 20, px_ + 95, py_ + 95], outline=C("GOLD"),
            width=2)
d.ellipse([px_ + 44, py_ + 34, px_ + 72, py_ + 62], fill=C("SKIN"))
rect(px_ + 40, py_ + 30, 36, 10, C("CLASS_PENDEKAR"))  # ikat kepala
d.polygon([(px_ + 32, py_ + 95), (px_ + 84, py_ + 95), (px_ + 70, py_ + 66),
           (px_ + 46, py_ + 66)], fill=C("CLOTH_MAROON"))
d.text((px_ + 112, py_ + 18), "Arka — Pendekar Lv.12", font=f_head,
       fill=C("TEXT_PARCHMENT"))
bars = [("HP", "HP", "HP_DARK", 0.78, "128/164"),
        ("MP", "MP", "MP_DARK", 0.55, "44/80"),
        ("XP", "XP", "XP_DARK", 0.34, "340/1000")]
for i, (label, fg, bg, ratio, val) in enumerate(bars):
    by = py_ + 52 + i * 28
    d.text((px_ + 112, by), label, font=f_small, fill=C("GOLD_BRIGHT"))
    bx, bw = px_ + 148, 196
    rect(bx, by + 1, bw, 15, C(bg))
    rect(bx, by + 1, int(bw * ratio), 15, C(fg))
    rect(bx, by + 1, int(bw * ratio), 5, (255, 255, 255, 70))
    d.rectangle([bx, by + 1, bx + bw - 1, by + 15], outline=C("NAVY_LINE"))
    d.text((bx + 6, by + 1), val, font=f_small, fill=C("TEXT_PARCHMENT"))
d.text((px_ + 20, py_ + 124), "◆ 1.240 gold", font=f_body, fill=C("GOLD_BRIGHT"))
d.text((px_ + 20, py_ + 144), "Quest: Bara di Gerbang Candi",
       font=f_small, fill=C("TEXT_MUTED"))

# Judul moodboard di kanan atas scene
d.text((W - 36, 28), "NUSANTARA MMORPG", font=f_title, fill=C("GOLD_BRIGHT"),
       anchor="ra")
d.text((W - 36, 66), "Moodboard & Palet Final — D01-H01", font=f_body,
       fill=C("TEXT_PARCHMENT"), anchor="ra")

# ---------- Swatch palet ----------
GROUPS = [
    ("UI NAVY + EMAS", ["NAVY_ABYSS", "NAVY_PANEL", "NAVY_PANEL_2",
                        "NAVY_PANEL_3", "GOLD_BRONZE", "GOLD", "GOLD_BRIGHT",
                        "GOLD_PALE"]),
    ("BATU CANDI", ["STONE_CARVED", "STONE_SHADOW", "STONE", "STONE_LIGHT",
                    "STONE_HIGHLIGHT", "CLOTH_INDIGO", "CLOTH_MAROON",
                    "CLOTH_CREAM"]),
    ("LUMUT & HUTAN", ["FOREST_DEEP", "MOSS", "GRASS", "MOSS_LIGHT",
                       "LEAF_HIGHLIGHT", "FOG", "MIST", "MOON"]),
    ("BATA + LENTERA", ["BRICK_DARK", "BRICK", "ROOF", "BRICK_LIGHT",
                        "LANTERN_EMBER", "LANTERN_FLAME", "LANTERN_CORE",
                        "NIGHT_SKY"]),
    ("BAR · KELAS · RARITY", ["HP", "MP", "XP", "CLASS_PENDEKAR",
                              "CLASS_DUKUN", "CLASS_PEMBURU",
                              "RARITY_RARE", "RARITY_LEGENDARY"]),
]
rect(0, SCENE_H, W, H - SCENE_H, C("NAVY_ABYSS"))
d.line([0, SCENE_H, W, SCENE_H], fill=C("GOLD"), width=3)
col_w = W // len(GROUPS)
for gi, (title, names) in enumerate(GROUPS):
    x = gi * col_w + 24
    d.text((x, SCENE_H + 22), title, font=f_head, fill=C("GOLD_BRIGHT"))
    for i, name in enumerate(names):
        y = SCENE_H + 58 + i * 46
        rect(x, y, 52, 34, C(name))
        d.rectangle([x, y, x + 51, y + 33], outline=C("GOLD_BRONZE"))
        d.text((x + 64, y - 2), name, font=f_small, fill=C("TEXT_PARCHMENT"))
        d.text((x + 64, y + 16), hx(name), font=f_mono, fill=C("TEXT_MUTED"))

img.convert("RGB").save(OUT_PNG, optimize=True)
b64 = base64.b64encode(OUT_PNG.read_bytes()).decode()
OUT_SVG.write_text(
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
    f'viewBox="0 0 {W} {H}"><image width="{W}" height="{H}" '
    f'href="data:image/png;base64,{b64}"/></svg>\n')
print(f"OK {OUT_PNG} {OUT_PNG.stat().st_size} bytes, "
      f"{len(PAL)} warna dari palette.gd")
