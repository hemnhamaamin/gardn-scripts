#!/usr/bin/env python3
"""Generate the 12 ADO cat coat albedo textures (head atlas, 512x512).

Method (documented, reproducible):
- The vanilla `a_c_cat_01` head albedo atlas (from the owner's own exported
  files in mycat/) is used ONLY as (a) the UV island mask and (b) a soft
  luminance guide to locate naturally pale zones (belly / muzzle / chin).
  No vanilla fur pattern is shipped: every coat colour, blotch, stripe,
  rosette and bib below is painted procedurally in this script.
- Fur grain is synthetic streak noise. Short coats get a fine grain;
  fluffy coats get longer, stronger streaks and lightened island edges.
  The real short/fluffy volume difference in game comes from the two
  different head drawables (see meta/a_c_cat_01.ymt.xml notes), not from
  scaling textures.
- Region coordinates are fractions of the 512 atlas, estimated from the
  decoded vanilla atlas. They are recorded in coats/regions.json so the
  owner can tune them after the first live look (PENDING LIVE).

Run: python3 build_coats.py   (from ado_cat_pack_2_source/tools/)
Reads:  ../../mycat/3/..._ab.dds  (owner's export, not shipped)
Writes: ../coats/ado2_<key>_head_ab.png  and ../coats/regions.json
"""
import json
import os
import struct
import sys

import numpy as np
import texture2ddecoder
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "..", "mycat", "3",
                   "a_c_cat_01_merge+hi", "a_c_cat_01_head_000_c0_000_ab.dds")
OUT = os.path.join(HERE, "..", "coats")
S = 512


def hex2rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=float) / 255.0


COATS = [
    # key, base, second, accent/pattern, nose, pattern kind
    ("salt_short",     "#8C8985", "#222226", "#F0EEE4", "#2A2A2E", "salt"),
    ("salt_fluffy",    "#8C8985", "#222226", "#F0EEE4", "#2A2A2E", "salt"),
    ("bengal_short",   "#C88A44", "#E8BB79", "#39251E", "#7A4636", "bengal"),
    ("bengal_fluffy",  "#C88A44", "#E8BB79", "#39251E", "#7A4636", "bengal"),
    ("cinnamon_short", "#9F4B32", "#F2EADD", "#673123", "#8A5A4C", "cinnamon"),
    ("cinnamon_fluffy", "#9F4B32", "#F2EADD", "#673123", "#8A5A4C", "cinnamon"),
    ("ghost_short",    "#232125", "#403A3C", "#16161A", "#232125", "ghost"),
    ("ghost_fluffy",   "#232125", "#403A3C", "#16161A", "#232125", "ghost"),
    ("calico_short",   "#E5DFD1", "#A0A1A0", "#D7B084", "#C98A8A", "calico"),
    ("calico_fluffy",  "#E5DFD1", "#A0A1A0", "#D7B084", "#C98A8A", "calico"),
    ("tuxedo_short",   "#1C1D22", "#F1ECE2", "#39383A", "#7A5550", "tuxedo"),
    ("tuxedo_fluffy",  "#1C1D22", "#F1ECE2", "#39383A", "#7A5550", "tuxedo"),
]

# Atlas regions (fractions, x0,y0,x1,y1), estimated from the decoded atlas.
REGIONS = {
    "body_island":  [0.00, 0.00, 1.00, 0.50],
    "legs_island_a": [0.03, 0.50, 0.45, 1.00],
    "legs_island_b": [0.33, 0.54, 0.76, 1.00],
    "head_island":  [0.55, 0.48, 1.00, 0.94],
    "tail_strip":   [0.00, 0.42, 0.10, 1.00],
    "paw_pad_l":    [0.175, 0.285, 0.265, 0.375],
    "paw_pad_r":    [0.775, 0.235, 0.865, 0.325],
    "nose":         [0.965, 0.625, 1.000, 0.675],
    "eye_socket":   [0.865, 0.580, 0.915, 0.630],
}


def decode_ab(path):
    d = open(path, "rb").read()
    h, w = struct.unpack_from("<II", d, 12)
    fc = d[84:88]
    off = 148 if fc == b"DX10" else 128
    fmt = struct.unpack_from("<I", d, 128)[0] if fc == b"DX10" else None
    if fc == b"DXT1" or fmt in (71, 72):
        raw = texture2ddecoder.decode_bc1(d[off:], w, h)
    elif fc == b"DXT5" or fmt in (77, 78):
        raw = texture2ddecoder.decode_bc3(d[off:], w, h)
    else:
        raise ValueError(f"unsupported DDS format {fmt} {fc}")
    im = Image.frombytes("RGBA", (w, h), raw)
    r, g, b, a = im.split()   # decoder returns BGRA order for these files
    return Image.merge("RGBA", (b, g, r, a)).convert("RGB")


