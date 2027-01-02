#!/usr/bin/env python3
"""Builds the native RedM stream files for ado_cat_wand_01 (kawaii cat wand):

    ado_cat_wand/stream/ado_cat_wand_01.ydr   (drawable, 7 draw parts)
    ado_cat_wand/stream/ado_cat_wand_01.ytd   (diffuse/normal/specular
                                               + tint palette + blank_mb)
    ado_cat_wand/stream/ado_cat_wand_01.ytyp  (one DRAWABLE archetype)

Geometry is modelled in metres along +Z (wand axis, cat at +Z, bell at
-Z), face toward +Y, then uniformly scaled so the Z span (overall
height, bell bottom -> highest point) is EXACTLY 0.75 m, with the
origin (intended hand grip on the stick) 0.30 m above the bell bottom.
Re-run tools/paint_textures.py first if the atlas changed.
"""
import math
import os

from PIL import Image

import bc
import parasol_geom as G
from parasol_geom import add, sub, mul, norm, cross, Mesh, uv_of
import ydr_writer
import ytd_writer
import ytyp_writer

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
STREAM = os.path.join(ROOT, "ado_cat_wand", "stream")
SRC_TEX = os.path.join(HERE, "..", "source", "textures")
NAME = "ado_cat_wand_01"

TOTAL_HEIGHT = 0.75   # metres, exact (bell bottom -> topmost point)
GRIP_FROM_BOTTOM = 0.30


# ------------------------------------------------------------------- parts
def build_cat_head():
    m = Mesh()
    basis = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    C = (0, 0.004, 0.440)
    # single head sphere: the whole face is painted on it (separate
    # cheek/muzzle spheres would each repeat the full face texture)
    m.extend(G.sphere(C, (0.118, 0.098, 0.108), "cat_face", segs=28, rings=20,
                      basis=basis, uv_mode="face_cyl"))
    # ears: large triangles, left slightly lower/outward for the
    # reference's tilted charm
    m.extend(G.cone_ear((-0.080, 0.002, 0.500), 0.085, 0.047, "ear", segs=14,
                        flat=0.5, tilt_dir=(-0.45, 0, 1)))
    m.extend(G.cone_ear((0.078, 0.002, 0.510), 0.088, 0.047, "ear", segs=14,
                        flat=0.5, tilt_dir=(0.35, 0, 1)))
    return m


def _feather(root, ang_deg, length, width):
    """Smooth custom feather: 9x5 grid, oval width profile tapering to a
    soft point, gentle centre ridge; front/back sheets offset 1.2 mm."""
    a = math.radians(ang_deg)
    dir_u = (math.cos(a), 0, math.sin(a))
    dir_v = (-math.sin(a), 0, math.cos(a))
    normal = (0, 1, 0)
    rows, cols = 9, 5
    m = Mesh()
    top, bot = [], []
    for i in range(rows):
        t = i / (rows - 1)
        prof = (math.sin(math.pi * (0.10 + 0.80 * t)) ** 0.9) * (1 - 0.35 * t)
        wprof = width * 0.5 * prof
        cen = add(root, mul(dir_u, t * length))
        rowt, rowb = [], []
        for j in range(cols):
            f = j / (cols - 1) * 2 - 1
            p = add(cen, add(mul(dir_v, f * wprof),
                             mul(normal, 0.010 * (1 - abs(f)) * math.sin(math.pi * t))))
            uv = uv_of("leaf", t, (f + 1) / 2)
            rowt.append(m.vert(p, uv, nk=0))
            rowb.append(m.vert(sub(p, mul(normal, 0.0012)), uv, nk=1))
        top.append(rowt); bot.append(rowb)
    for i in range(rows - 1):
        for j in range(cols - 1):
            m.quad(top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1])
            m.quad(bot[i][j], bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j])
    return m


def build_wings():
    m = Mesh()
    # right wing fans up behind the right ear (reference top wing)
    rroot = (0.075, -0.045, 0.455)
    for ang, L in ((18, 0.190), (42, 0.215), (66, 0.200)):
        m.extend(_feather(rroot, ang, L, 0.092))
    # left wing sweeps down-left behind the left cheek (reference lower wing)
    lroot = (-0.075, -0.045, 0.425)
    for ang, L in ((198, 0.180), (222, 0.205), (246, 0.170)):
        m.extend(_feather(lroot, ang, L, 0.088))
    return m


