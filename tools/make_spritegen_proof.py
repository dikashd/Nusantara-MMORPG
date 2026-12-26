#!/usr/bin/env python3
"""Lembar bukti generator sprite tingkat lanjut (D01-H05).

Empat panel dari tools/spritegen.py: (A) shading berlapis tiang candi
flat -> silinder 5 langkah -> +bevel/rim/lumut/ukiran sulur, (B) ukiran
carve-emboss kawung/tumpal/sulur/bingkai + tatahan emas di panel navy,
(C) glow layer terpisah keris (tanpa / layer saja / composite, alpha
bertingkat maks 46), (D) kombinasi prop lentera batu 64x96 + tampil 1:1.
Semua warna dari palette.gd; badan sprite divalidasi subset palet +
alpha 0/255, glow alpha <=46 (spritegen.validate).
Jalankan: python3 tools/make_spritegen_proof.py
"""
import base64
import io
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from spritegen import (C, RAMPS, Sprite, carve_motif, glow_from_mask,
                       inlay_motif, make_glow, motif_frame, motif_kawung,
                       motif_sulur, motif_tumpal, validate)

ROOT = Path(__file__).resolve().parent.parent
OUT_PNG = ROOT / "docs/screenshots/spritegen-advanced.png"
OUT_SVG = ROOT / "docs/screenshots/spritegen-advanced.svg"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def font(size, bold=False):
    return ImageFont.truetype(FONT_B if bold else FONT, size)


def scaled(sprite, k):
    img = sprite.img if isinstance(sprite, Sprite) else sprite
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


# ---------- A: tiang candi, tiga tahap shading ----------
def make_pillar(stage):
    s = Sprite(44, 92)
    s.rect(6, 4, 32, 8, "STONE")        # kapital
    s.rect(10, 12, 24, 6, "STONE")
    s.rect(13, 18, 18, 52, "STONE")     # batang
    s.rect(9, 70, 26, 7, "STONE")       # alas
    s.rect(5, 77, 34, 9, "STONE")
    if stage >= 2:
        s.shade_cylinder(RAMPS["stone"])
    if stage >= 3:
        s.shade_bevel(RAMPS["stone"], hi=1, sh=1)
        carve_motif(s, motif_sulur(22, 24, 40, amp=2))
        s.scatter("MOSS", 14, seed=31, region=(8, 62, 38, 86),
                  mask=s.mask())
        s.scatter("MOSS_LIGHT", 6, seed=32, region=(8, 70, 38, 86),
                  mask=s.mask())
        s.rim_light("STONE_HIGHLIGHT", sides=("left",))
    s.add_outline("STONE_CARVED", break_light=(stage >= 3))
    return s


# ---------- B: panel ukiran batu + tatahan emas ----------
def make_carved_panel():
    s = Sprite(116, 76)
    s.rect(2, 2, 112, 72, "STONE")
    s.shade_cylinder(RAMPS["stone"], bands=(0.04, 0.12, 0.88, 0.96))
    s.shade_bevel(RAMPS["stone"], hi=1, sh=2)
    carve_motif(s, motif_frame(6, 6, 104, 64))
    carve_motif(s, motif_tumpal(16, 11, 84, 7, 10, point_up=True))
    carve_motif(s, motif_tumpal(16, 58, 84, 7, 10, point_up=False))
    carve_motif(s, motif_kawung(58, 38, 15))
    carve_motif(s, motif_sulur(20, 20, 36, amp=2))
    carve_motif(s, motif_sulur(96, 20, 36, amp=2, phase=math.pi))
    s.scatter("MOSS", 10, seed=41, region=(4, 58, 112, 74), mask=s.mask())
    s.add_outline("STONE_CARVED")
    return s


