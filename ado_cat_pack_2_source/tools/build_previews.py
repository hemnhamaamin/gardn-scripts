#!/usr/bin/env python3
"""Build preview images for ado_cat_pack_2 (ALL labelled source previews,
none are in-game screenshots):

  previews/atlas_six_short.png   six short-coat atlases, left -> right in
                                 the reference order (clean, no text)
  previews/atlas_six_fluffy.png  six fluffy-coat atlases, same order
  previews/atlas_pairs.png       six rows; short left, fluffy right per coat
  previews/silhouette_lengths.png
                                 side + front silhouettes rendered from the
                                 real YDD vertex data of the three head
                                 drawables (short candidate / middle / fluffy)
  previews/props_iso.png         isometric renders of the three prop OBJs
  previews/scene_scale.png       side-view scale scene: cat silhouette from
                                 YDD data beside the three prop silhouettes
                                 on a common ground line (metres true)
  rig/bones.txt                  skeleton bone names from the YDD XML

A separate label key is in previews/LABEL_KEY.md (no text is burned into
the clean contact sheets, per the brief).
Run: python3 build_previews.py
"""
import math
import os
import xml.etree.ElementTree as ET

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..")
PREV = os.path.join(SRC, "previews")
YDD_XML = os.path.join(HERE, "..", "..", "mycat", "1", "a_c_cat_01_merge_2.ydd.xml")
COATS = ["salt", "bengal", "cinnamon", "ghost", "calico", "tuxedo"]
os.makedirs(PREV, exist_ok=True)


def atlas(key):
    return Image.open(os.path.join(SRC, "coats", f"ado2_{key}_head_ab.png")).convert("RGB")


