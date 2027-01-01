#!/usr/bin/env python3
"""Paint the 2048x2048 texture atlas for ado_parasol_09.

Outputs (source/textures/):
  ado_parasol_09_diffuse.png / .dds   (BC1 sRGB, DXGI 72)
  ado_parasol_09_normal.png  / .dds   (BC1 UNORM, DXGI 71, tangent space)
  ado_parasol_09_specular.png / .dds  (BC1 UNORM, DXGI 71)
  height_debug.png                    (height field used for the normal map)

Specular packing (RDR2 `standard` shader material map, verified against
native game _ma textures, e.g. col_tarp02_ma = (0, ~235, ~255)):
  R = metallic, G = roughness, B = ambient occlusion, A = 255.
B must be ~255 on cloth: B=0 zeroes the ambient term and the fabric
renders black except under direct point light.
Normal map: OpenGL-style tangent space (green aligned with +V).
"""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import parasol_geom as G
import bc

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "source", "textures")
TEX = 2048
rng = np.random.default_rng(1234)

# ------------------------------------------------------------------ palette
# Lavender Lace variant: pale lilac canopy, white lace, gold embroidery,
# soft pink roses, purple enamel cat handle, polished gold shaft.
IVORY = (216, 204, 242)       # canopy panel A (pale lilac)
IVORY_ALT = (197, 183, 234)   # canopy panel B (lilac)
SEAM = (176, 164, 214)
HEM = (248, 245, 252)         # white lace hem
PLUM_DEEP = (240, 236, 250)   # lace base light
AMETHYST = (201, 188, 234)    # lace base mid
VIOLET = (188, 172, 226)      # lace base deep / satin low
LAV = (196, 184, 228)
LAV_L = (252, 250, 255)
ROSE_O = (240, 183, 200)
ROSE_M = (222, 138, 172)
ROSE_D = (192, 88, 128)
ROSE_C = (155, 58, 98)
SAGE = (188, 152, 66)         # gold-embroidered leaves
SAGE_D = (140, 110, 42)
VEIN = (244, 214, 130)
WOOD = (198, 160, 66)         # gold shaft (brushed)
WOOD_D = (150, 116, 40)
WOOD_L = (228, 192, 96)
BRASS = (201, 162, 39)
BRASS_HI = (236, 202, 94)
BRASS_LO = (138, 109, 31)
FUR = (134, 102, 186)         # purple cat
FUR_SH = (100, 74, 150)
PINK = (238, 166, 192)
NOSE = (232, 116, 160)
GEM = (222, 120, 172)         # pink gems
GEM_HI = (246, 174, 208)
GEM_LO = (176, 72, 124)
BG = (96, 88, 130)

diffuse = Image.new("RGBA", (TEX, TEX), BG + (255,))
# NOTE: ImageDraw shapes replace pixels (no blending) in this Pillow build,
# so all diffuse vector art goes to an overlay that is alpha-composited.
overlay = Image.new("RGBA", (TEX, TEX), (0, 0, 0, 0))
D = ImageDraw.Draw(overlay)


def flush():
    """Composite the overlay onto diffuse and clear it."""
    diffuse.alpha_composite(overlay)
    overlay.paste(Image.new("RGBA", (TEX, TEX), (0, 0, 0, 0)), (0, 0))
height_img = Image.new("L", (TEX, TEX), 128)
HD = ImageDraw.Draw(height_img)


def rect(name):
    return G.ATLAS[name]


def vgrad(name, top, bottom):
    flush()
    x0, y0, x1, y1 = rect(name)
    arr = np.zeros((y1 - y0, x1 - x0, 3), dtype=np.float32)
    t = np.linspace(0, 1, y1 - y0)[:, None, None]
    arr[:] = (np.array(top, dtype=np.float32) * (1 - t) + np.array(bottom, dtype=np.float32) * t)
    im = Image.fromarray(arr.astype(np.uint8), "RGB").convert("RGBA")
    diffuse.paste(im, (x0, y0))


def speckle(name, n, colors, rmin=1, rmax=3, alpha=60):
    x0, y0, x1, y1 = rect(name)
    for _ in range(n):
        x = rng.integers(x0, x1)
        y = rng.integers(y0, y1)
        r = rng.integers(rmin, rmax + 1)
        c = colors[rng.integers(len(colors))]
        D.ellipse([x - r, y - r, x + r, y + r], fill=c + (alpha,))


def hrect(name, val=128):
    x0, y0, x1, y1 = rect(name)
    HD.rectangle([x0, y0, x1 - 1, y1 - 1], fill=val)