def make_gold_inlay():
    s = Sprite(116, 40)
    s.rect(2, 2, 112, 36, "NAVY_PANEL")
    s.rect(2, 2, 112, 3, "NAVY_PANEL_2")
    inlay_motif(s, motif_frame(5, 5, 106, 30, corner=3))
    inlay_motif(s, motif_kawung(24, 20, 9))
    inlay_motif(s, motif_kawung(92, 20, 9))
    inlay_motif(s, motif_tumpal(40, 12, 36, 7, 5, point_up=True))
    inlay_motif(s, motif_tumpal(40, 22, 36, 7, 5, point_up=False))
    return s


# ---------- C: keris + glow bentuk ----------
def make_keris():
    s = Sprite(28, 80)
    for i in range(46):                              # bilah luk bergelombang
        x = 12 + round(2.4 * math.sin(i / 4.6))
        s.rect(x, 4 + i, 3, 1, "MOON")
        s.px(x, 4 + i, "FOG")                        # sisi bayangan bilah
        if i % 6 == 0:
            s.px(x + 1, 4 + i, "LANTERN_CORE")       # kilau pamor
    s.rect(13, 2, 2, 3, "MOON")                      # ujung bilah
    s.ellipse(7, 50, 15, 5, "GOLD")                  # mendak/guard
    s.rect(7, 52, 15, 1, "GOLD_DEEP")
    s.rect(12, 55, 5, 16, "STONE_SHADOW")            # gagang kayu
    for i in range(5):                               # lilitan emas
        s.hline(12, 57 + i * 3, 5, "GOLD_BRONZE")
    s.ellipse(11, 71, 7, 6, "GOLD")                  # pommel
    s.px(14, 73, "GOLD_PALE")
    s.add_outline("STONE_CARVED")
    return s


# ---------- D: lentera batu (kombinasi semua teknik) ----------
def make_lantern():
    s = Sprite(64, 96)
    # atap genteng bertingkat
    s.polygon([(8, 26), (56, 26), (46, 12), (18, 12)], "ROOF")
    for y in range(12, 27, 4):                       # baris genteng
        s.hline(10 + (26 - y) // 2, y + 3, 44 - (26 - y), "BRICK_DARK")
    s.hline(18, 12, 28, "BRICK_LIGHT")               # bibir terang atas
    s.polygon([(29, 12), (35, 12), (32, 4)], "GOLD")  # mustaka emas
    s.px(32, 3, "GOLD_PALE")
    s.rect(10, 26, 44, 4, "STONE")                   # lis batu
    # kotak api: rangka batu + jendela + api
    s.rect(16, 30, 32, 24, "STONE")
    s.rect(22, 34, 20, 16, "NAVY_ABYSS")
    s.ellipse(27, 37, 10, 12, "LANTERN_EMBER")
    s.ellipse(29, 39, 6, 9, "LANTERN_FLAME")
    s.ellipse(30, 42, 3, 5, "LANTERN_CORE")
    # batang + alas berukir
    s.rect(26, 54, 12, 22, "STONE")
    s.rect(18, 76, 28, 6, "STONE")
    s.rect(12, 82, 40, 9, "STONE")
    stone_mask = {(x, y) for x, y in s.mask()
                  if s.img.getpixel((x, y)) == C("STONE")}
    box_mask = {(x, y) for x, y in stone_mask if 30 <= y < 54}
    s.shade_cylinder(RAMPS["stone"], mask=stone_mask - box_mask,
                     bands=(0.08, 0.30, 0.78, 0.94))
    s.shade_bevel(RAMPS["stone"], mask=box_mask, hi=1, sh=1)
    carve_motif(s, motif_sulur(32, 57, 17, amp=1), mask=stone_mask)
    carve_motif(s, motif_kawung(32, 86, 4), mask=stone_mask)
    s.scatter("MOSS", 12, seed=51, region=(12, 74, 52, 91), mask=stone_mask)
    s.rim_light("STONE_HIGHLIGHT", mask=stone_mask, sides=("left",))
    s.add_outline("STONE_CARVED", break_light=True)
    return s


def panel(sheet, x, y, w, h, title):
    d = ImageDraw.Draw(sheet)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=C("NAVY_PANEL"),
                outline=C("GOLD_BRONZE"), width=2)
    d.text((x + 14, y + 10), title, fill=C("GOLD_BRIGHT"), font=font(17, True))
    return d


