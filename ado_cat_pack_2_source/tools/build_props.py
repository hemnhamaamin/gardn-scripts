#!/usr/bin/env python3
"""Generate the three ADO² prop source meshes (OBJ) + diffuse textures (PNG).

Coordinate convention of the source OBJs: Z-up, metres, ground plane z=0,
object centred on the origin in X/Y. Pivot at floor centre, as required.
These are editable authoring sources; conversion to .ydr/.ytyp for RedM is
a separate export step (see README_EN.md "Build status").

Run: python3 build_props.py
"""
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "props")
os.makedirs(OUT, exist_ok=True)
RNG = np.random.default_rng(20261227)


class Mesh:
    def __init__(self):
        self.v, self.uv, self.f = [], [], []   # f: (vi,ti) triples, 0-based

    def add_v(self, p, uv):
        self.v.append(p)
        self.uv.append(uv)
        return len(self.v) - 1

    def tri(self, a, b, c):
        self.f.append((a, b, c))

    def quad(self, a, b, c, d):
        self.tri(a, b, c)
        self.tri(a, c, d)

    def write(self, path, mtl_name):
        normals = [[0.0, 0.0, 0.0] for _ in self.v]
        for a, b, c in self.f:
            pa, pb, pc = (np.array(self.v[i]) for i in (a, b, c))
            n = np.cross(pb - pa, pc - pa)
            for i in (a, b, c):
                normals[i] = (np.array(normals[i]) + n).tolist()
        with open(path, "w") as fh:
            fh.write(f"mtllib {mtl_name}\n")
            for x, y, z in self.v:
                fh.write(f"v {x:.6f} {y:.6f} {z:.6f}\n")
            for n in normals:
                L = max(1e-12, math.sqrt(sum(c * c for c in n)))
                fh.write(f"vn {n[0]/L:.6f} {n[1]/L:.6f} {n[2]/L:.6f}\n")
            for u, v in self.uv:
                fh.write(f"vt {u:.6f} {v:.6f}\n")
            fh.write("usemtl ado2_prop\n")
            for a, b, c in self.f:
                fh.write("f " + " ".join(f"{i+1}/{i+1}/{i+1}" for i in (a, b, c)) + "\n")


def lathe(profile, segments=48):
    """profile: list of (radius, z). UV v runs along the profile 0..1."""
    m = Mesh()
    rings = []
    nv = len(profile)
    for j, (r, z) in enumerate(profile):
        ring = []
        for i in range(segments):
            a = 2 * math.pi * i / segments
            ring.append(m.add_v((r * math.cos(a), r * math.sin(a), z),
                                (i / segments, j / (nv - 1))))
        rings.append(ring)
    for j in range(nv - 1):
        for i in range(segments):
            a, b = rings[j][i], rings[j][(i + 1) % segments]
            c, d = rings[j + 1][(i + 1) % segments], rings[j + 1][i]
            m.quad(a, b, c, d)
    return m


def box(cx, cy, cz, sx, sy, sz, uv_rect, bevel=0.004):
    """Simple box, proud of a texture sub-rectangle. Returns (verts, faces) index lists into its own temp mesh-builder."""
    x0, x1 = cx - sx / 2, cx + sx / 2
    y0, y1 = cy - sy / 2, cy + sy / 2
    z0, z1 = cz - sz / 2, cz + sz / 2
    u0, v0, u1, v1 = uv_rect
    # 8 corners, 12 tris, per-face UV via duplicated verts
    faces = [
        ((x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)),  # top
        ((x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0)),  # bottom
        ((x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)),  # front
        ((x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1)),  # back
        ((x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)),  # right
        ((x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1)),  # left
    ]
    return faces, (u0, v0, u1, v1)


def add_box(mesh, cx, cy, cz, sx, sy, sz, uv_rect):
    faces, (u0, v0, u1, v1) = box(cx, cy, cz, sx, sy, sz, uv_rect)
    uvs = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
    for quad in faces:
        idx = [mesh.add_v(p, uvs[k]) for k, p in enumerate(quad)]
        mesh.quad(*idx)


def add_cylinder(mesh, cx, cy, z0, z1, r, uv_rect, segments=36):
    u0, v0, u1, v1 = uv_rect
    rings = []
    for j, z in enumerate((z0, z1)):
        ring = []
        for i in range(segments):
            a = 2 * math.pi * i / segments
            ring.append(mesh.add_v((cx + r * math.cos(a), cy + r * math.sin(a), z),
                                   (u0 + (u1 - u0) * i / segments, v0 if j == 0 else v1)))
        rings.append(ring)
    for i in range(segments):
        mesh.quad(rings[0][i], rings[0][(i + 1) % segments], rings[1][(i + 1) % segments], rings[1][i])
    # caps as fans around a centre vertex
    for z, flip, vv in ((z1, False, v1), (z0, True, v0)):
        c = mesh.add_v((cx, cy, z), ((u0 + u1) / 2, vv))
        ring = rings[1] if z == z1 else rings[0]
        for i in range(segments):
            if flip:
                mesh.tri(c, ring[(i + 1) % segments], ring[i])
            else:
                mesh.tri(c, ring[i], ring[(i + 1) % segments])