def petal(draw, cx, cy, ang, length, width, fill):
    """Teardrop petal polygon pointing along ang."""
    pts = []
    for i in range(13):
        t = i / 12
        w = width * math.sin(math.pi * (0.08 + 0.84 * t)) * (1 - 0.25 * t)
        r = length * (0.25 + 0.75 * t)
        pts.append((cx + r * math.cos(ang) + w * 0.5 * math.cos(ang + math.pi / 2),
                    cy + r * math.sin(ang) + w * 0.5 * math.sin(ang + math.pi / 2)))
    for i in range(12, -1, -1):
        t = i / 12
        w = width * math.sin(math.pi * (0.08 + 0.84 * t)) * (1 - 0.25 * t)
        r = length * (0.25 + 0.75 * t)
        pts.append((cx + r * math.cos(ang) + w * 0.5 * math.cos(ang - math.pi / 2),
                    cy + r * math.sin(ang) + w * 0.5 * math.sin(ang - math.pi / 2)))
    draw.polygon(pts, fill=fill)

def mini_flower(cx, cy, r, colpetal, colcenter):
    for k in range(5):
        a = 2 * math.pi * k / 5
        x, y = cx + r * 0.55 * math.cos(a), cy + r * 0.55 * math.sin(a)
        D.ellipse([x - r * 0.42, y - r * 0.42, x + r * 0.42, y + r * 0.42],
                  fill=colpetal + (150,))
    D.ellipse([cx - r * 0.3, cy - r * 0.3, cx + r * 0.3, cy + r * 0.3],
              fill=colcenter + (180,))


# ------------------------------------------------------------------ canopy
def paint_canopy():
    x0, y0, x1, y1 = rect("canopy_disc")
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    R = (x1 - x0) // 2 - 4
    # 12 alternating panels
    for p in range(12):
        a0 = p * 30
        col = IVORY if p % 2 == 0 else IVORY_ALT
        D.pieslice([cx - R, cy - R, cx + R, cy + R], a0, a0 + 30, fill=col + (255,))
    flush()  # commit panels first so translucent rings blend over ivory, not BG
    # subtle outward darkening rings
    for rr, al in ((0.98, 26), (0.9, 18), (0.78, 10)):
        r = int(R * rr)
        D.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(190, 168, 132, al + 60), width=26)
    # hem band (outer annulus)
    D.ellipse([cx - R, cy - R, cx + R, cy + R], outline=HEM + (255,), width=52)
    D.ellipse([cx - R + 26, cy - R + 26, cx + R - 26, cy + R - 26],
              outline=(214, 193, 158, 255), width=3)
    # panel seams + stitch rings
    for p in range(12):
        a = math.radians(p * 30)
        for rr in (0.30, 0.62, 0.88):
            r = R * rr
            x, y = cx + r * math.cos(a), cy + r * math.sin(a)
            x2, y2 = cx + r * 1.012 * math.cos(a), cy + r * 1.012 * math.sin(a)
            D.line([x, y, x2, y2], fill=SEAM + (200,), width=3)
    for rr in (0.30, 0.62, 0.88):
        r = int(R * rr)
        for k in range(72):
            a = 2 * math.pi * k / 72
            x, y = cx + r * math.cos(a), cy + r * math.sin(a)
            x2, y2 = cx + (r + 7) * math.cos(a), cy + (r + 7) * math.sin(a)
            D.line([x, y, x2, y2], fill=(176, 152, 112, 220), width=2)
            HD.line([x, y, x2, y2], fill=185, width=2)
    # white lace border: two eyelet rings near the rim + scallop arcs
    for rr_frac, dot_r in ((0.905, 7), (0.955, 5)):
        rr = int(R * rr_frac)
        D.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(252, 250, 255, 230), width=5)
        for k in range(60):
            a = 2 * math.pi * k / 60 + rr_frac
            x, y = cx + rr * math.cos(a), cy + rr * math.sin(a)
            D.ellipse([x - dot_r, y - dot_r, x + dot_r, y + dot_r], fill=(250, 248, 255, 255))
            D.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(178, 166, 214, 220))
            HD.ellipse([x - dot_r, y - dot_r, x + dot_r, y + dot_r], fill=175)
    # gold vine arcs embroidered across the panels
    for rr_frac, a0, a1 in ((0.42, 10, 150), (0.58, 190, 330), (0.70, 60, 210), (0.34, 220, 350)):
        rr = int(R * rr_frac)
        D.arc([cx - rr, cy - rr, cx + rr, cy + rr], a0, a1, fill=(196, 158, 66, 170), width=4)
        HD.arc([cx - rr, cy - rr, cx + rr, cy + rr], a0, a1, fill=165, width=3)
    # gold 4-point sparkle stars scattered on the lilac cloth
    def gold_star(x, y, r):
        pts = []
        for k in range(8):
            a = math.pi * k / 4 - math.pi / 2
            rad = r if k % 2 == 0 else r * 0.30
            pts.append((x + rad * math.cos(a), y + rad * math.sin(a)))
        D.polygon(pts, fill=(216, 176, 74, 230))
        HD.polygon(pts, fill=185)
    for _ in range(34):
        a = rng.uniform(0, 2 * math.pi)
        r = R * rng.uniform(0.20, 0.92)
        gold_star(cx + r * math.cos(a), cy + r * math.sin(a), rng.uniform(6, 12))
    # white lace flowers + gold leaves scattered over the panels
    for _ in range(40):
        a = rng.uniform(0, 2 * math.pi)
        r = R * rng.uniform(0.18, 0.86)
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        mini_flower(x, y, rng.uniform(6, 10), (250, 248, 255), (214, 182, 96))
        for _ in range(2):
            lx, ly = x + rng.uniform(-18, 18), y + rng.uniform(-18, 18)
            D.ellipse([lx - 5, ly - 2, lx + 5, ly + 2], fill=SAGE + (170,))
    # centre medallion ring of tiny buds
    for k in range(12):
        a = 2 * math.pi * k / 12
        x, y = cx + 58 * math.cos(a), cy + 58 * math.sin(a)
        D.ellipse([x - 9, y - 9, x + 9, y + 9], fill=ROSE_D + (230,))
        D.ellipse([x - 4, y - 4, x + 4, y + 4], fill=ROSE_C + (230,))
    # height: hem raised, seams grooved
    HD.ellipse([cx - R, cy - R, cx + R, cy + R], outline=150, width=52)
    for p in range(12):
        a = math.radians(p * 30)
        HD.line([cx, cy, cx + R * math.cos(a), cy + R * math.sin(a)], fill=95, width=2)