def label(d, x, y, text, size=12, color="TEXT_MUTED"):
    d.text((x, y), text, fill=C(color), font=font(size))


def main():
    pillar = [make_pillar(i) for i in (1, 2, 3)]
    carved, inlay = make_carved_panel(), make_gold_inlay()
    keris, lantern = make_keris(), make_lantern()
    for name, spr in [("pillar", pillar[2]), ("carved", carved),
                      ("inlay", inlay), ("keris", keris),
                      ("lantern", lantern)]:
        print(name, validate(spr.img, name))
    padded = Sprite(52, 96)
    padded.paste(keris, 12, 8)
    keris_glow = glow_from_mask(padded, "LANTERN_FLAME", radius=12)
    lantern_glow = make_glow(64, 96, 32, 42, 34, "LANTERN_FLAME", ry=28)
    print("keris_glow", validate(keris_glow, "keris_glow", allow_semi=True))
    print("lantern_glow", validate(lantern_glow, "lantern_glow",
                                   allow_semi=True))

    W, H = 1248, 864
    sheet = Image.new("RGBA", (W, H), C("NAVY_ABYSS"))
    d = ImageDraw.Draw(sheet)
    d.text((24, 16), "GENERATOR SPRITE PROSEDURAL TINGKAT LANJUT — D01-H05",
           fill=C("GOLD_BRIGHT"), font=font(24, True))
    label(d, 24, 50, "tools/spritegen.py · shading berlapis + ukiran + glow "
                     "layer terpisah · warna palette.gd · cahaya kiri-atas",
          13, "TEXT_PARCHMENT")

    # A — shading berlapis
    d = panel(sheet, 24, 84, 592, 372, "A · SHADING BERLAPIS (tiang candi)")
    stages = ["1 flat 1 warna", "2 silinder 5 langkah",
              "3 + bevel/rim/lumut/sulur"]
    for i, spr in enumerate(pillar):
        x = 52 + i * 196
        sheet.alpha_composite(scaled(spr, 2), (x, 128))
        label(d, x - 8, 322, stages[i], 13, "TEXT_PARCHMENT")
    label(d, 40, 352, "ramp batu 5 token · quantize posisi per baris, "
                      "tanpa gradasi/pillow", 12)
    label(d, 40, 374, "juga: shade_sphere (bola/helm) · shade_bevel "
                      "(panel/peti) · rim_light", 12)
    label(d, 40, 396, "outline selektif STONE_CARVED, putus di sisi cahaya",
          12)
    label(d, 40, 418, "scatter cluster >=2px deterministik per seed "
                      "(lumut/bintik, wrap seamless)", 12)

    # B — ukiran
    d = panel(sheet, 632, 84, 592, 372, "B · UKIRAN CARVE-EMBOSS")
    sheet.alpha_composite(scaled(carved, 2), (712, 124))
    label(d, 712, 282, "kawung · tumpal · sulur · bingkai sudut — garis "
                       "gelap + highlight 1px di bawah", 12)
    sheet.alpha_composite(scaled(inlay, 2), (712, 308))
    label(d, 712, 394, "tatahan emas (inlay_motif) di panel navy — untuk "
                       "UI/sabuk/peti", 12)
    label(d, 648, 418, "motif juga: parang (kain) · semua motif = himpunan "
                       "titik, diukir ke mask permukaan", 12)

    # C — glow
    d = panel(sheet, 24, 472, 592, 368, "C · GLOW = LAYER TERPISAH")
    views = []
    plain = Image.new("RGBA", (52, 96), C("NIGHT_SKY"))
    plain.alpha_composite(padded.img, (0, 0))
    views.append((plain, "tanpa glow"))
    layer = Image.new("RGBA", (52, 96), C("NIGHT_SKY"))
    layer.alpha_composite(keris_glow, (0, 0))
    views.append((layer, "layer glow saja"))
    comp = Image.new("RGBA", (52, 96), C("NIGHT_SKY"))
    comp.alpha_composite(keris_glow, (0, 0))
    comp.alpha_composite(padded.img, (0, 0))
    views.append((comp, "composite 1 overlay"))
    for i, (img, cap) in enumerate(views):
        x = 64 + i * 168
        sheet.alpha_composite(scaled(img, 2), (x, 524))
        d.rectangle([x - 1, 523, x + 104, 524 + 192],
                    outline=C("NAVY_PANEL_3"), width=1)
        label(d, x - 4, 726, cap, 13, "TEXT_PARCHMENT")
    label(d, 40, 756, "glow_from_mask: dilasi bentuk bilah, cincin alpha "
                       "46/34/22/12 (maks ~0,18)", 12)
    label(d, 40, 778, "badan sprite tetap alpha 0/255 · glow radial elips "
                       "untuk lentera/api (panel D)", 12)
    label(d, 40, 800, "composite SEKALI — alpha menumpuk jadi blob "
                       "(pelajaran D01-H01)", 12)

    # D — kombinasi
    d = panel(sheet, 632, 472, 592, 368, "D · KOMBINASI: LENTERA BATU 64x96")
    scene = Image.new("RGBA", (150, 108), C("NIGHT_SKY"))
    sd = ImageDraw.Draw(scene)
    sd.rectangle([0, 92, 149, 107], fill=C("FOREST_DEEP"))
    sd.rectangle([0, 92, 149, 94], fill=C("MOSS"))
    for sx, sy in ((12, 10), (40, 22), (118, 8), (136, 30), (96, 16)):
        sd.rectangle([sx, sy, sx + 1, sy + 1], fill=C("MOON"))
    for fx, fy in ((18, 70), (128, 62), (108, 84)):
        sd.rectangle([fx, fy, fx + 1, fy + 1], fill=C("LEAF_HIGHLIGHT"))
    sd.ellipse([48, 98, 102, 105], fill=C("NAVY_LINE", 76))  # bayangan 0,30
    scene.alpha_composite(lantern_glow, (43, 6))
    scene.alpha_composite(lantern.img, (43, 6))
    sheet.alpha_composite(scaled(scene, 3), (676, 516))
    d.rectangle([675, 515, 676 + 450, 516 + 324], outline=C("NAVY_PANEL_3"))
    # tampil 1:1
    sheet.alpha_composite(lantern.img, (1148, 700))
    d.rectangle([1146, 698, 1148 + 64, 700 + 96], outline=C("GOLD_BRONZE"))
    label(d, 1148, 676, "1:1", 12, "GOLD_BRIGHT")
    label(d, 1138, 516, "atap", 11)
    label(d, 1138, 536, "+ mustaka", 11)
    label(d, 1138, 566, "api+glow", 11)
    label(d, 1138, 596, "radial", 11)
    label(d, 1138, 626, "sulur ukir", 11)
    label(d, 1138, 656, "kawung alas", 11)

    label(d, 24, 846, "docs/GENERATOR-SPRITE.md · uji: python3 "
                          "tools/spritegen.py --selftest", 11)
    sheet.save(OUT_PNG)
    buf = io.BytesIO()
    sheet.save(buf, "PNG")
    b64 = base64.b64encode(buf.getvalue()).decode()
    OUT_SVG.write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
        f'viewBox="0 0 {W} {H}"><image width="{W}" height="{H}" '
        f'href="data:image/png;base64,{b64}"/></svg>')
    print(f"sheet {OUT_PNG} {sheet.size} + .svg")


if __name__ == "__main__":
    main()