def _bow_loop(knot, base_dir, length, width, rect):
    up = (0, 0, 1)
    # teardrop loop: out along base_dir, arc over the top, curl back down
    # and return toward the knot so the loop closes with a visible hole
    pts = [knot,
           add(knot, add(mul(base_dir, length * 0.30), mul(up, width * 0.45))),
           add(knot, add(mul(base_dir, length * 0.62), mul(up, width * 0.52))),
           add(knot, add(mul(base_dir, length * 0.88), mul(up, width * 0.05))),
           add(knot, add(mul(base_dir, length * 0.82), mul(up, -width * 0.38))),
           add(knot, add(mul(base_dir, length * 0.45), mul(up, -width * 0.30))),
           add(knot, add(mul(base_dir, length * 0.12), mul(up, -width * 0.18)))]
    path = G.catmull(pts, 3)
    return G.ribbon(path, lambda s: width * (0.62 + 0.48 * math.sin(math.pi * s)),
                    lambda s: 0.20 * math.sin(math.pi * s), 5, 0.0025, rect,
                    init_normal=(0, 1, 0))


def build_bow():
    m = Mesh()
    knot = (0.050, 0.082, 0.340)
    m.extend(G.sphere(knot, (0.024, 0.020, 0.022), "collar", segs=14, rings=10))
    m.extend(_bow_loop(knot, norm((0.82, 0.20, 0.38)), 0.135, 0.082, "bow_loop_r"))
    m.extend(_bow_loop(knot, norm((-0.78, 0.18, 0.28)), 0.125, 0.078, "bow_loop_l"))
    # ribbon tails hanging below the knot, left long / right short
    def tail(offsets, width, rect):
        pts = [knot] + [add(knot, o) for o in offsets]
        return G.ribbon(G.catmull(pts, 4), lambda s: width * (1 - 0.25 * s),
                        lambda s: 0.30 * math.sin(2.4 * s), 5, 0.0025, rect,
                        init_normal=(0, 1, 0))
    m.extend(tail([(-0.030, 0.005, -0.050), (-0.055, 0.000, -0.110), (-0.045, -0.005, -0.170)],
                  0.052, "ribbon_a"))
    m.extend(tail([(0.035, 0.000, -0.040), (0.055, 0.000, -0.090), (0.045, -0.005, -0.135)],
                  0.050, "ribbon_b"))
    # cream pearl button at the bow centre front
    pc = add(knot, (0.012, 0.020, 0.004))
    m.extend(G.sphere(pc, (0.027, 0.024, 0.027), "gold", segs=18, rings=12))
    return m


def _heart_bead(center=(0, 0, -0.212)):
    m = Mesh()
    scale = 0.0022
    poly = []
    for i in range(28):
        t = 2 * math.pi * i / 28
        hx = 16 * math.sin(t) ** 3
        hz = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        poly.append((hx * scale, hz * scale + 0.006))
    front, back = [], []
    for (hx, hz) in poly:
        u = 0.5 + hx / 0.10
        v = 0.5 - hz / 0.10
        front.append(m.vert((center[0] + hx, center[1] + 0.017, center[2] + hz),
                            uv_of("collar", u, v)))
        back.append(m.vert((center[0] + hx, center[1] - 0.017, center[2] + hz),
                           uv_of("collar", u, v)))
    cf = m.vert((center[0], center[1] + 0.017, center[2] + 0.006), uv_of("collar", 0.5, 0.44))
    cb = m.vert((center[0], center[1] - 0.017, center[2] + 0.006), uv_of("collar", 0.5, 0.44))
    n = len(poly)
    for k in range(n):
        k2 = (k + 1) % n
        m.tri(cf, front[k], front[k2])
        m.tri(cb, back[k2], back[k])
        m.quad(front[k], back[k], back[k2], front[k2])
    return m


def build_stick():
    m = Mesh()
    pts = [(0, 0, -0.235), (0, 0, -0.050), (0, 0, 0.150), (0, 0, 0.335)]
    m.extend(G.tube(pts, lambda s: 0.0165 - 0.0025 * s, 14, "shaft",
                    init_normal=(0, 1, 0)))
    m.extend(_heart_bead())
    return m


def build_bell():
    m = Mesh()
    prof = [(0.001, -0.304), (0.022, -0.304), (0.034, -0.295), (0.039, -0.280),
            (0.035, -0.260), (0.024, -0.244), (0.019, -0.234)]
    m.extend(G.lathe(prof, "finial", segs=24,
                     vmap=lambda z: (z + 0.304) / 0.070))
    m.extend(G.torus((0, 0, -0.236), 0.019, 0.004, "gold", segs=20, tube_segs=6))
    return m


def build_ear_decor():
    m = Mesh()
    # faceted pale-gold gem clipped on the left ear front
    m.extend(G.sphere((-0.086, 0.030, 0.525), (0.036, 0.015, 0.036), "gems",
                      segs=8, rings=6))
    # small floating gold star above-left of the gem
    sc = (-0.165, 0.018, 0.585)
    sn = norm((0, 1, 0.12))
    su = norm(cross(sn, (0, 0, 1)))
    sv = norm(cross(su, sn))
    m.extend(G.star_prism(sc, su, sv, sn, 0.036, 0.017, 5, 0.006, "star_gem"))
    return m