def zone(shape, rect):
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    x0, y0, x1, y1 = [int(v * S) for v in rect]
    return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)


def soft(mask, blur=3):
    im = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im).astype(float) / 255.0


def noise(seed, grid=24):
    rng = np.random.default_rng(seed)
    small = rng.random((grid, grid)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC)
    a = np.asarray(im).astype(float) / 255.0
    return (a - a.min()) / max(1e-6, a.max() - a.min())


def streaks(seed, long_streaks):
    rng = np.random.default_rng(seed)
    gh = 28 if long_streaks else 90
    small = rng.random((gh, S)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC)
    return np.asarray(im).astype(float) / 255.0


def ellipse(shape, cx, cy, rx, ry, rot=0.0):
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    x = (xx / S - cx) * np.cos(rot) + (yy / S - cy) * np.sin(rot)
    y = -(xx / S - cx) * np.sin(rot) + (yy / S - cy) * np.cos(rot)
    return (x / rx) ** 2 + (y / ry) ** 2 < 1.0


def lerp_to(img, rgb, mask_soft):
    m = mask_soft[..., None]
    return img * (1 - m) + np.array(rgb, dtype=float)[None, None, :] * m


def paint(kind, base, second, accent, nose, mask, lum, white_zone, fluffy, seed):
    img = np.zeros((S, S, 3))
    body = zone(mask.shape, REGIONS["body_island"]) & mask
    legsa = zone(mask.shape, REGIONS["legs_island_a"]) & mask
    legsb = zone(mask.shape, REGIONS["legs_island_b"]) & mask
    head = zone(mask.shape, REGIONS["head_island"]) & mask
    tail = zone(mask.shape, REGIONS["tail_strip"]) & mask
    legs = (legsa | legsb) & ~head & ~tail

    img[:] = hex2rgb(base)
    n1 = noise(seed, 20)
    n2 = noise(seed + 7, 36)

    if kind == "salt":
        # dark broken marble on a mid-grey ground; white channels across the body
        img = lerp_to(img, hex2rgb(second), soft(mask & body, 2))
        img = lerp_to(img, hex2rgb(base), soft(mask & (n1 > 0.62) & body, 4) * 0.95)
        img = lerp_to(img, hex2rgb("#F0EEE4"), soft(mask & (n1 > 0.82) & body, 3))
        img = lerp_to(img, hex2rgb(second), soft(mask & (n2 > 0.68) & (legs), 3) * 0.8)
        # pale legs with dark breaks above the paws; head: white crown patch, dark islands
        img = lerp_to(img, hex2rgb("#F0EEE4"), soft(white_zone & (legs | body), 3) * 0.9)
        crown = ellipse(mask.shape, 0.74, 0.62, 0.11, 0.10)
        img = lerp_to(img, hex2rgb("#F0EEE4"), soft(mask & crown, 3))
        img = lerp_to(img, hex2rgb(second), soft(mask & crown & (n2 > 0.55), 3))
        # mottled tail: interrupted bands
        band = ((np.arange(S)[:, None] // 38) % 2 == 0) & tail
        img = lerp_to(img, hex2rgb(second), soft(band & (n2 > 0.35), 2))
        img = lerp_to(img, hex2rgb("#F0EEE4"), soft(tail & (n2 > 0.72), 2))

    elif kind == "bengal":
        # pale belly on the underside of the body island
        belly = body & (np.mgrid[0:S, 0:S][0] > 0.40 * S)
        img = lerp_to(img, hex2rgb(second), soft(belly, 6) * 0.85)
        # open rosettes: dark broken rings on the flanks
        rng = np.random.default_rng(seed + 31)
        ros = np.zeros(mask.shape, dtype=float)
        for _ in range(46):
            cx, cy = rng.uniform(0.06, 0.94), rng.uniform(0.05, 0.36)
            if abs(cx - 0.5) < 0.05 and cy < 0.12:      # keep spine clearer
                continue
            rx, ry = rng.uniform(0.025, 0.05), rng.uniform(0.02, 0.04)
            ring = ellipse(mask.shape, cx, cy, rx, ry) & ~ellipse(mask.shape, cx, cy, rx * 0.68, ry * 0.68)
            ros = np.maximum(ros, ring.astype(float) * rng.uniform(0.7, 1.0))
        broken = ros * (n2 > 0.45)                           # break rings into crescents
        img = lerp_to(img, hex2rgb("#8A5A33"), soft(mask & (ros > 0.2), 5) * 0.5)
        img = lerp_to(img, hex2rgb(accent), soft(mask & (broken > 0.25), 2) * 0.9)
        # spine stripes, leg bars, tail rings
        img = lerp_to(img, hex2rgb(accent), soft(mask & body & (n2 > 0.78) & (np.mgrid[0:S, 0:S][0] < 0.14 * S), 2) * 0.8)
        bars = ((np.arange(S)[:, None] // 26) % 2 == 0) & legs & (n1 > 0.45)
        img = lerp_to(img, hex2rgb(accent), soft(bars, 2) * 0.85)
        tbars = ((np.arange(S)[:, None] // 30) % 2 == 0) & tail
        img = lerp_to(img, hex2rgb(accent), soft(tbars, 2) * 0.9)
        # head: cheek stripes + forehead lines (thin dark strokes via thresholded slanted noise)
        yy, xx = np.mgrid[0:S, 0:S]
        cheek = head & (n2 > 0.86) & (xx > 0.80 * S)
        img = lerp_to(img, hex2rgb(accent), soft(cheek, 1) * 0.85)
        fore = head & (yy < 0.62 * S) & (n1 > 0.88)
        img = lerp_to(img, hex2rgb(accent), soft(fore, 1) * 0.7)
        img = lerp_to(img, hex2rgb(second), soft(white_zone & head & (xx > 0.88 * S), 3) * 0.9)

    elif kind == "cinnamon":
        # deep even saddle; white bib from the pale belly zone, muzzle, socks
        img = lerp_to(img, hex2rgb(accent), soft(body & (np.mgrid[0:S, 0:S][0] < 0.16 * S), 4) * 0.55)
        bib = white_zone & body
        img = lerp_to(img, hex2rgb(second), soft(bib, 4))
        muzzle = ellipse(mask.shape, 0.955, 0.66, 0.045, 0.055)
        img = lerp_to(img, hex2rgb(second), soft(mask & muzzle, 3))
        socks = legs & (np.mgrid[0:S, 0:S][0] > 0.90 * S)
        img = lerp_to(img, hex2rgb(second), soft(socks & (n2 > 0.3), 3))
        tip = tail & (np.mgrid[0:S, 0:S][0] > 0.88 * S)
        img = lerp_to(img, hex2rgb(accent), soft(tip, 3) * 0.8)

    elif kind == "ghost":
        # low-contrast smoke: broad soft patches and quiet leg/tail bands.
        img = lerp_to(img, hex2rgb(second), soft(mask & (n1 > 0.42) & (body | legs), 8) * 0.75)
        img = lerp_to(img, hex2rgb(accent), soft(mask & (n1 < 0.38) & (body | legs), 8) * 0.6)
        bars = ((np.arange(S)[:, None] // 44) % 2 == 0) & (legs | tail) & (n2 > 0.5)
        img = lerp_to(img, hex2rgb(accent), soft(bars, 4) * 0.55)
        img = lerp_to(img, hex2rgb(second), soft(head & (n2 > 0.7), 6) * 0.35)

    elif kind == "calico":
        img = lerp_to(img, hex2rgb("#EFE9DC"), soft(mask, 2) * 0.6)
        # blue-grey shoulder blanket + hip patches, apricot islands
        g1 = ellipse(mask.shape, 0.30, 0.20, 0.20, 0.13)
        g2 = ellipse(mask.shape, 0.78, 0.30, 0.14, 0.10)
        g3 = ellipse(mask.shape, 0.16, 0.74, 0.10, 0.13)
        for g in (g1, g2, g3):
            img = lerp_to(img, hex2rgb(second), soft(mask & g & (n1 > 0.3), 7) * 0.9)
        a1 = ellipse(mask.shape, 0.55, 0.16, 0.09, 0.07)
        a2 = ellipse(mask.shape, 0.66, 0.34, 0.07, 0.06)
        for a in (a1, a2):
            img = lerp_to(img, hex2rgb(accent), soft(mask & a & (n2 > 0.35), 6) * 0.9)
        # asymmetric grey cap on the head island, apricot streak near the nose bridge
        cap = head & (np.mgrid[0:S, 0:S][1] < 0.84 * S) & (np.mgrid[0:S, 0:S][0] < 0.68 * S)
        img = lerp_to(img, hex2rgb("#8E9090"), soft(cap & (n1 > 0.18), 5))
        ap = ellipse(mask.shape, 0.93, 0.60, 0.035, 0.045)
        img = lerp_to(img, hex2rgb(accent), soft(mask & ap, 3) * 0.85)
        img = lerp_to(img, hex2rgb("#EFE9DC"), soft(mask & head & (np.mgrid[0:S, 0:S][1] > 0.86 * S), 4) * 0.8)
        # grey tail with a cream interruption and darker tip
        img = lerp_to(img, hex2rgb(second), soft(tail & (np.mgrid[0:S, 0:S][0] < 0.80 * S), 4) * 0.9)
        img = lerp_to(img, hex2rgb("#EFE9DC"), soft(tail & (np.mgrid[0:S, 0:S][0] > 0.68 * S) & (np.mgrid[0:S, 0:S][0] < 0.78 * S), 3))
        img = lerp_to(img, hex2rgb("#6E6F6E"), soft(tail & (np.mgrid[0:S, 0:S][0] > 0.90 * S), 3))

    elif kind == "tuxedo":
        # black jacket; white shield bib from the pale belly zone, blaze, socks
        bib = white_zone & body
        img = lerp_to(img, hex2rgb(second), soft(bib, 3))
        shield = ellipse(mask.shape, 0.50, 0.44, 0.13, 0.075)
        img = lerp_to(img, hex2rgb(second), soft(mask & shield, 3))
        blaze = ellipse(mask.shape, 0.96, 0.62, 0.032, 0.11)
        img = lerp_to(img, hex2rgb(second), soft(mask & blaze, 2))
        muzzle = ellipse(mask.shape, 0.96, 0.69, 0.04, 0.04)
        img = lerp_to(img, hex2rgb(second), soft(mask & muzzle, 3))
        socks = legs & (np.mgrid[0:S, 0:S][0] > 0.885 * S)
        img = lerp_to(img, hex2rgb(second), soft(socks, 3))
        # one front sock a little higher
        sock1 = legsa & (np.mgrid[0:S, 0:S][0] > 0.85 * S)
        img = lerp_to(img, hex2rgb(second), soft(sock1, 3) * 0.9)

    # shared finishing: paw pads, nose leather, eye sockets
    for pad in (REGIONS["paw_pad_l"], REGIONS["paw_pad_r"]):
        cx = (pad[0] + pad[2]) / 2
        cy = (pad[1] + pad[3]) / 2
        m = ellipse(mask.shape, cx, cy, (pad[2] - pad[0]) / 2, (pad[3] - pad[1]) / 2)
        img = lerp_to(img, hex2rgb("#5A4A42"), soft(mask & m, 2))
    nz = zone(mask.shape, REGIONS["nose"]) & mask
    img = lerp_to(img, hex2rgb(nose), soft(nz, 1))
    eye = zone(mask.shape, REGIONS["eye_socket"]) & mask
    img = lerp_to(img, hex2rgb("#171310"), soft(eye, 1) * 0.9)

    # fur grain: soft luminance from the guide + synthetic streaks + fine grain
    shade = 0.82 + 0.36 * lum
    shade = shade * (0.88 + 0.24 * streaks(seed + 99, fluffy))
    rng = np.random.default_rng(seed + 5)
    shade = shade * (0.94 + 0.12 * rng.random((S, S)))
    img = img * shade[..., None]
    if kind == "ghost":
        img = img * 1.25 + 0.015       # keep the smoke pattern discoverable, not crushed
    if fluffy:
        # lightened island edges suggest longer guard hairs at the silhouette
        edge = soft(mask, 1) - soft(mask, 4)
        edge = np.clip(edge, 0, 1) * mask
        img = img * (1 + 0.18 * edge[..., None])
    img = np.clip(img, 0, 1)
    out = np.zeros((S, S, 3), dtype=np.uint8)
    out[mask] = (img[mask] * 255).astype(np.uint8)
    return Image.fromarray(out)


def main():
    os.makedirs(OUT, exist_ok=True)
    vanilla = decode_ab(SRC).resize((S, S), Image.LANCZOS)
    arr = np.asarray(vanilla).astype(float) / 255.0
    mask = arr.max(axis=2) > 0.04
    lum = arr.mean(axis=2)
    if lum[mask].max() > 0:
        lum = lum / max(1e-6, np.percentile(lum[mask], 99))
    sat = arr.max(axis=2) - arr.min(axis=2)
    white_zone = mask & (lum > 0.62) & (sat < 0.30)
    # keep the pale belly/muzzle zones, drop stray bright pixels by smoothing
    white_zone = soft(white_zone, 3) > 0.45

    with open(os.path.join(OUT, "regions.json"), "w") as f:
        json.dump({"regions_fraction": REGIONS, "atlas_size": S,
                   "note": "Estimated from decoded vanilla atlas; tune after live look."}, f, indent=2)

    for i, (key, base, second, accent, nose, kind) in enumerate(COATS):
        fluffy = key.endswith("_fluffy")
        im = paint(kind, base, second, accent, nose, mask, lum, white_zone, fluffy, seed=1000 + i * 137)
        path = os.path.join(OUT, f"ado2_{key}_head_ab.png")
        im.save(path)
        print("wrote", path)


if __name__ == "__main__":
    main()
