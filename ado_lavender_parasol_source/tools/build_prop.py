#!/usr/bin/env python3
"""Builds the native RedM stream files for ado_parasol_09:

    ado_lavender_parasol/stream/ado_parasol_09.ydr   (drawable, 12 draw parts)
    ado_lavender_parasol/stream/ado_parasol_09.ytd   (diffuse/normal/specular
                                                  + tint palette + blank_mb)
    ado_lavender_parasol/stream/ado_parasol_09.ytyp  (one DRAWABLE archetype)

Geometry comes from parasol_part_builders/parasol_assemble; textures are
the painted 2048^2 atlas in ../source/textures (BC1, 10 mips). Re-run
tools/paint_textures.py first if the atlas changed.
"""
import os

from PIL import Image

import bc
import parasol_assemble as A
import parasol_part_builders as P
import ydr_writer
import ytd_writer
import ytyp_writer

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
STREAM = os.path.join(ROOT, "ado_lavender_parasol", "stream")
SRC_TEX = os.path.join(HERE, "..", "source", "textures")
NAME = "ado_parasol_09"

TEX_DIFFUSE = NAME + "_ab"
TEX_NORMAL = NAME + "_nm"
TEX_SPECULAR = NAME + "_ma"
TEX_PALETTE = NAME + "_pal"


def _atlas_texture(suffix, short, fmt):
    im = Image.open(os.path.join(SRC_TEX, f"{NAME}_{suffix}.png")).convert("RGB")
    data, levels, _ = bc.mip_chain_bc1(im)
    return dict(name=f"{NAME}_{short}", width=im.width, height=im.height,
                format=fmt, mips=levels, data=data)


def _solid_texture(name, w, h, rgb, fmt):
    im = Image.new("RGB", (w, h), rgb)
    data, levels, _ = bc.mip_chain_bc1(im)
    return dict(name=name, width=w, height=h, format=fmt, mips=levels, data=data)


def build_parts():
    bow, knot, frame = P.build_bow()
    return [
        ("canopy", A.add_canopy_decorations(P.build_canopy())),
        ("rib_tips", P.build_rib_tips()),
        ("crown", P.build_crown()),
        ("crown_bow", bow),
        ("ribbon_tails", P.build_ribbon_tails(knot, frame)),
        ("plume", P.build_plume(knot, frame)),
        ("shaft", P.build_shaft()),
        ("finial", P.build_finial()),
        ("cat_head", P.build_cat_head()),
        ("paw_l", P.build_paw(1)),
        ("paw_r", P.build_paw(-1)),
        ("hook_band", A.add_handle_roses(P.build_canopy_hook_band())),
    ]


def main():
    os.makedirs(STREAM, exist_ok=True)
    parts = build_parts()
    meshes = [m for _, m in parts]
    for n, m in parts:
        print(f"part {n:12s} verts={len(m.v):6d} tris={len(m.f):6d}")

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
    ytyp = ytyp_writer.build_ytyp(NAME, NAME, lo, hi)
    with open(os.path.join(STREAM, NAME + ".ytyp"), "wb") as f:
        f.write(ytyp)
    print(f"{NAME}.ytyp {len(ytyp)} bytes  bbox=({lo} .. {hi})")


if __name__ == "__main__":
    main()