def build_gold_paw():
    m = Mesh()
    basis = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    m.extend(G.sphere((0.042, 0.030, 0.298), (0.030, 0.022, 0.032), "paw_l",
                      segs=16, rings=12, basis=basis, uv_mode="face_cyl"))
    for dx in (-0.016, 0.0, 0.016):
        m.extend(G.sphere((0.042 + dx, 0.040, 0.281), (0.011, 0.009, 0.012), "paw_l",
                          segs=10, rings=8, basis=basis, uv_mode="face_cyl"))
    return m


def _scale_to_height(parts):
    zs = [v[2] for _, m in parts for v in m.v]
    zmin, zmax = min(zs), max(zs)
    s = TOTAL_HEIGHT / (zmax - zmin)
    for _, m in parts:
        m.v = [(x * s, y * s, (z - zmin) * s - GRIP_FROM_BOTTOM) for (x, y, z) in m.v]
    return parts, s, zmax - zmin


def build_parts():
    parts = [
        ("cat_head", build_cat_head()),
        ("wings", build_wings()),
        ("bow", build_bow()),
        ("stick", build_stick()),
        ("bell", build_bell()),
        ("ear_decor", build_ear_decor()),
        ("gold_paw", build_gold_paw()),
    ]
    parts, s, span = _scale_to_height(parts)
    print(f"wand height scale: raw span {span:.4f} m -> {TOTAL_HEIGHT:.2f} m (x{s:.4f})")
    return parts


# ------------------------------------------------------------------- build
def _atlas_texture(suffix, short, fmt):
    im = Image.open(os.path.join(SRC_TEX, f"{NAME}_{suffix}.png")).convert("RGB")
    data, levels, _ = bc.mip_chain_bc1(im)
    return dict(name=f"{NAME}_{short}", width=im.width, height=im.height,
                format=fmt, mips=levels, data=data)


def _solid_texture(name, w, h, rgb, fmt):
    im = Image.new("RGB", (w, h), rgb)
    data, levels, _ = bc.mip_chain_bc1(im)
    return dict(name=name, width=w, height=h, format=fmt, mips=levels, data=data)


def main():
    os.makedirs(STREAM, exist_ok=True)
    parts = build_parts()
    meshes = [m for _, m in parts]
    for n, m in parts:
        print(f"part {n:12s} verts={len(m.v):6d} tris={len(m.f):6d}")

    TEX_DIFFUSE = NAME + "_ab"
    TEX_NORMAL = NAME + "_nm"
    TEX_SPECULAR = NAME + "_ma"
    TEX_PALETTE = NAME + "_pal"
    tex_names = [TEX_PALETTE, TEX_DIFFUSE, TEX_NORMAL, TEX_SPECULAR, "blank_mb", "None"]
    ydr = ydr_writer.build_ydr(NAME, meshes, tex_names)
    with open(os.path.join(STREAM, NAME + ".ydr"), "wb") as f:
        f.write(ydr)
    print(f"{NAME}.ydr  {len(ydr)} bytes")

    textures = [
        _atlas_texture("diffuse", "ab", ytd_writer.BF_BC1_SRGB),
        _atlas_texture("normal", "nm", ytd_writer.BF_BC1_UNORM),
        _atlas_texture("specular", "ma", ytd_writer.BF_BC1_UNORM),
        _solid_texture(TEX_PALETTE, 256, 4, (255, 255, 255), ytd_writer.BF_BC1_SRGB),
        _solid_texture("blank_mb", 4, 4, (0, 0, 127), ytd_writer.BF_BC1_UNORM),
    ]
    ytd = ytd_writer.build_ytd(textures)
    with open(os.path.join(STREAM, NAME + ".ytd"), "wb") as f:
        f.write(ytd)
    print(f"{NAME}.ytd  {len(ytd)} bytes")

    lo = [min(v[i] for m in meshes for v in m.v) for i in range(3)]
    hi = [max(v[i] for m in meshes for v in m.v) for i in range(3)]
    print(f"bbox z span = {hi[2] - lo[2]:.4f} m  (target {TOTAL_HEIGHT:.2f} m)")
    ytyp = ytyp_writer.build_ytyp(NAME, NAME, lo, hi)
    with open(os.path.join(STREAM, NAME + ".ytyp"), "wb") as f:
        f.write(ytyp)
    print(f"{NAME}.ytyp {len(ytyp)} bytes  bbox=({lo} .. {hi})")


if __name__ == "__main__":
    main()