# ------------------------------------------------------------------ lace
def paint_lace(name, scallops=True, fans=False):
    x0, y0, x1, y1 = rect(name)
    vgrad(name, PLUM_DEEP, AMETHYST)
    h = y1 - y0
    # scalloped top edge
    step = 64
    if scallops:
        for x in range(x0 - 32, x1 + 32, step):
            D.pieslice([x, y0 - step // 2, x + step, y0 + step // 2], 0, 180, fill=(250, 248, 255, 255))
            HD.pieslice([x, y0 - step // 2, x + step, y0 + step // 2], 0, 180, fill=165)
    # lattice diamonds
    sp = 46
    for dx in range(-2 * h, x1 - x0 + 2 * h, sp):
        D.line([x0 + dx, y1, x0 + dx + h, y0], fill=LAV + (55,), width=2)
        D.line([x0 + dx, y0, x0 + dx + h, y1], fill=LAV + (55,), width=2)
        HD.line([x0 + dx, y1, x0 + dx + h, y0], fill=105, width=2)
        HD.line([x0 + dx, y0, x0 + dx + h, y1], fill=105, width=2)
    # eyelet holes: rows of dark circles with light crescent
    rows = 3 if fans else 4
    for ri in range(rows):
        yy = y0 + h * (0.28 + 0.2 * ri)
        for x in range(x0 + 24, x1 - 10, 48):
            xx = x + (16 if ri % 2 else 0)
            D.ellipse([xx - 9, yy - 9, xx + 9, yy + 9], fill=(176, 166, 210, 255))
            D.arc([xx - 9, yy - 9, xx + 9, yy + 9], 200, 320, fill=LAV_L + (200,), width=2)
            HD.ellipse([xx - 9, yy - 9, xx + 9, yy + 9], fill=45)
    if fans:
        for x in range(x0 + 30, x1 - 20, 96):
            yy = y0 + h * 0.52
            D.pieslice([x - 34, yy - 34, x + 34, yy + 34], 180, 360, outline=LAV_L + (220,), width=4)
            HD.arc([x - 34, yy - 34, x + 34, yy + 34], 180, 360, fill=180, width=3)
    # bottom band + stitch row
    D.rectangle([x0, y1 - 26, x1, y1], fill=(250, 248, 255, 255))
    HD.rectangle([x0, y1 - 26, x1, y1], fill=150)
    for x in range(x0 + 6, x1, 16):
        D.line([x, y1 - 13, x + 8, y1 - 13], fill=LAV_L + (220,), width=2)
        HD.line([x, y1 - 13, x + 8, y1 - 13], fill=190, width=2)


# ------------------------------------------------------------------ satin
def paint_satin(name, base_top=VIOLET, base_bot=AMETHYST, stitch=True):
    x0, y0, x1, y1 = rect(name)
    vgrad(name, base_top, base_bot)
    w, h = x1 - x0, y1 - y0
    # sheen across width (u)
    flush()
    arr = np.asarray(diffuse.crop((x0, y0, x1, y1)).convert("RGB")).astype(np.float32)
    u = np.linspace(0, 1, w)[None, :]
    sheen = (22 * np.sin(u * np.pi) ** 1.5)[:, :, None] * np.ones((h, w, 1))
    arr = np.clip(arr + sheen, 0, 255).astype(np.uint8)
    diffuse.paste(Image.fromarray(arr, "RGB").convert("RGBA"), (x0, y0))
    if stitch:
        for fx in (0.07, 0.93):
            xx = x0 + int(w * fx)
            yy = y0 + 8
            while yy < y1 - 12:
                D.line([xx, yy, xx, yy + 10], fill=LAV_L + (220,), width=2)
                HD.line([xx, yy, xx, yy + 10], fill=185, width=2)
                yy += 20
    # subtle woven cross-hatch in height
    hh = np.asarray(height_img.crop((x0, y0, x1, y1))).astype(np.float32)
    xs = np.arange(w)[None, :]; ys = np.arange(h)[:, None]
    hh += 7 * np.sin(xs * np.pi / 2) * np.sin(ys * np.pi / 2)
    height_img.paste(Image.fromarray(np.clip(hh, 0, 255).astype(np.uint8), "L"), (x0, y0))


# ------------------------------------------------------------------ roses
def paint_rose(name, seed=0, hero=False):
    x0, y0, x1, y1 = rect(name)
    hrect(name, 120)
    # deep-rose backing so gaps between petals read as shadowed inner petals
    flush()
    D.rectangle([x0, y0, x1, y1], fill=(158, 62, 100, 255))
    flush()
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    R = min(x1 - x0, y1 - y0) / 2 - 6
    local = np.random.default_rng(100 + seed)
    rings = [(11, 0.98, ROSE_O, 150), (8, 0.68, ROSE_M, 170), (5, 0.40, ROSE_D, 195)]
    for ri, (count, rf, col, hval) in enumerate(rings):
        off = seed * 0.7 + ri * 0.5
        for k in range(count):
            a = 2 * math.pi * k / count + off
            L = R * rf * (0.70 if ri < 2 else 0.55)
            Wd = L * 1.0
            bx, by = cx + R * rf * 0.22 * math.cos(a), cy + R * rf * 0.22 * math.sin(a)
            petal(D, bx, by, a, L, Wd, col + (255,))
            # petal vein (darker lengthwise line) + tip highlight
            hx, hy = bx + L * 0.8 * math.cos(a), by + L * 0.8 * math.sin(a)
            D.line([bx + L * 0.15 * math.cos(a), by + L * 0.15 * math.sin(a), hx, hy],
                   fill=ROSE_D + (110,), width=2)
            D.line([bx + L * 0.40 * math.cos(a), by + L * 0.40 * math.sin(a), hx, hy],
                   fill=tuple(min(255, c + 34) for c in col) + (170,), width=3)
            # height petal (drawn shifted-out copy in gray)
            tmp = Image.new("L", (TEX, TEX), 0)
            petal(ImageDraw.Draw(tmp), bx, by, a, L, Wd, hval)
            harr = np.asarray(height_img).astype(np.int16)
            tarr = np.asarray(tmp).astype(np.int16)
            m = tarr > 0
            harr[m] = np.maximum(harr[m], tarr[m])
            height_img.paste(Image.fromarray(harr.astype(np.uint8), "L"), (0, 0))
    # spiral centre
    for rr, col in ((0.23, ROSE_D), (0.15, ROSE_C), (0.08, (120, 36, 68))):
        D.ellipse([cx - R * rr, cy - R * rr, cx + R * rr, cy + R * rr], fill=col + (255,))
    D.arc([cx - R * 0.2, cy - R * 0.2, cx + R * 0.2, cy + R * 0.2], 30, 300,
          fill=(200, 130, 155, 150), width=2)
    HD.ellipse([cx - R * 0.18, cy - R * 0.18, cx + R * 0.18, cy + R * 0.18], fill=215)
    if hero:
        # soft outer scallop shading (subtle, low alpha)
        for k in range(11):
            a = 2 * math.pi * k / 11 + seed * 0.7
            x, y = cx + R * 0.90 * math.cos(a), cy + R * 0.90 * math.sin(a)
            D.ellipse([x - 6, y - 6, x + 6, y + 6], fill=ROSE_D + (90,))


# ------------------------------------------------------------------ parts
def paint_shaft():
    x0, y0, x1, y1 = rect("shaft")
    w, h = x1 - x0, y1 - y0
    # vertical grain via column noise (numpy)
    raw = rng.normal(0, 1, w + 24)
    col = np.convolve(raw, np.ones(9) / 9, mode="valid")[:w]
    col = col * (14 / (np.std(col) + 1e-9))
    base = np.zeros((h, w, 3), dtype=np.float32)
    vgrad_arr = np.linspace(0, 1, h)[:, None, None]
    base[:] = np.array(WOOD, dtype=np.float32) * (1 - 0.18 * vgrad_arr)
    base += col[None, :, None]
    # long grain streaks
    for _ in range(60):
        xx = rng.integers(0, w)
        dark = rng.random() < 0.6
        c = WOOD_D if dark else WOOD_L
        width = int(rng.integers(1, 4))
        yy0 = int(rng.integers(0, h // 3))
        yy1 = int(rng.integers(2 * h // 3, h))
        base[yy0:yy1, xx:xx + width] = base[yy0:yy1, xx:xx + width] * 0.55 + np.array(c) * 0.45
    # a couple of knots (radial falloff)
    yy0, xx0 = np.mgrid[0:h, 0:w]
    for _ in range(2):
        kx, ky = int(rng.integers(24, w - 24)), int(rng.integers(34, h - 34))
        dist = ((xx0 - kx) / 7.0) ** 2 + ((yy0 - ky) / 11.0) ** 2
        base *= (1 - 0.16 * np.exp(-dist))[:, :, None]
    arr = np.clip(base, 0, 255).astype(np.uint8)
    diffuse.paste(Image.fromarray(arr, "RGB").convert("RGBA"), (x0, y0))
    # brass collar zone painted under the 3D collar (v 0.408..0.462)
    cy0 = y0 + int(h * 0.408)
    cy1 = y0 + int(h * 0.462)
    for yy in range(cy0, cy1):
        t = (yy - cy0) / max(1, cy1 - cy0)
        shade = 0.75 + 0.45 * math.sin(t * math.pi)
        c = tuple(int(min(255, ch * shade)) for ch in BRASS)
        D.line([x0, yy, x1, yy], fill=c + (255,))
    HD.rectangle([x0, cy0, x1, cy1], fill=170)
    # grain height streaks
    hh = np.asarray(height_img.crop((x0, y0, x1, y1))).astype(np.float32)
    yy = np.arange(h)[:, None]
    hh += (6 * np.sin(yy * 0.11 + col[None, :] * 0.05)).astype(np.float32)
    height_img.paste(Image.fromarray(np.clip(hh, 0, 255).astype(np.uint8), "L"), (x0, y0))


def paint_finial():
    vgrad("finial", BRASS_HI, BRASS)
    x0, y0, x1, y1 = rect("finial")
    h = y1 - y0
    for fv in (0.12, 0.30, 0.62, 0.80):
        yy = y0 + int(h * fv)
        D.rectangle([x0, yy - 4, x1, yy + 4], fill=BRASS + (255,))
        HD.rectangle([x0, yy - 4, x1, yy + 4], fill=180)
    speckle("finial", 300, [BRASS_HI, BRASS_LO], 1, 2, 70)


def paint_cat_face():
    x0, y0, x1, y1 = rect("cat_face")
    vgrad("cat_face", (152, 122, 208), FUR)
    w, h = x1 - x0, y1 - y0

    def P(u, v):
        return x0 + u * w, y0 + v * h

    # soft edge shading (smooth falloff toward sides/bottom of the rect)
    flush()
    arr = np.asarray(diffuse.crop((x0, y0, x1, y1)).convert("RGB")).astype(np.float32)
    uu = np.linspace(0, 1, w)[None, :]
    vv = np.linspace(0, 1, h)[:, None]
    edge = np.clip(1 - np.minimum(np.minimum(uu, 1 - uu) / 0.20, (1 - vv) / 0.22), 0, 1) ** 2
    top_edge = np.clip(1 - vv / 0.10, 0, 1) ** 2 * 0.5
    f = np.clip(edge * 0.55 + top_edge, 0, 0.65)[:, :, None]
    arr = arr * (1 - f) + np.array(FUR_SH, dtype=np.float32) * f
    diffuse.paste(Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA"), (x0, y0))
    # blush
    for uu in (0.375, 0.625):
        x, y = P(uu, 0.46)
        r = w * 0.055
        D.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=(242, 150, 190, 90))
    # open almond eyes: magenta-pink iris like the reference cat
    for uu in (0.425, 0.575):
        x, y = P(uu, 0.36)
        rw, rh = w * 0.056, h * 0.048
        D.ellipse([x - rw, y - rh, x + rw, y + rh], fill=(52, 34, 82, 255))
        D.ellipse([x - rw * 0.82, y - rh * 0.78, x + rw * 0.82, y + rh * 0.78],
                  fill=(216, 84, 152, 255))
        D.ellipse([x - rw * 0.34, y - rh * 0.52, x + rw * 0.34, y + rh * 0.52],
                  fill=(36, 18, 52, 255))
        D.ellipse([x - rw * 0.18, y - rh * 0.45, x + rw * 0.05, y - rh * 0.18],
                  fill=(255, 240, 248, 255))
        HD.ellipse([x - rw, y - rh, x + rw, y + rh], outline=190, width=3)
        # tiny lash tick at outer corner
        sgn = -1 if uu < 0.5 else 1
        D.line([x + sgn * rw * 0.95, y + rh * 0.3, x + sgn * rw * 1.28, y + rh * 0.05],
               fill=(52, 34, 82, 255), width=4)
    # nose: small rounded triangle
    x, y = P(0.5, 0.475)
    nw, nh = w * 0.028, h * 0.026
    D.polygon([(x - nw, y - nh * 0.4), (x + nw, y - nh * 0.4), (x, y + nh * 0.8)], fill=NOSE + (255,))
    D.polygon([(x - nw * 0.5, y - nh * 0.3), (x + nw * 0.3, y - nh * 0.3), (x, y + nh * 0.4)],
              fill=(232, 140, 165, 255))
    HD.polygon([(x - nw, y - nh * 0.4), (x + nw, y - nh * 0.4), (x, y + nh * 0.8)], fill=165)
    # mouth: gentle omega
    mx, my = P(0.5, 0.515)
    r = w * 0.030
    D.arc([mx - 2 * r, my - r * 0.8, mx, my + r * 0.9], 10, 170, fill=(58, 38, 92, 255), width=4)
    D.arc([mx, my - r * 0.8, mx + 2 * r, my + r * 0.9], 10, 170, fill=(58, 38, 92, 255), width=4)
    D.line([mx, my - r * 0.2, mx, my + r * 0.3], fill=(58, 38, 92, 255), width=4)
    # forehead tuft strokes
    tx, ty = P(0.5, 0.17)
    for dx, tilt in ((-14, -0.4), (0, 0.0), (14, 0.4)):
        D.line([tx + dx, ty + 12, tx + dx + tilt * 16, ty - 12], fill=FUR_SH + (200,), width=4)
    # whisker dots
    for sgn in (-1, 1):
        for i in range(3):
            x, y = P(0.5 + sgn * (0.10 + 0.018 * i), 0.47 + (i - 1) * 0.022)
            D.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(160, 130, 115, 140))
    speckle("cat_face", 500, [FUR_SH, (248, 242, 230)], 1, 2, 40)


def paint_ear():
    x0, y0, x1, y1 = rect("ear")
    vgrad("ear", FUR, FUR_SH)
    cx, cy = (x0 + x1) / 2, y0 + (y1 - y0) * 0.30
    # inner ear pink (upper-centre)
    D.pieslice([cx - 52, cy - 74, cx + 52, cy + 74], 180, 360, fill=PINK + (255,))
    D.pieslice([cx - 30, cy - 46, cx + 30, cy + 46], 180, 360, fill=(238, 175, 196, 255))
    D.rectangle([cx - 9, cy - 60, cx + 9, cy + 6], fill=(238, 175, 196, 255))
    HD.pieslice([cx - 52, cy - 74, cx + 52, cy + 74], 180, 360, fill=92)
    # rim shading
    D.arc([cx - 52, cy - 74, cx + 52, cy + 74], 180, 360, fill=FUR_SH + (200,), width=4)
    speckle("ear", 120, [FUR_SH], 1, 2, 50)


def paint_paw(name):
    x0, y0, x1, y1 = rect(name)
    vgrad(name, (152, 122, 208), FUR)
    w, h = x1 - x0, y1 - y0
    # toe lobe shading (three soft vertical lobes front-centre)
    for uu in (0.40, 0.50, 0.60):
        x = x0 + w * uu
        D.ellipse([x - 13, y0 + h * 0.30, x + 13, y0 + h * 0.70], fill=FUR_SH + (58,))
        D.ellipse([x - 8, y0 + h * 0.34, x + 8, y0 + h * 0.66], fill=FUR_SH + (44,))
        HD.line([x - 13, y0 + h * 0.32, x - 13, y0 + h * 0.68], fill=108, width=2)
        HD.line([x + 13, y0 + h * 0.32, x + 13, y0 + h * 0.68], fill=108, width=2)
    # pink pads row
    for uu in (0.41, 0.50, 0.59):
        x, y = x0 + w * uu, y0 + h * 0.56
        D.ellipse([x - 10, y - 13, x + 10, y + 13], fill=PINK + (235,))
        HD.ellipse([x - 10, y - 13, x + 10, y + 13], fill=100)
    speckle(name, 250, [FUR_SH, (248, 242, 230)], 1, 2, 40)


def paint_hook_band():
    # purple enamel cat body/tail with gold vine + pink blossom trail
    x0, y0, x1, y1 = rect("hook_band")
    vgrad("hook_band", (130, 98, 186), (86, 58, 136))
    w, h = x1 - x0, y1 - y0
    # brushed vertical streaks
    flush()
    arr = np.asarray(diffuse.crop((x0, y0, x1, y1)).convert("RGB")).astype(np.float32)
    raw = rng.normal(0, 1, w + 24)
    col = np.convolve(raw, np.ones(9) / 9, mode="valid")[:w]
    col = col * (11 / (np.std(col) + 1e-9))
    arr += col[None, :, None]
    # engraved dot rows
    diffuse.paste(Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA"), (x0, y0))
    for fv in (0.30, 0.55, 0.80):
        yy = y0 + int(h * fv)
        for x in range(x0 + 8, x1 - 8, 22):
            D.ellipse([x - 3, yy - 3, x + 3, yy + 3], fill=(212, 170, 70, 220))
            HD.ellipse([x - 3, yy - 3, x + 3, yy + 3], fill=110)
    # gold vine swirl winding down the enamel, with tiny pink blossoms
    prev = None
    for i in range(41):
        fx = i / 40
        xx = x0 + int(w * fx)
        yy = y0 + int(h * (0.5 + 0.30 * math.sin(fx * 5.2)))
        if prev is not None:
            D.line([prev[0], prev[1], xx, yy], fill=(216, 176, 74, 235), width=5)
            HD.line([prev[0], prev[1], xx, yy], fill=175, width=3)
        prev = (xx, yy)
        if i % 8 == 4:
            D.ellipse([xx - 13, yy - 13, xx + 13, yy + 13], fill=(232, 140, 176, 240))
            D.ellipse([xx - 6, yy - 6, xx + 6, yy + 6], fill=(246, 190, 210, 240))
            HD.ellipse([xx - 11, yy - 11, xx + 11, yy + 11], fill=180)
    speckle("hook_band", 160, [(150, 120, 205)], 2, 5, 30)


def paint_gold():
    x0, y0, x1, y1 = rect("gold")
    vgrad("gold", BRASS_HI, BRASS)
    h = y1 - y0
    for yy in range(y0 + h // 2, y1, 6):
        t = (yy - y0) / h
        c = tuple(int(BRASS[i] * (1 - t) + BRASS_LO[i] * t) for i in range(3))
        D.line([x0, yy, x1, yy], fill=c + (255,))
    # bright band
    D.rectangle([x0, y0 + int(h * 0.30), x1, y0 + int(h * 0.44)], fill=BRASS_HI + (120,))
    speckle("gold", 120, [BRASS_HI], 1, 2, 50)
    hrect("gold", 165)


def paint_leaf():
    x0, y0, x1, y1 = rect("leaf")
    vgrad("leaf", SAGE, SAGE_D)
    w, h = x1 - x0, y1 - y0
    cx = x0 + w // 2
    # centre vein (vertical, u along leaf length in our UV: u = length)
    D.line([x0 + 6, y0 + h // 2, x1 - 6, y0 + h // 2], fill=VEIN + (255,), width=7)
    HD.line([x0 + 6, y0 + h // 2, x1 - 6, y0 + h // 2], fill=185, width=5)
    for i in range(9):
        xx = x0 + int(w * (0.10 + 0.10 * i))
        for sgn in (-1, 1):
            D.line([xx, y0 + h // 2, xx + 26, y0 + h // 2 + sgn * int(h * 0.30)],
                   fill=VEIN + (170,), width=3)
            HD.line([xx, y0 + h // 2, xx + 26, y0 + h // 2 + sgn * int(h * 0.30)], fill=165, width=2)
    speckle("leaf", 200, [SAGE_D, (214, 178, 92)], 1, 3, 60)


def paint_gem_star():
    # faceted cabochon in "gems"
    x0, y0, x1, y1 = rect("gems")
    hrect("gems", 150)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    R = min(x1 - x0, y1 - y0) / 2 - 14
    poly = [(cx + R * math.cos(i * math.pi / 4 + 0.4), cy + R * math.sin(i * math.pi / 4 + 0.4)) for i in range(8)]
    D.polygon(poly, fill=GEM + (255,))
    for i in range(8):
        a, b = poly[i], poly[(i + 1) % 8]
        col = GEM_HI if i % 2 == 0 else GEM_LO
        D.polygon([(cx, cy), a, b], fill=col + (235,))
        D.line([(cx, cy), a], fill=(224, 200, 245, 180), width=2)
    D.ellipse([cx - R * 0.30, cy - R * 0.42, cx - R * 0.05, cy - R * 0.18], fill=(235, 225, 250, 150))
    HD.polygon(poly, fill=175)
    # star gem
    x0, y0, x1, y1 = rect("star_gem")
    hrect("star_gem", 120)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    R = min(x1 - x0, y1 - y0) / 2 - 12
    star = []
    for k in range(10):
        a = math.pi * k / 5 - math.pi / 2
        r = R if k % 2 == 0 else R * 0.45
        star.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    D.polygon(star, outline=(70, 38, 95, 255), width=4)
    for i in range(10):
        col = GEM_HI if i % 2 == 0 else GEM
        D.polygon([(cx, cy), star[i], star[(i + 1) % 10]], fill=col + (240,))
    D.polygon(star, outline=(70, 38, 95, 255), width=4)
    HD.polygon(star, fill=190)
    for i in range(10):
        HD.line([(cx, cy), star[i]], fill=120, width=2)


# ------------------------------------------------------------------ spec
SPEC = {
    "canopy_disc": (0, 228, 255), "outer_lace": (0, 232, 255), "upper_lace": (0, 232, 255),
    "bow_loop_l": (0, 190, 255), "bow_loop_r": (0, 190, 255),
    "ribbon_a": (0, 195, 255), "ribbon_b": (0, 195, 255),
    "shaft": (235, 70, 255), "finial": (240, 60, 255),
    "cat_face": (0, 238, 255), "ear": (0, 230, 255),
    "paw_l": (0, 232, 255), "paw_r": (0, 232, 255),
    "hook_band": (0, 105, 255), "collar": (0, 200, 255),
    "gold": (245, 55, 255), "leaf": (170, 145, 255),
    "gems": (0, 60, 255), "star_gem": (0, 50, 255),
}
for i in range(9):
    SPEC[f"rose_{i}"] = (0, 208, 255)
for i in range(3):
    SPEC[f"rose_h{i}"] = (0, 208, 255)


def build_specular():
    arr = np.zeros((TEX, TEX, 4), dtype=np.uint8)
    arr[:, :, :] = (0, 230, 255, 255)
    for name, (r, g, b) in SPEC.items():
        x0, y0, x1, y1 = rect(name)
        arr[y0:y1, x0:x1, 0] = r
        arr[y0:y1, x0:x1, 1] = g
        arr[y0:y1, x0:x1, 2] = b
    # shaft brass collar zone -> polished metal
    x0, y0, x1, y1 = rect("shaft")
    h = y1 - y0
    cy0 = y0 + int(h * 0.408)
    cy1 = y0 + int(h * 0.462)
    arr[cy0:cy1, x0:x1, 0] = 240
    arr[cy0:cy1, x0:x1, 1] = 70
    arr[cy0:cy1, x0:x1, 2] = 255
    # finial gold bands
    fx0, fy0, fx1, fy1 = rect("finial")
    fh = fy1 - fy0
    for fv in (0.12, 0.30, 0.62, 0.80):
        yy = fy0 + int(fh * fv)
        arr[yy - 4:yy + 5, fx0:fx1, 0] = 230
        arr[yy - 4:yy + 5, fx0:fx1, 1] = 75
        arr[yy - 4:yy + 5, fx0:fx1, 2] = 255
    return Image.fromarray(arr, "RGBA")


def build_normal(strength=5.0):
    himg = height_img.filter(ImageFilter.GaussianBlur(0.8))
    H = np.asarray(himg).astype(np.float32) / 255.0
    # fabric weave on cloth islands
    xs = np.arange(TEX)[None, :]
    ys = np.arange(TEX)[:, None]
    weave = 0.05 * np.sin(xs * np.pi / 2) * np.sin(ys * np.pi / 2)
    fabric = np.zeros((TEX, TEX), dtype=bool)
    for name in ("canopy_disc", "outer_lace", "upper_lace", "bow_loop_l", "bow_loop_r",
                 "ribbon_a", "ribbon_b", "collar"):
        x0, y0, x1, y1 = rect(name)
        fabric[y0:y1, x0:x1] = True
    H = H + weave * fabric
    gy, gx = np.gradient(H)
    nx = -gx * strength
    ny = gy * strength  # image-down = +V direction
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
    rgb = ((n * 0.5 + 0.5) * 255).astype(np.uint8)
    out = np.dstack([rgb, np.full((TEX, TEX), 255, dtype=np.uint8)])
    return Image.fromarray(out, "RGBA"), Image.fromarray((np.clip(H, 0, 1) * 255).astype(np.uint8), "L")


def check_atlas():
    items = sorted(G.ATLAS.items())
    for i in range(len(items)):
        n1, (ax0, ay0, ax1, ay1) = items[i]
        assert 0 <= ax0 < ax1 <= TEX and 0 <= ay0 < ay1 <= TEX, n1
        for j in range(i + 1, len(items)):
            n2, (bx0, by0, bx1, by1) = items[j]
            overlap = ax0 < bx1 and bx0 < ax1 and ay0 < by1 and by0 < ay1
            assert not overlap, f"atlas overlap: {n1} vs {n2}"
    print(f"atlas OK: {len(items)} islands, pairwise disjoint")


def main():
    check_atlas()
    paint_canopy()
    paint_lace("outer_lace")
    paint_lace("upper_lace", fans=True)
    paint_satin("bow_loop_l")
    paint_satin("bow_loop_r")
    paint_satin("ribbon_a", base_top=(212, 196, 240), base_bot=(176, 154, 222))
    paint_satin("ribbon_b", base_top=(212, 196, 240), base_bot=(176, 154, 222))
    paint_satin("collar")
    paint_shaft()
    paint_finial()
    paint_cat_face()
    paint_ear()
    paint_paw("paw_l")
    paint_paw("paw_r")
    paint_hook_band()
    paint_gold()
    paint_leaf()
    paint_gem_star()
    paint_rose("rose_0", 0, hero=True)
    for i in range(1, 9):
        paint_rose(f"rose_{i}", i)
    for i in range(3):
        paint_rose(f"rose_h{i}", 20 + i)

    flush()
    spec = build_specular()
    normal, height_vis = build_normal()

    os.makedirs(OUT, exist_ok=True)
    diffuse.save(os.path.join(OUT, "ado_parasol_09_diffuse.png"))
    normal.save(os.path.join(OUT, "ado_parasol_09_normal.png"))
    spec.save(os.path.join(OUT, "ado_parasol_09_specular.png"))
    height_vis.save(os.path.join(OUT, "height_debug.png"))
    # contact sheet for inspection
    sheet = Image.new("RGBA", (TEX, 512))
    for i, im in enumerate((diffuse, normal, spec)):
        sheet.paste(im.resize((682, 512)), (i * 682, 0))
    sheet.convert("RGB").save(os.path.join(OUT, "atlas_contact_sheet.jpg"), quality=88)

    for name, im, dxgi in (("ado_parasol_09_diffuse", diffuse, 72),
                           ("ado_parasol_09_normal", normal, 71),
                           ("ado_parasol_09_specular", spec, 71)):
        data, levels, _ = bc.mip_chain_bc1(im.convert("RGB"))
        dds = bc.write_dds(data, TEX, TEX, levels, dxgi)
        with open(os.path.join(OUT, name + ".dds"), "wb") as f:
            f.write(dds)
        print(name, "levels", levels, "dds bytes", len(dds))
    print("painted atlas ->", OUT)


if __name__ == "__main__":
    main()