# --------------------------------------------------------------- textures

def noise_img(w, h, seed, lo, hi):
    rng = np.random.default_rng(seed)
    small = rng.random((max(2, h // 24), max(2, w // 24))).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.asarray(im).astype(float) / 255.0


def save_rgb(arr, name):
    Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8)).save(os.path.join(OUT, name))


def bowl_texture():
    w = h = 512
    arr = np.ones((h, w, 3)) * np.array([0.93, 0.90, 0.82])      # ivory glaze
    v = np.linspace(0, 1, h)[:, None]
    # dark worn underside near v=0, muted blue rolled rim near v=0.62
    arr *= (0.55 + 0.45 * np.clip(v * 4, 0, 1))[..., None]
    rim = np.exp(-((v - 0.62) ** 2) / (2 * 0.02 ** 2))
    arr = arr * (1 - rim[..., None] * 0.85) + np.array([0.36, 0.48, 0.62]) * rim[..., None] * 0.85
    arr *= (0.9 + 0.2 * noise_img(w, h, 11, 0, 1))[..., None]
    im = Image.fromarray((arr * 255).astype(np.uint8))
    d = ImageDraw.Draw(im)                                        # restrained rim chips
    rng = np.random.default_rng(5)
    for _ in range(26):
        x, y = rng.integers(0, w), int(0.62 * h + rng.integers(-14, 15))
        d.ellipse([x, y, x + rng.integers(2, 6), y + rng.integers(1, 3)], fill=(120, 110, 95))
    im.save(os.path.join(OUT, "ado_cat2_bowl_ab.png"))


def post_texture():
    w = h = 512
    arr = np.zeros((h, w, 3))
    # top half (v 0.5..1): ochre sisal with twist stripes + fray band
    sisal = np.array([0.72, 0.58, 0.34])
    arr[h // 2:] = sisal
    yy, xx = np.mgrid[0:h, 0:w]
    twist = 0.82 + 0.36 * (0.5 + 0.5 * np.sin((yy + xx * 0.35) * 0.55))
    arr[h // 2:] *= twist[h // 2:, :, None]
    arr[h // 2:] *= (0.85 + 0.3 * noise_img(w, h // 2, 21, 0, 1))[..., None]
    fray = np.exp(-((yy - int(h * 0.62)) ** 2) / (2 * 18 ** 2))
    arr[(yy >= h // 2)] *= (1 - 0.35 * fray[(yy >= h // 2)][..., None])
    # bottom half (v 0..0.5): oak grain
    oak = np.array([0.52, 0.38, 0.24])
    arr[:h // 2] = oak
    grain = 0.85 + 0.3 * noise_img(w, h // 2, 31, 0, 1)
    arr[:h // 2] *= grain[..., None]
    im = Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(9)
    for _ in range(400):                                          # sisal fibres
        x, y = rng.integers(0, w), rng.integers(h // 2, h)
        d.line([x, y, x + rng.integers(-3, 4), y + rng.integers(2, 7)], fill=(90, 70, 40), width=1)
    im.save(os.path.join(OUT, "ado_cat2_post_ab.png"))


def bed_texture():
    w = h = 512
    base = np.array([0.58, 0.30, 0.24])                           # faded brick red
    arr = np.tile(base, (h, w, 1))
    yy, xx = np.mgrid[0:h, 0:w]
    weave = 0.9 + 0.1 * ((xx // 2 + yy // 2) % 2)
    arr *= weave[..., None]
    arr *= (0.8 + 0.35 * noise_img(w, h, 41, 0, 1))[..., None]
    # paler woven cross bands, faded
    bands = ((yy // 64) % 2 == 0)
    arr[bands] *= 1.12
    # cream piping ring near v=0.18 (the rim in our UV layout)
    v = yy / h
    pipe = np.exp(-((v - 0.18) ** 2) / (2 * 0.012 ** 2))
    arr = arr * (1 - pipe[..., None]) + np.array([0.92, 0.86, 0.72]) * pipe[..., None]
    Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "ado_cat2_bed_ab.png"))


# ------------------------------------------------------------------ meshes

def build_bowl():
    profile = [      # (radius m, z m) outer underside -> rim -> inner hollow
        (0.000, 0.004), (0.040, 0.004), (0.052, 0.006), (0.058, 0.012),
        (0.075, 0.030), (0.088, 0.046), (0.091, 0.050), (0.088, 0.052),
        (0.050, 0.032), (0.070, 0.020), (0.045, 0.014), (0.000, 0.013),
    ]
    # fix profile ordering: inner wall must descend from rim inward
    profile = [
        (0.000, 0.004), (0.040, 0.004), (0.052, 0.006), (0.058, 0.012),
        (0.075, 0.030), (0.088, 0.046), (0.091, 0.050), (0.088, 0.052),
        (0.082, 0.040), (0.068, 0.022), (0.045, 0.014), (0.000, 0.013),
    ]
    m = lathe(profile, 48)
    m.write(os.path.join(OUT, "ado_cat2_bowl.obj"), "ado_cat2_bowl.mtl")
    return m


def build_post():
    m = Mesh()
    add_box(m, 0, 0, 0.015, 0.36, 0.36, 0.03, (0.0, 0.0, 0.5, 0.5))          # oak foot
    add_cylinder(m, 0, 0, 0.03, 0.53, 0.055, (0.0, 0.5, 1.0, 1.0))           # sisal post
    add_cylinder(m, 0, 0, 0.53, 0.58, 0.068, (0.5, 0.0, 1.0, 0.5))           # wooden cap
    m.write(os.path.join(OUT, "ado_cat2_post.obj"), "ado_cat2_post.mtl")
    return m


def bed_profile(r):
    if r < 0.78:
        return 0.058 + 0.012 * (r / 0.78) ** 2
    if r < 0.92:
        t = (r - 0.78) / 0.14
        return 0.070 + 0.040 * math.sin(t * math.pi / 2)
    t = (r - 0.92) / 0.08
    return 0.110 - 0.075 * t


def build_bed():
    m = Mesh()
    rings_n, seg = 22, 56
    ax, ay = 0.28, 0.215
    rings = []
    centre = m.add_v((0, 0, bed_profile(0.0)), (0.5, 0.5))
    for j in range(1, rings_n + 1):
        r = j / rings_n
        ring = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            z = bed_profile(r)
            if 0.70 < r < 0.90:      # seam wrinkles near the hollow
                z += 0.004 * math.sin(a * 24) * math.sin((r - 0.70) / 0.20 * math.pi)
            ring.append(m.add_v((ax * r * math.cos(a), ay * r * math.sin(a), z),
                                (0.5 + 0.5 * r * math.cos(a), 0.5 + 0.5 * r * math.sin(a))))
        rings.append(ring)
    for i in range(seg):
        m.tri(centre, rings[0][i], rings[0][(i + 1) % seg])
    for j in range(rings_n - 1):
        for i in range(seg):
            m.quad(rings[j][i], rings[j][(i + 1) % seg], rings[j + 1][(i + 1) % seg], rings[j + 1][i])
    # skirt down to the floor + flat underside fan
    skirt = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        skirt.append(m.add_v((ax * math.cos(a), ay * math.sin(a), 0.0),
                             (0.5 + 0.5 * math.cos(a), 0.5 + 0.5 * math.sin(a))))
    edge = rings[-1]
    for i in range(seg):
        m.quad(edge[i], edge[(i + 1) % seg], skirt[(i + 1) % seg], skirt[i])
    bc = m.add_v((0, 0, 0.0), (0.5, 0.5))
    for i in range(seg):
        m.tri(bc, skirt[(i + 1) % seg], skirt[i])
    m.write(os.path.join(OUT, "ado_cat2_bed.obj"), "ado_cat2_bed.mtl")
    return m


BOUNDS = {
    "ado_cat2_bowl": {"size_m": [0.182, 0.182, 0.052], "pivot": "floor_centre"},
    "ado_cat2_post": {"size_m": [0.360, 0.360, 0.580], "pivot": "floor_centre"},
    "ado_cat2_bed":  {"size_m": [0.560, 0.430, 0.110], "pivot": "floor_centre"},
}

if __name__ == "__main__":
    bowl_texture(); post_texture(); bed_texture()
    build_bowl(); build_post(); build_bed()
    for name in ("ado_cat2_bowl", "ado_cat2_post", "ado_cat2_bed"):
        with open(os.path.join(OUT, name + ".mtl"), "w") as fh:
            fh.write(f"newmtl ado2_prop\nmap_Kd {name}_ab.png\n")
    import json
    with open(os.path.join(OUT, "prop_bounds.json"), "w") as fh:
        json.dump(BOUNDS, fh, indent=2)
    print("props written to", OUT)
