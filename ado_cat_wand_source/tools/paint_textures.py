#!/usr/bin/env python3
"""Paint the 2048x2048 texture atlas for ado_cat_wand_01 (kawaii cat wand).

Reuses the parasol 31-island atlas layout (tools/parasol_geom.py ATLAS)
with a fresh painting: soft-pink cat face with big glossy eyes, pink
satin bow/ribbons, candy-striped stick, white wing feathers, pale-gold
bell/gems/star/paw. Unused islands get a soft pink fill.

Outputs (source/textures/): ado_cat_wand_01_diffuse/normal/specular
.png + .dds (BC1, 10 mips) and height_debug.png.

Specular packing (RDR2 `standard`, verified on the parasol props):
R = metallic, G = roughness, B = ambient occlusion (255 on EVERY island).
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
rng = np.random.default_rng(777)

PINK_TOP = (252, 226, 240)
PINK_MID = (248, 199, 226)
PINK_DEEP = (240, 165, 205)
PINK_LINE = (205, 105, 160)
CREAM = (255, 248, 240)
GOLD_TOP = (250, 222, 158)
GOLD = (238, 198, 118)
GOLD_DEEP = (205, 162, 84)
WING_A = (252, 252, 255)
WING_B = (232, 238, 250)
BG = (250, 230, 242)

diffuse = Image.new("RGBA", (TEX, TEX), BG + (255,))
overlay = Image.new("RGBA", (TEX, TEX), (0, 0, 0, 0))
D = ImageDraw.Draw(overlay)
height_img = Image.new("L", (TEX, TEX), 128)
HD = ImageDraw.Draw(height_img)


def flush():
    diffuse.alpha_composite(overlay)
    overlay.paste(Image.new("RGBA", (TEX, TEX), (0, 0, 0, 0)), (0, 0))


def rect(name):
    return G.ATLAS[name]


def vgrad(name, top, bottom):
    flush()
    x0, y0, x1, y1 = rect(name)
    arr = np.zeros((y1 - y0, x1 - x0, 3), dtype=np.float32)
    t = np.linspace(0, 1, y1 - y0)[:, None, None]
    arr[:] = (np.array(top, dtype=np.float32) * (1 - t) + np.array(bottom, dtype=np.float32) * t)
    diffuse.paste(Image.fromarray(arr.astype(np.uint8), "RGB").convert("RGBA"), (x0, y0))


def speckle(name, n, colors, rmin=1, rmax=3, alpha=60):
    x0, y0, x1, y1 = rect(name)
    for _ in range(n):
        x = rng.integers(x0, x1); y = rng.integers(y0, y1)
        r = rng.integers(rmin, rmax + 1)
        c = colors[rng.integers(len(colors))]
        D.ellipse([x - r, y - r, x + r, y + r], fill=c + (alpha,))


def hrect(name, val=128):
    x0, y0, x1, y1 = rect(name)
    HD.rectangle([x0, y0, x1 - 1, y1 - 1], fill=val)


# ------------------------------------------------------------------- face
def paint_face():
    x0, y0, x1, y1 = rect("cat_face")
    vgrad("cat_face", PINK_TOP, (250, 212, 234))
    w, h = x1 - x0, y1 - y0

    def P(u, v):
        return x0 + u * w, y0 + v * h

    # white forehead blaze + muzzle patch
    x, y = P(0.5, 0.30)
    D.ellipse([x - w * 0.11, y - h * 0.15, x + w * 0.11, y + h * 0.15], fill=(255, 252, 253, 130))
    x, y = P(0.5, 0.58)
    D.ellipse([x - w * 0.25, y - h * 0.18, x + w * 0.25, y + h * 0.18], fill=(255, 250, 252, 240))
    HD.ellipse([x - w * 0.25, y - h * 0.18, x + w * 0.25, y + h * 0.18], fill=150)
    # big glossy oval eyes
    for uu in (0.415, 0.585):
        x, y = P(uu, 0.45)
        rw, rh = w * 0.058, h * 0.074
        D.ellipse([x - rw, y - rh, x + rw, y + rh], fill=(58, 36, 58, 255))
        HD.ellipse([x - rw, y - rh, x + rw, y + rh], fill=95)
        # pale-blue reflection along the bottom of the eye
        D.ellipse([x - rw * 0.62, y + rh * 0.18, x + rw * 0.62, y + rh * 0.85],
                  fill=(170, 208, 235, 235))
        # deep iris upper half
        D.ellipse([x - rw * 0.78, y - rh * 0.92, x + rw * 0.78, y + rh * 0.30],
                  fill=(92, 52, 92, 200))
        # highlights: big dot upper-left, small dot lower-right
        D.ellipse([x - rw * 0.52, y - rh * 0.62, x - rw * 0.10, y - rh * 0.20],
                  fill=(255, 255, 255, 255))
        D.ellipse([x + rw * 0.28, y + rh * 0.38, x + rw * 0.52, y + rh * 0.62],
                  fill=(255, 255, 255, 230))
        # tiny outer lash flick
        sgn = -1 if uu < 0.5 else 1
        D.line([x + sgn * rw * 0.9, y - rh * 0.75, x + sgn * rw * 1.25, y - rh * 0.95],
               fill=(58, 36, 58, 255), width=4)
    # tiny pink nose (rounded triangle)
    x, y = P(0.5, 0.535)
    nw, nh = w * 0.022, h * 0.018
    D.polygon([(x - nw, y - nh * 0.5), (x + nw, y - nh * 0.5), (x, y + nh * 0.9)],
              fill=(242, 122, 168, 255))
    HD.polygon([(x - nw, y - nh * 0.5), (x + nw, y - nh * 0.5), (x, y + nh * 0.9)], fill=165)
    # ω mouth
    mx, my = P(0.5, 0.575)
    r = w * 0.024
    D.arc([mx - 2 * r, my - r * 0.7, mx, my + r * 0.9], 15, 165, fill=(168, 82, 122, 255), width=4)
    D.arc([mx, my - r * 0.7, mx + 2 * r, my + r * 0.9], 15, 165, fill=(168, 82, 122, 255), width=4)
    # blush: three short diagonal strokes per cheek
    for uu in (0.325, 0.675):
        x, y = P(uu, 0.565)
        for i in range(3):
            dy = (i - 1) * h * 0.028
            D.line([x - w * 0.030, y + dy - h * 0.012, x + w * 0.018, y + dy + h * 0.018],
                   fill=(244, 148, 184, 210), width=5)
    # whiskers
    for sgn in (-1, 1):
        x0w, yw = P(0.5 + sgn * 0.13, 0.56)
        for dv in (-0.045, 0.005, 0.055):
            ex = x0w + sgn * w * 0.17
            ey = yw + dv * h
            D.line([x0w, yw, ex, ey], fill=(168, 110, 140, 170), width=2)
    # forehead stripes
    for du in (-0.045, 0.0, 0.045):
        x, y = P(0.5 + du, 0.155)
        D.line([x, y, x + du * w * 0.4, y + h * 0.055], fill=(232, 150, 190, 170), width=4)
    speckle("cat_face", 260, [(255, 255, 255)], 1, 2, 36)


def paint_ear():
    x0, y0, x1, y1 = rect("ear")
    vgrad("ear", (252, 214, 232), (246, 192, 222))
    w, h = x1 - x0, y1 - y0
    cx, cy = x0 + w * 0.5, y0 + h * 0.30
    # inner ear: smaller white fluffy patch with zig-zag lower edge
    D.pieslice([cx - w * 0.21, cy - h * 0.24, cx + w * 0.21, cy + h * 0.24], 180, 360,
               fill=(255, 252, 253, 255))
    HD.pieslice([cx - w * 0.21, cy - h * 0.24, cx + w * 0.21, cy + h * 0.24], 180, 360, fill=95)
    for i in range(5):
        tx = cx - w * 0.16 + i * w * 0.08
        D.polygon([(tx - 8, cy + h * 0.03), (tx + 8, cy + h * 0.03), (tx, cy + h * 0.13)],
                  fill=(255, 252, 253, 255))
    D.arc([cx - w * 0.21, cy - h * 0.24, cx + w * 0.21, cy + h * 0.24], 180, 360,
          fill=(232, 150, 190, 220), width=3)
    speckle("ear", 120, [(255, 255, 255)], 1, 2, 40)


# ------------------------------------------------------------------- satin
def paint_satin(name, top=(250, 196, 226), bottom=(242, 168, 212)):
    x0, y0, x1, y1 = rect(name)
    vgrad(name, top, bottom)
    w, h = x1 - x0, y1 - y0
    flush()
    arr = np.asarray(diffuse.crop((x0, y0, x1, y1)).convert("RGB")).astype(np.float32)
    u = np.linspace(0, 1, w)[None, :]
    sheen = (20 * np.sin(u * np.pi) ** 1.5)[:, :, None] * np.ones((h, w, 1))
    arr = np.clip(arr + sheen, 0, 255).astype(np.uint8)
    diffuse.paste(Image.fromarray(arr, "RGB").convert("RGBA"), (x0, y0))
    # stitched edges along the length (u near 0/1 -> island x edges)
    for fx in (0.07, 0.93):
        xx = x0 + int(w * fx)
        yy = y0 + 8
        while yy < y1 - 12:
            D.line([xx, yy, xx, yy + 10], fill=(255, 240, 248, 230), width=3)
            HD.line([xx, yy, xx, yy + 10], fill=185, width=2)
            yy += 20
    # soft polka dots like the reference bow
    for gy in range(y0 + 40, y1 - 20, 92):
        for gx in range(x0 + 40, x1 - 20, 92):
            D.ellipse([gx - 7, gy - 7, gx + 7, gy + 7], fill=(255, 244, 250, 160))


# ------------------------------------------------------------------- wings
def paint_wing():
    # leaf island: u (image x) runs root->tip, v (image y) across the feather
    x0, y0, x1, y1 = rect("leaf")
    vgrad("leaf", WING_A, WING_B)
    w, h = x1 - x0, y1 - y0
    mid = y0 + h // 2
    # central rachis along the length
    D.line([x0 + 4, mid, x1 - 4, mid], fill=(214, 220, 240, 255), width=7)
    HD.line([x0 + 4, mid, x1 - 4, mid], fill=185, width=5)
    # barb strokes sweeping from rachis to both edges toward the tip
    for i in range(11):
        fx = 0.06 + 0.09 * i
        xx = x0 + int(w * fx)
        for sgn in (-1, 1):
            ey = mid + sgn * int(h * 0.46)
            ex = xx + int(w * 0.16)
            D.line([xx, mid, ex, ey], fill=(235, 240, 250, 200), width=3)
            HD.line([xx, mid, ex, ey], fill=158, width=2)
    speckle("leaf", 140, [(255, 255, 255)], 1, 2, 50)


# ------------------------------------------------------------------- stick
def paint_shaft():
    x0, y0, x1, y1 = rect("shaft")
    w, h = x1 - x0, y1 - y0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    phase = xx / w * 2.0 + yy / h * 9.0     # ~45deg candy diagonal, seamless wrap
    band = (np.floor(phase) % 2).astype(np.float32)
    # soft stripe edges
    frac = phase - np.floor(phase)
    edge = np.clip(np.minimum(frac, 1 - frac) / 0.18, 0, 1)
    pink = np.array((248, 174, 205), dtype=np.float32)
    white = np.array((253, 248, 252), dtype=np.float32)
    base = white[None, None, :] * (1 - band[:, :, None]) + pink[None, None, :] * band[:, :, None]
    mix = (0.35 + 0.65 * edge)[:, :, None]
    base = base * mix + white[None, None, :] * (1 - mix) * 0.4
    diffuse.paste(Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB").convert("RGBA"), (x0, y0))
    hh = 128 + (band - 0.5) * 14
    height_img.paste(Image.fromarray(np.clip(hh, 0, 255).astype(np.uint8), "L"), (x0, y0))


# ------------------------------------------------------------------- golds
def paint_gold():
    x0, y0, x1, y1 = rect("gold")
    vgrad("gold", GOLD_TOP, GOLD)
    h = y1 - y0
    D.rectangle([x0, y0 + int(h * 0.28), x1, y0 + int(h * 0.44)], fill=(252, 234, 186, 160))
    speckle("gold", 120, [(255, 240, 200)], 1, 2, 50)
    hrect("gold", 165)


def paint_finial():
    # bell end: pale gold with banding and one dark slit stripe
    vgrad("finial", GOLD_TOP, GOLD_DEEP)
    x0, y0, x1, y1 = rect("finial")
    w, h = x1 - x0, y1 - y0
    for fv in (0.18, 0.42, 0.80):
        yy = y0 + int(h * fv)
        D.rectangle([x0, yy - 3, x1, yy + 3], fill=(255, 238, 196, 220))
        HD.rectangle([x0, yy - 3, x1, yy + 3], fill=185)
    sx = x0 + int(w * 0.30)
    D.rectangle([sx - 5, y0 + int(h * 0.55), sx + 5, y1], fill=(120, 92, 48, 255))
    HD.rectangle([sx - 5, y0 + int(h * 0.55), sx + 5, y1], fill=105)
    speckle("finial", 200, [(255, 240, 200)], 1, 2, 50)


def paint_gem():
    x0, y0, x1, y1 = rect("gems")
    hrect("gems", 150)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    R = min(x1 - x0, y1 - y0) / 2 - 14
    poly = [(cx + R * math.cos(i * math.pi / 4 + 0.4), cy + R * math.sin(i * math.pi / 4 + 0.4)) for i in range(8)]
    D.polygon(poly, fill=GOLD + (255,))
    for i in range(8):
        a, b = poly[i], poly[(i + 1) % 8]
        col = (252, 230, 180) if i % 2 == 0 else (215, 175, 100)
        D.polygon([(cx, cy), a, b], fill=col + (240,))
        D.line([(cx, cy), a], fill=(255, 244, 210, 200), width=2)
    D.ellipse([cx - R * 0.32, cy - R * 0.44, cx - R * 0.06, cy - R * 0.16], fill=(255, 250, 232, 170))
    HD.polygon(poly, fill=175)


def paint_star():
    x0, y0, x1, y1 = rect("star_gem")
    hrect("star_gem", 120)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    R = min(x1 - x0, y1 - y0) / 2 - 12
    star = []
    for k in range(10):
        a = math.pi * k / 5 - math.pi / 2
        r = R if k % 2 == 0 else R * 0.48
        star.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    for i in range(10):
        col = (252, 230, 180) if i % 2 == 0 else GOLD
        D.polygon([(cx, cy), star[i], star[(i + 1) % 10]], fill=col + (245,))
    D.polygon(star, outline=(150, 112, 52, 255), width=4)
    HD.polygon(star, fill=190)


def paint_paw(name):
    x0, y0, x1, y1 = rect(name)
    vgrad(name, GOLD_TOP, GOLD)
    w, h = x1 - x0, y1 - y0
    # cream toe-bean row across the front-centre
    for uu in (0.38, 0.50, 0.62):
        x, y = x0 + w * uu, y0 + h * 0.52
        D.ellipse([x - w * 0.045, y - h * 0.055, x + w * 0.045, y + h * 0.055], fill=(255, 246, 230, 255))
        HD.ellipse([x - w * 0.045, y - h * 0.055, x + w * 0.045, y + h * 0.055], fill=105)
    x, y = x0 + w * 0.5, y0 + h * 0.70
    D.ellipse([x - w * 0.09, y - h * 0.07, x + w * 0.09, y + h * 0.07], fill=(255, 246, 230, 255))
    HD.ellipse([x - w * 0.09, y - h * 0.07, x + w * 0.09, y + h * 0.07], fill=105)
    speckle(name, 120, [(255, 240, 200)], 1, 2, 40)


# ------------------------------------------------------------------- spec
SPEC_DEFAULT = (0, 215, 255)
SPEC = {
    "bow_loop_l": (0, 185, 255), "bow_loop_r": (0, 185, 255),
    "ribbon_a": (0, 190, 255), "ribbon_b": (0, 190, 255),
    "collar": (0, 185, 255), "cat_face": (0, 238, 255), "ear": (0, 232, 255),
    "paw_l": (205, 120, 255), "paw_r": (205, 120, 255),
    "shaft": (0, 120, 255), "gold": (235, 65, 255), "finial": (235, 65, 255),
    "gems": (185, 95, 255), "star_gem": (235, 65, 255), "leaf": (0, 240, 255),
    "hook_band": (235, 65, 255),
}


def build_specular():
    arr = np.zeros((TEX, TEX, 4), dtype=np.uint8)
    arr[:, :, :] = SPEC_DEFAULT + (255,)
    for name in G.ATLAS:
        r, g, b = SPEC.get(name, SPEC_DEFAULT)
        x0, y0, x1, y1 = rect(name)
        arr[y0:y1, x0:x1, 0] = r
        arr[y0:y1, x0:x1, 1] = g
        arr[y0:y1, x0:x1, 2] = b
    return Image.fromarray(arr, "RGBA")


def build_normal(strength=5.0):
    himg = height_img.filter(ImageFilter.GaussianBlur(0.8))
    H = np.asarray(himg).astype(np.float32) / 255.0
    gy, gx = np.gradient(H)
    nx = -gx * strength
    ny = gy * strength
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
    rgb = ((n * 0.5 + 0.5) * 255).astype(np.uint8)
    out = np.dstack([rgb, np.full((TEX, TEX), 255, dtype=np.uint8)])
    return Image.fromarray(out, "RGBA"), Image.fromarray((np.clip(H, 0, 1) * 255).astype(np.uint8), "L")


def main():
    paint_face()
    paint_ear()
    paint_satin("bow_loop_l")
    paint_satin("bow_loop_r")
    paint_satin("ribbon_a", top=(250, 190, 222), bottom=(244, 164, 210))
    paint_satin("ribbon_b", top=(250, 190, 222), bottom=(244, 164, 210))
    paint_satin("collar")
    paint_wing()
    paint_shaft()
    paint_gold()
    paint_finial()
    paint_gem()
    paint_star()
    paint_paw("paw_l")
    paint_paw("paw_r")
    flush()
    spec = build_specular()
    normal, height_vis = build_normal()

    os.makedirs(OUT, exist_ok=True)
    diffuse.convert("RGB").save(os.path.join(OUT, "ado_cat_wand_01_diffuse.png"))
    normal.save(os.path.join(OUT, "ado_cat_wand_01_normal.png"))
    spec.save(os.path.join(OUT, "ado_cat_wand_01_specular.png"))
    height_vis.save(os.path.join(OUT, "height_debug.png"))
    sheet = Image.new("RGBA", (TEX, 512))
    for i, im in enumerate((diffuse, normal, spec)):
        sheet.paste(im.resize((682, 512)), (i * 682, 0))
    sheet.convert("RGB").save(os.path.join(OUT, "atlas_contact_sheet.jpg"), quality=88)

    for name, im, dxgi in (("ado_cat_wand_01_diffuse", diffuse, 72),
                           ("ado_cat_wand_01_normal", normal, 71),
                           ("ado_cat_wand_01_specular", spec, 71)):
        data, levels, _ = bc.mip_chain_bc1(im.convert("RGB"))
        dds = bc.write_dds(data, TEX, TEX, levels, dxgi)
        with open(os.path.join(OUT, name + ".dds"), "wb") as f:
            f.write(dds)
        print(name, "levels", levels, "dds bytes", len(dds))
    print("painted atlas ->", OUT)


if __name__ == "__main__":
    main()
