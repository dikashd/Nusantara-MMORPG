#!/usr/bin/env python3
"""Generator sprite prosedural tingkat lanjut (D01-H05).

Library bersama untuk semua aset prosedural sprint: shading berlapis
(ramp palet, cahaya kiri-atas), ukiran Nusantara (kawung, tumpal, sulur,
parang, bingkai sudut) dengan teknik carve-emboss, dan glow sebagai
layer terpisah beralpha bertingkat. Mengikat aturan
docs/STYLE-GUIDE-PIXEL.md §4-§5 dan palet beku client/scripts/palette.gd:
warna opak WAJIB subset palet, alpha badan hanya 0/255, glow alpha
maks 46/255 (~0,18, konvensi D01-H02) dalam satu overlay, tanpa gradasi
halus/AA/pillow, cluster detail minimal 2px.

Pakai dari script aset lain:
    from spritegen import Sprite, RAMPS, carve_motif, motif_kawung, ...
    s = Sprite(48, 64); s.rect(...); s.shade_cylinder(RAMPS["stone"])
Uji mandiri: python3 tools/spritegen.py --selftest
Bukti visual: python3 tools/make_spritegen_proof.py
"""
import math
import random
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
PALETTE_GD = ROOT / "client/scripts/palette.gd"

PAL = {}
for _name, _hex in re.findall(r'const (\w+) := Color\("([0-9a-f]{6})"\)',
                              PALETTE_GD.read_text()):
    PAL[_name] = tuple(int(_hex[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def C(name, alpha=255):
    """Warna palet by token; alpha hanya untuk layer glow/bayangan/kabut."""
    r, g, b, _ = PAL[name]
    return (r, g, b, alpha)


def luminance(rgba):
    r, g, b = rgba[:3]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


# Ramp material gelap -> terang (token palet beku, STYLE-GUIDE §4:
# shading 3-4 langkah per permukaan, outline = langkah tergelap ramp).
RAMPS = {
    "stone": ["STONE_CARVED", "STONE_SHADOW", "STONE", "STONE_LIGHT",
              "STONE_HIGHLIGHT"],
    "moss": ["FOREST_DEEP", "MOSS", "GRASS", "MOSS_LIGHT", "LEAF_HIGHLIGHT"],
    "brick": ["BRICK_DARK", "BRICK", "ROOF", "BRICK_LIGHT"],
    "gold": ["GOLD_DEEP", "GOLD_BRONZE", "GOLD", "GOLD_BRIGHT", "GOLD_PALE"],
    "navy": ["NAVY_LINE", "NAVY_PANEL", "NAVY_PANEL_2", "NAVY_PANEL_3"],
    "maroon": ["BRICK_DARK", "CLOTH_MAROON", "CLASS_PENDEKAR", "BRICK_LIGHT"],
    "indigo": ["NAVY_PANEL", "CLOTH_INDIGO", "NAVY_PANEL_3", "FOG"],
    "skin": ["STONE_SHADOW", "SKIN_SHADOW", "SKIN", "CLOTH_CREAM"],
    "lantern": ["LANTERN_EMBER", "LANTERN_FLAME", "LANTERN_CORE"],
}
OUTLINE_FOR = {  # outline selektif per material (bukan #000 / NAVY_LINE)
    "stone": "STONE_CARVED", "moss": "FOREST_DEEP", "brick": "BRICK_DARK",
    "gold": "GOLD_DEEP", "maroon": "BRICK_DARK", "skin": "STONE_CARVED",
}

GLOW_MAX_ALPHA = 46          # ~0,18 x 255 (konvensi alpha D01-H02)
GLOW_STEPS = (46, 34, 22, 12)  # cincin bertingkat, bukan gradasi halus


class Sprite:
    """Canvas RGBA + primitif pixel + operasi shading/ukiran/glow."""

    def __init__(self, w, h, img=None):
        self.img = img if img is not None else Image.new("RGBA", (w, h),
                                                         (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    @property
    def size(self):
        return self.img.size

    # --- primitif (semua warna token palet) ---
    def px(self, x, y, name):
        if 0 <= x < self.img.width and 0 <= y < self.img.height:
            self.img.putpixel((x, y), C(name))

    def rect(self, x, y, w, h, name):
        self.d.rectangle([x, y, x + w - 1, y + h - 1], fill=C(name))

    def hline(self, x, y, w, name):
        self.rect(x, y, w, 1, name)

    def vline(self, x, y, h, name):
        self.rect(x, y, 1, h, name)

    def ellipse(self, x, y, w, h, name, outline=None):
        self.d.ellipse([x, y, x + w - 1, y + h - 1], fill=C(name),
                       outline=C(outline) if outline else None)

    def polygon(self, pts, name):
        self.d.polygon(pts, fill=C(name))

    def line(self, pts, name, width=1):
        self.d.line(pts, fill=C(name), width=width, joint="curve")

    def paste(self, other, x, y):
        self.img.alpha_composite(other.img if isinstance(other, Sprite)
                                 else other, (x, y))
        self.d = ImageDraw.Draw(self.img)

    def mask(self):
        """Himpunan (x,y) pixel opak."""
        px = self.img.load()
        return {(x, y) for y in range(self.img.height)
                for x in range(self.img.width) if px[x, y][3] == 255}

    # --- shading berlapis ---
    def shade_cylinder(self, ramp, mask=None, flip=False,
                       bands=(0.10, 0.34, 0.74, 0.92)):
        """Shading silinder vertikal: terang kiri -> gelap kanan (cahaya
        kiri-atas). Posisi relatif per baris di-quantize ke langkah ramp;
        `bands` = ambang fraksi lebar untuk tiap batas langkah (len =
        len(ramp)-1). Untuk tiang, batang pohon, badan, kendi."""
        mask = self.mask() if mask is None else mask
        rows = {}
        for x, y in mask:
            rows.setdefault(y, []).append(x)
        px = self.img.load()
        for y, xs in rows.items():
            lo, hi = min(xs), max(xs)
            span = max(1, hi - lo)
            for x in xs:
                t = (x - lo) / span
                if flip:
                    t = 1 - t
                step = sum(t > b for b in bands)          # 0=terang
                idx = len(ramp) - 1 - min(step, len(ramp) - 1)
                px[x, y] = C(ramp[idx])
        return self

    def shade_sphere(self, ramp, cx, cy, r, light=(-0.45, -0.45)):
        """Shading bola/buah/helm: jarak dari titik cahaya kiri-atas
        di-quantize ke ramp (bukan gradasi). Hanya pixel opak dalam r."""
        px = self.img.load()
        lx, ly = cx + light[0] * r, cy + light[1] * r
        for x, y in self.mask():
            dist = math.hypot(x - lx, y - ly) / (2.0 * r)
            idx = len(ramp) - 1 - min(len(ramp) - 1,
                                      int(dist * len(ramp) * 1.35))
            px[x, y] = C(ramp[max(0, idx)])
        return self

    def shade_bevel(self, ramp, mask=None, hi=1, sh=2):
        """Bevel tepi: highlight `hi` px di tepi atas/kiri, bayangan `sh`
        px di tepi bawah/kanan, di atas isi yang sudah ada. Untuk panel
        batu, peti, lempeng, atap. Isi harus sudah ramp[len//2] dst."""
        mask = self.mask() if mask is None else mask
        px = self.img.load()
        light, dark = ramp[-1], ramp[0]
        mid_dark = ramp[1] if len(ramp) > 2 else ramp[0]
        for x, y in mask:
            if any((x, y - k) not in mask for k in range(1, hi + 1)) or \
               any((x - k, y) not in mask for k in range(1, hi + 1)):
                px[x, y] = C(light)
            elif (x, y + 1) not in mask or (x + 1, y) not in mask:
                px[x, y] = C(dark)
            elif sh > 1 and ((x, y + 2) not in mask or (x + 2, y) not in mask):
                px[x, y] = C(mid_dark)
        return self

    def rim_light(self, name, mask=None, sides=("top", "left")):
        """Rim light 1px di tepi menghadap cahaya (outline putus di sana)."""
        mask = self.mask() if mask is None else mask
        px = self.img.load()
        for x, y in mask:
            if ("top" in sides and (x, y - 1) not in mask) or \
               ("left" in sides and (x - 1, y) not in mask):
                px[x, y] = C(name)
        return self

    def add_outline(self, name, mask=None, break_light=False):
        """Outline selektif 1px di sekeliling pixel opak. break_light=True
        melewatkan sisi atas/kiri agar rim light tidak tertutup outline."""
        mask = self.mask() if mask is None else mask
        px = self.img.load()
        for x, y in mask:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < self.img.width and 0 <= ny < self.img.height):
                    continue
                if (nx, ny) in mask or px[nx, ny][3] == 255:
                    continue
                if break_light and (dx, dy) in ((-1, 0), (0, -1)):
                    continue
                px[nx, ny] = C(name)
        return self

    def scatter(self, name, n, seed, region=None, mask=None,
                sizes=((2, 2), (2, 1), (3, 2), (1, 2)), wrap=False):
        """Cluster tekstur deterministik (lumut, bintik batu, helai):
        ukuran cluster >=2px (STYLE-GUIDE §4), hanya di atas mask/region.
        wrap=True untuk tile seamless (cluster menyambung tepi)."""
        rng = random.Random(seed)
        w, h = self.img.size
        x0, y0, x1, y1 = region or (0, 0, w, h)
        px = self.img.load()
        for _ in range(n):
            cw, ch = rng.choice(sizes)
            x = rng.randrange(x0, max(x0 + 1, x1 - (0 if wrap else cw)))
            y = rng.randrange(y0, max(y0 + 1, y1 - (0 if wrap else ch)))
            for dx in range(cw):
                for dy in range(ch):
                    nx, ny = x + dx, y + dy
                    if wrap:
                        nx, ny = x0 + (nx - x0) % (x1 - x0), \
                                 y0 + (ny - y0) % (y1 - y0)
                    if 0 <= nx < w and 0 <= ny < h and \
                            (mask is None or (nx, ny) in mask):
                        px[nx, ny] = C(name)
        return self

    def mirror_x(self):
        return Sprite(*self.img.size,
                      img=self.img.transpose(Image.FLIP_LEFT_RIGHT))


# --- ukiran: motif sebagai himpunan titik, diukir dengan carve-emboss ---
def _circle_pts(cx, cy, r):
    pts = set()
    for deg in range(360):
        a = math.radians(deg)
        pts.add((round(cx + r * math.cos(a)), round(cy + r * math.sin(a))))
    return pts


def motif_kawung(cx, cy, r):
    """Kawung: 4 kelopak lingkaran tumpang tindih + belah ketupat tengah."""
    pts = set()
    d = r * 0.62
    for dx, dy in ((0, -d), (0, d), (-d, 0), (d, 0)):
        pts |= _circle_pts(cx + dx, cy + dy, r * 0.62)
    for i in range(-2, 3):                       # ketupat tengah
        pts.add((cx + i, cy - (2 - abs(i))))
        pts.add((cx + i, cy + (2 - abs(i))))
    return pts


def motif_tumpal(x, y, w, h, n, point_up=True):
    """Tumpal: deret segitiga (pucuk rebung) selebar w, n buah."""
    pts = set()
    tw = w / n
    for i in range(n):
        x0 = x + i * tw
        for row in range(h):
            t = row / max(1, h - 1)
            half = (tw / 2) * (t if point_up else 1 - t)
            yy = y + (h - 1 - row if point_up else row)
            for xx in range(round(x0 + tw / 2 - half),
                            round(x0 + tw / 2 + half) + 1):
                if row in (0, h - 1) or xx in (round(x0 + tw / 2 - half),
                                               round(x0 + tw / 2 + half)):
                    pts.add((xx, yy))
    return pts


def motif_sulur(x, y, length, amp=3, vertical=True, phase=0.0):
    """Sulur: batang gelombang sinus + daun cluster 2x2 selang-seling +
    ujung melingkar. Untuk tepi panel, tiang, bingkai."""
    pts = set()
    for i in range(length):
        off = round(amp * math.sin(phase + i * 2 * math.pi / 18))
        px_, py_ = (x + off, y + i) if vertical else (x + i, y + off)
        pts.add((px_, py_))
        if i % 9 == 4:                           # daun
            side = 1 if (i // 9) % 2 == 0 else -1
            for dx in (1, 2):
                for dy in (0,):  # daun 2x1: cluster >=2px, tidak menggumpal
                    pts.add((px_ + side * dx, py_ + dy) if vertical
                            else (px_ + dy, py_ + side * dx))
    ex, ey = (x, y + length) if vertical else (x + length, y)
    pts |= _circle_pts(ex + (2 if vertical else 0), ey + (0 if vertical else 2), 2)
    return pts


def motif_parang(x, y, w, h, gap=7):
    """Parang: garis diagonal sejajar miring (lereng) untuk kain/lempeng."""
    pts = set()
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            if (xx + yy * 2) % gap == 0:
                pts.add((xx, yy))
    return pts


def motif_frame(x, y, w, h, corner=5):
    """Bingkai ukiran panel: garis ganda + belah ketupat di 4 sudut."""
    pts = set()
    for inset in (0, 2):
        for xx in range(x + inset, x + w - inset):
            pts.add((xx, y + inset)); pts.add((xx, y + h - 1 - inset))
        for yy in range(y + inset, y + h - inset):
            pts.add((x + inset, yy)); pts.add((x + w - 1 - inset, yy))
    for cx, cy in ((x + 1, y + 1), (x + w - 2, y + 1),
                   (x + 1, y + h - 2), (x + w - 2, y + h - 2)):
        for i in range(-corner // 2, corner // 2 + 1):
            pts.add((cx + i, cy)); pts.add((cx, cy + i))
    return pts


def carve_motif(sprite, pts, dark="STONE_CARVED", hi="STONE_HIGHLIGHT",
                mask=None):
    """Ukir motif ke permukaan: garis gelap 1px + highlight 1px tepat di
    bawahnya (emboss cahaya kiri-atas) — ukiran terbaca sebagai relief,
    bukan gambar tempel. Hanya menulis di atas pixel opak (mask)."""
    mask = sprite.mask() if mask is None else mask
    px = sprite.img.load()
    pts = {(x, y) for x, y in pts if (x, y) in mask}
    for x, y in pts:                             # highlight dulu, gelap menang
        if (x, y + 1) in mask and (x, y + 1) not in pts:
            px[x, y + 1] = C(hi)
    for x, y in pts:
        px[x, y] = C(dark)
    return sprite


def inlay_motif(sprite, pts, name="GOLD", hi="GOLD_BRIGHT", mask=None):
    """Motif tatahan emas di atas permukaan gelap (panel UI, sabuk, peti):
    isi emas + 1px terang di sisi atas-kiri motif."""
    mask = sprite.mask() if mask is None else mask
    px = sprite.img.load()
    pts = {(x, y) for x, y in pts if (x, y) in mask}
    for x, y in pts:
        px[x, y] = C(hi if (x, y - 1) not in pts else name)
    return sprite


# --- glow: layer terpisah, alpha bertingkat, satu overlay ---
def make_glow(w, h, cx, cy, radius, color="LANTERN_FLAME", ry=None,
              steps=GLOW_STEPS):
    """Glow radial elips: cincin alpha bertingkat (maks 46), tepi keras
    per cincin ala pixel-art — bukan blur/gradasi. Composite SEKALI di
    atas scene (alpha menumpuk = blob, pelajaran moodboard D01-H01)."""
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    ry = radius if ry is None else ry
    for y in range(h):
        for x in range(w):
            t = math.hypot((x - cx) / radius, (y - cy) / ry)
            if t < 1.0:
                ring = min(len(steps) - 1, int(t * len(steps)))
                px[x, y] = C(color, steps[ring])
    return img


def glow_from_mask(sprite, color="MOON", radius=6, steps=GLOW_STEPS):
    """Glow mengikuti bentuk sprite (bilah keris menyala, api): dilasi
    mask bertahap, alpha menurun per cincin jarak. Layer terpisah;
    pixel badan sprite sendiri tidak ikut (alpha 0 di atas badan)."""
    w, h = sprite.img.size
    mask = sprite.mask()
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    frontier, seen = set(mask), set(mask)
    ring_w = max(1, radius // len(steps))
    for ring, alpha in enumerate(steps):
        for _ in range(ring_w):
            nxt = set()
            for x, y in frontier:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1),
                               (1, 1), (1, -1), (-1, 1), (-1, -1)):
                    p = (x + dx, y + dy)
                    if 0 <= p[0] < w and 0 <= p[1] < h and p not in seen:
                        seen.add(p); nxt.add(p)
                        px[p[0], p[1]] = C(color, alpha)
            frontier = nxt
    return img


def validate(img, label, allow_semi=False):
    """Checklist STYLE-GUIDE §9 butir 2: pixel opak subset palet; alpha
    badan 0/255 (allow_semi=True hanya layer glow). Return statistik."""
    data = list(img.getdata())
    bad = {px for px in data if px[3] == 255 and px not in PAL.values()}
    semi = [px for px in data if 0 < px[3] < 255]
    assert not bad, f"{label}: warna di luar palet {bad}"
    if not allow_semi:
        assert not semi, f"{label}: {len(semi)} pixel semi-transparan di badan"
    else:
        assert all(px[3] <= GLOW_MAX_ALPHA for px in semi), \
            f"{label}: alpha glow > {GLOW_MAX_ALPHA}"
    return {"colors": len({px for px in data if px[3] == 255}),
            "semi": len(semi),
            "semi_alphas": sorted({px[3] for px in semi})}


def _selftest():
    # 1) Shading silinder: >=4 langkah ramp, kiri lebih terang dari kanan
    s = Sprite(32, 48)
    s.rect(6, 2, 20, 44, "STONE")
    s.shade_cylinder(RAMPS["stone"])
    px = s.img.load()
    left = sum(luminance(px[7, y]) for y in range(4, 44)) / 40
    right = sum(luminance(px[24, y]) for y in range(4, 44)) / 40
    used = {px[x, y] for x in range(6, 26) for y in range(2, 46)}
    assert left > right + 40, f"silinder: kiri {left:.0f} !> kanan {right:.0f}"
    assert len(used) >= 4, f"silinder: hanya {len(used)} langkah ramp"
    print(f"PASS shade_cylinder: {len(used)} langkah, luminansi kiri "
          f"{left:.0f} > kanan {right:.0f}")

    # 2) Bevel + rim + outline selektif, tanpa #000
    s.shade_bevel(RAMPS["stone"], hi=1, sh=2)
    s.add_outline(OUTLINE_FOR["stone"])
    assert (0, 0, 0, 255) not in set(s.img.getdata())
    print("PASS bevel+outline selektif, tanpa hitam pekat:", validate(s.img, "pillar"))

    # 3) Ukiran carve-emboss: gelap + highlight di bawahnya, subset palet
    p = Sprite(64, 48)
    p.rect(2, 2, 60, 44, "STONE")
    p.shade_bevel(RAMPS["stone"])
    carve_motif(p, motif_kawung(32, 24, 13))
    carve_motif(p, motif_tumpal(6, 5, 52, 6, 8))
    carve_motif(p, motif_frame(4, 4, 56, 40))
    data = set(p.img.getdata())
    assert C("STONE_CARVED") in data and C("STONE_HIGHLIGHT") in data
    print("PASS carve kawung+tumpal+frame:", validate(p.img, "panel"))

    # 4) Glow radial & glow bentuk: alpha bertingkat <=46, badan bersih
    g = make_glow(64, 64, 32, 32, 28)
    st = validate(g, "glow", allow_semi=True)
    assert st["semi_alphas"] == sorted(GLOW_STEPS), st
    keris = Sprite(32, 64)
    for i in range(40):                          # bilah bergelombang (luk)
        keris.rect(14 + round(2 * math.sin(i / 5)), 4 + i, 3, 1, "MOON")
    keris.rect(11, 44, 10, 3, "GOLD")
    gm = glow_from_mask(keris, "LANTERN_FLAME", radius=8)
    stm = validate(gm, "glow-mask", allow_semi=True)
    assert stm["semi"] > 100 and validate(keris.img, "keris")["semi"] == 0
    print(f"PASS glow radial alpha {st['semi_alphas']}, glow bentuk "
          f"{stm['semi']}px, badan keris alpha 0/255")

    # 5) Deterministik: seed sama -> byte sama; seed beda -> beda
    def scattered(seed):
        t = Sprite(32, 32)
        t.rect(0, 0, 32, 32, "GRASS")
        t.scatter("MOSS", 26, seed, wrap=True)
        t.scatter("MOSS_LIGHT", 18, seed + 1, wrap=True)
        return t.img.tobytes()
    assert scattered(7) == scattered(7) != scattered(8)
    print("PASS scatter deterministik per seed (wrap seamless)")
    print("SELFTEST spritegen: SEMUA PASS")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        _selftest()
    else:
        print(__doc__)
