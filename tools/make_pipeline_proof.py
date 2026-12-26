#!/usr/bin/env python3
"""Pipeline proof D01-H04: pola uji pixel 32x32 + lembar perbandingan
sebelum (filter Linear, default Godot) vs sesudah (Nearest, setting
project.godot sekarang) pada perbesaran x8.

Output:
- client/assets/debug/pixel_test_pattern_32.png  (aset uji permanen:
  verifikasi filter/snap di device & export; jangan dihapus)
- docs/screenshots/pipeline-pixel-crisp.png/.svg (bukti visual)

Warna dibaca dari client/scripts/palette.gd agar tidak drift.
Jalankan: python3 tools/make_pipeline_proof.py
"""
import base64
import io
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
PALETTE = ROOT / "client/scripts/palette.gd"
PATTERN_OUT = ROOT / "client/assets/debug/pixel_test_pattern_32.png"
SHEET_OUT = ROOT / "docs/screenshots/pipeline-pixel-crisp.png"


def load_palette():
    text = PALETTE.read_text()
    colors = {}
    for name, hexv in re.findall(r'const (\w+) := Color\("([0-9a-fA-F]{6})"\)', text):
        colors[name] = tuple(int(hexv[i:i + 2], 16) for i in (0, 2, 4))
    return colors


def make_pattern(c):
    """32x32: checker 1px, garis 1px, diagonal, blok warna palet,
    tepi transparan (uji alpha border)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    navy = c.get("NAVY_PANEL", (27, 39, 72))
    gold = c["GOLD_BRIGHT"]
    parch = c["TEXT_PARCHMENT"]
    moss = c["MOSS"]
    brick = c["BRICK"]
    # latar navy penuh kecuali margin transparan 2px
    for y in range(2, 30):
        for x in range(2, 30):
            px[x, y] = navy + (255,)
    # checker 1px kiri-atas (8x8) parchment/navy
    for y in range(2, 10):
        for x in range(2, 10):
            if (x + y) % 2 == 0:
                px[x, y] = parch + (255,)
    # blok warna kanan-atas: emas, lumut, bata (masing-masing 5x8)
    for i, col in enumerate((gold, moss, brick)):
        for y in range(2, 10):
            for x in range(12 + i * 6, 17 + i * 6):
                px[x, y] = col + (255,)
    # garis horizontal 1px emas + vertikal 1px parchment
    for x in range(2, 30):
        px[x, 14] = gold + (255,)
    for y in range(12, 30):
        px[14, y] = parch + (255,)
    # diagonal 1px bata kiri-bawah -> kanan-bawah
    for i in range(16):
        px[2 + i, 29 - i] = brick + (255,)
        if 3 + i < 30:
            px[3 + i, 29 - i] = c["BRICK_LIGHT"] + (255,)
    # titik sudut 1px emas di empat sudut area opak
    for x, y in ((2, 2), (29, 2), (2, 29), (29, 29)):
        px[x, y] = gold + (255,)
    return img


def font(size):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def make_sheet(c, pattern):
    scale = 8
    big_nearest = pattern.resize((32 * scale, 32 * scale), Image.NEAREST)
    big_linear = pattern.resize((32 * scale, 32 * scale), Image.BILINEAR)
    bg = c.get("NAVY_BG", (16, 24, 46))
    parch = c["TEXT_PARCHMENT"]
    gold = c["GOLD_BRIGHT"]
    muted = c.get("TEXT_MUTED", (168, 178, 200))
    W, H = 640, 420
    sheet = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(sheet)
    d.text((24, 18), "Pipeline pixel-crisp D01-H04 — pola uji 32x32 diperbesar x8",
           fill=gold, font=font(17))
    d.text((24, 46), "Kiri: SEBELUM (Linear, default Godot) · "
                     "Kanan: SESUDAH (Nearest + snap)",
           fill=muted, font=font(13))
    for i, (img, label, sub) in enumerate((
            (big_linear, "SEBELUM — Linear", "checker & garis 1px meleleh, tepi blur"),
            (big_nearest, "SESUDAH — Nearest", "tiap pixel kotak tegas, warna palet persis"))):
        x = 24 + i * 312
        # papan checker abu di belakang agar area transparan terlihat
        for cy in range(16):
            for cx in range(16):
                shade = (70, 76, 92) if (cx + cy) % 2 == 0 else (52, 58, 74)
                d.rectangle([x + cx * 16, 84 + cy * 16,
                             x + cx * 16 + 15, 84 + cy * 16 + 15], fill=shade)
        sheet.paste(img, (x, 84), img)
        d.rectangle([x - 1, 83, x + 256, 84 + 256], outline=gold, width=2)
        d.text((x, 350), label, fill=parch, font=font(16))
        d.text((x, 374), sub, fill=muted, font=font(12))
    d.text((24, 398), "Aset: client/assets/debug/pixel_test_pattern_32.png · "
                      "setting: docs/PIPELINE-ASSET.md",
           fill=muted, font=font(11))
    return sheet


def main():
    c = load_palette()
    pattern = make_pattern(c)
    PATTERN_OUT.parent.mkdir(parents=True, exist_ok=True)
    pattern.save(PATTERN_OUT)
    sheet = make_sheet(c, pattern)
    sheet.save(SHEET_OUT)
    buf = io.BytesIO()
    sheet.save(buf, "PNG")
    b64 = base64.b64encode(buf.getvalue()).decode()
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{sheet.width}" '
           f'height="{sheet.height}" viewBox="0 0 {sheet.width} {sheet.height}">'
           f'<image width="{sheet.width}" height="{sheet.height}" '
           f'href="data:image/png;base64,{b64}"/></svg>')
    SHEET_OUT.with_suffix(".svg").write_text(svg)
    print(f"pattern {PATTERN_OUT} {pattern.size}")
    print(f"sheet   {SHEET_OUT} {sheet.size} + .svg")


if __name__ == "__main__":
    main()