def contact(keys, cols, size=256):
    rows = (len(keys) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * size, rows * size), (12, 12, 12))
    for i, k in enumerate(keys):
        sheet.paste(atlas(k).resize((size, size)), ((i % cols) * size, (i // cols) * size))
    return sheet


def load_ydd():
    root = ET.parse(YDD_XML).getroot()
    out = {}
    for d in root.find("Drawables"):
        h = d.findtext("Hash").split("_")[0]
        geoms = []
        lod = d.find("LodHigh")
        if lod is None:
            continue
        for item in lod.iter("Item"):
            g = item.find("Geometries")
            if g is None:
                continue
            for geo in g.findall("Item"):
                verts_el = geo.find("Vertices")
                idx_el = geo.find("Indices")
                if verts_el is None or idx_el is None:
                    continue
                pos = []
                for line in (verts_el.text or "").strip().splitlines():
                    parts = line.replace("\t", " ").split()
                    if len(parts) >= 3:
                        pos.append([float(parts[0]), float(parts[1]), float(parts[2])])
                idx = [int(x) for x in (idx_el.text or "").replace("\t", " ").split()]
                geoms.append((np.array(pos), idx))
        out[h] = geoms
    return out


def project(tris, mode):
    """tris: list of (3,3) arrays. mode: 'side' (y,z; depth x) or 'front' (x,z; depth y)."""
    if mode == "side":
        ix, iy, idd = 1, 2, 0
    else:
        ix, iy, idd = 0, 2, 1
    items = []
    for t in tris:
        items.append((t[:, idd].mean(), t[:, ix], t[:, iy]))
    items.sort(key=lambda z: z[0])
    return items


def render(geoms, mode, size=520, shade_dir=None):
    tris = []
    for pos, idx in geoms:
        for i in range(0, len(idx) - 2, 3):
            a, b, c = idx[i], idx[i + 1], idx[i + 2]
            if max(a, b, c) < len(pos):
                tris.append(np.array([pos[a], pos[b], pos[c]]))
    items = project(tris, mode)
    xs = np.concatenate([it[1] for it in items])
    ys = np.concatenate([it[2] for it in items])
    minx, maxx, miny, maxy = xs.min(), xs.max(), ys.min(), ys.max()
    sc = min(size / max(1e-9, maxx - minx), size / max(1e-9, maxy - miny)) * 0.92
    W, H = int((maxx - minx) * sc) + 20, int((maxy - miny) * sc) + 20
    im = Image.new("RGB", (W, H), (18, 18, 20))
    dr = ImageDraw.Draw(im)
    light = np.array([0.4, 0.3, 0.85])
    light = light / np.linalg.norm(light)
    for depth, tx, ty in items:
        pts = [(10 + (x - minx) * sc, H - 10 - (y - miny) * sc) for x, y in zip(tx, ty)]
        dr.polygon(pts, fill=(150, 150, 155))
    return im, (maxx - minx, maxy - miny)


def load_obj(name):
    vs, fs = [], []
    for line in open(os.path.join(SRC, "props", name + ".obj")):
        if line.startswith("v "):
            vs.append([float(x) for x in line.split()[1:4]])
        elif line.startswith("f "):
            fs.append([int(p.split("/")[0]) - 1 for p in line.split()[1:4]])
    return np.array(vs), fs


def iso_render(name, size=420):
    vs, fs = load_obj(name)
    # isometric basis
    def proj(p):
        x, y, z = p
        return ((x - y) * 0.866, z - 0.5 * (x + y) * 0.577)
    pts = np.array([proj(p) for p in vs])
    minx, miny = pts.min(axis=0)
    maxx, maxy = pts.max(axis=0)
    sc = min(size / (maxx - minx), size / (maxy - miny)) * 0.9
    W, H = int((maxx - minx) * sc) + 16, int((maxy - miny) * sc) + 16
    im = Image.new("RGB", (W, H), (18, 18, 20))
    dr = ImageDraw.Draw(im)
    tris = []
    for f in fs:
        t = vs[f]
        n = np.cross(t[1] - t[0], t[2] - t[0])
        L = np.linalg.norm(n)
        n = n / L if L > 0 else n
        depth = t.mean(axis=0)[0] + t.mean(axis=0)[1]
        tris.append((depth, n, f))
    tris.sort(key=lambda z: z[0])
    light = np.array([-0.5, -0.4, 0.75])
    light = light / np.linalg.norm(light)
    base = {"ado_cat2_bowl": (225, 215, 195), "ado_cat2_post": (190, 150, 95),
            "ado_cat2_bed": (150, 80, 64)}[name]
    for depth, n, f in tris:
        lam = max(0.25, abs(float(np.dot(n, light))))
        col = tuple(int(c * (0.45 + 0.55 * lam)) for c in base)
        poly = [(8 + (pts[i][0] - minx) * sc, H - 8 - (pts[i][1] - miny) * sc) for i in f]
        dr.polygon(poly, fill=col)
    return im


def side_silhouette(name):
    vs, fs = load_obj(name)
    tris = [vs[f] for f in fs]
    return project(tris, "front")   # x horizontal, z vertical, depth y


def main():
    contact([f"{c}_short" for c in COATS], 6).save(os.path.join(PREV, "atlas_six_short.png"))
    contact([f"{c}_fluffy" for c in COATS], 6).save(os.path.join(PREV, "atlas_six_fluffy.png"))
    pairs = []
    for c in COATS:
        pairs += [f"{c}_short", f"{c}_fluffy"]
    contact(pairs, 2).save(os.path.join(PREV, "atlas_pairs.png"))
    print("contact sheets written")

    ydd = load_ydd()
    order = ["EIrDKDA", "dQvNnCA", "BuRZpAA"]
    cells = []
    info = {}
    for h in order:
        for mode in ("side", "front"):
            im, dims = render(ydd[h], mode)
            cells.append(im)
            info[(h, mode)] = dims
    W = sum(c.width for c in cells[:3])
    H = max(c.height for c in cells)
    sheet = Image.new("RGB", (W, H * 2), (18, 18, 20))
    x = 0
    for i, c in enumerate(cells[:3]):
        sheet.paste(c, (x, 0)); x += c.width
    x = 0
    for c in cells[3:]:
        sheet.paste(c, (x, H)); x += c.width
    sheet.save(os.path.join(PREV, "silhouette_lengths.png"))
    with open(os.path.join(PREV, "silhouette_lengths.txt"), "w") as fh:
        fh.write("Top row (side view, length x height m), bottom row (front view, width x height m).\n")
        fh.write("Left to right: EIrDKDA (short candidate), dQvNnCA (middle), BuRZpAA (fluffy candidate).\n")
        widths = {}
        for h in order:
            fh.write(f"{h}: side {info[(h,'side')]}  front {info[(h,'front')]}\n")
            widths[h] = info[(h, 'front')][0]
        fh.write(f"Front widths: " + ", ".join(f"{h}={widths[h]:.4f}m" for h in order) + "\n")
    print("silhouettes:", {h: round(info[(h, 'front')][0], 4) for h in order})

    renders = [iso_render(n) for n in ("ado_cat2_bowl", "ado_cat2_post", "ado_cat2_bed")]
    W = sum(r.width for r in renders) + 16
    H = max(r.height for r in renders)
    sheet = Image.new("RGB", (W, H), (18, 18, 20))
    x = 0
    for r in renders:
        sheet.paste(r, (x, 0)); x += r.width + 8
    sheet.save(os.path.join(PREV, "props_iso.png"))
    print("prop renders written")

    # true-scale side scene: cat (1.6 px per mm -> use 900 px/m) + props beside it
    sc = 900.0
    W, H = 2300, 620
    scene = Image.new("RGB", (W, H), (22, 22, 24))
    dr = ImageDraw.Draw(scene)
    ground = H - 40
    dr.line([(10, ground), (W - 10, ground)], fill=(120, 120, 120), width=2)
    # cat silhouette from YDD fluffy candidate, facing right (head at -y in source)
    tris = []
    for pos, idx in ydd["BuRZpAA"]:
        for i in range(0, len(idx) - 2, 3):
            a, b, c = idx[i], idx[i + 1], idx[i + 2]
            if max(a, b, c) < len(pos):
                tris.append(np.array([pos[a], pos[b], pos[c]]))
    items = project(tris, "side")
    cat_min = min(float((-tx).min()) for _, tx, _ in items)
    cat_zmin = min(float(ty.min()) for _, _, ty in items)
    x0 = 60 - cat_min * sc
    for depth, tx, ty in items:
        pts = [(x0 + (-x) * sc, ground - (y - cat_zmin) * sc) for x, y in zip(tx, ty)]
        dr.polygon(pts, fill=(165, 165, 170))
    # props to the right, each on the same ground line, spaced evenly
    px = 60 + 0.95 * sc
    for name in ("ado_cat2_bowl", "ado_cat2_post", "ado_cat2_bed"):
        items = side_silhouette(name)
        xs = np.concatenate([it[1] for it in items])
        off = px - xs.min() * sc
        for depth, tx, ty in items:
            pts = [(x * sc + off, ground - y * sc) for x, y in zip(tx, ty)]
            dr.polygon(pts, fill=(170, 140, 100))
        px += (xs.max() - xs.min()) * sc + 130
    scene.save(os.path.join(PREV, "scene_scale.png"))
    print("scene_scale written")

    # rig bone list from the first drawable's skeleton
    root = ET.parse(YDD_XML).getroot()
    bones = []
    d0 = root.find("Drawables")[1]
    skel = d0.find("Skeleton")
    if skel is not None:
        for item in skel.iter("Item"):
            nm = item.findtext("Name")
            if nm:
                bones.append(nm)
    os.makedirs(os.path.join(SRC, "rig"), exist_ok=True)
    with open(os.path.join(SRC, "rig", "bones.txt"), "w") as fh:
        fh.write("# a_c_cat_01 skeleton bone names (from the owner's YDD XML export)\n")
        fh.write("\n".join(bones) + "\n")
    print(f"bones.txt: {len(bones)} bones")


if __name__ == "__main__":
    main()
