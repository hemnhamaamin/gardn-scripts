# ado_parasol_08 — source tree

Everything needed to rebuild the Amethyst Rose parasol stream files in
`../ado_rose_parasol/stream/` from scratch. See
`documentation/BUILD_NOTES.md` for format references and known
limitations, and `../ado_rose_parasol/README.md` for install/status.

## Layout

| Path | Contents |
|---|---|
| `tools/parasol_geom.py` | Vector math, mesh primitives (grids, tubes, spheres, roses…), canopy math, texture-atlas island layout |
| `tools/parasol_part_builders.py` | The 12 draw parts (canopy, crown, bow, cat head, paws, hook…) |
| `tools/parasol_assemble.py` | Canopy decorations + handle roses |
| `tools/paint_textures.py` | Paints the 2048² atlas (diffuse/normal/specular PNG + DDS) |
| `tools/bc.py` | BC1 encoder/decoder + mip chain |
| `tools/rsc8writer.py` | RSC8 container writer (pointer fixups, deflate) |
| `tools/ydr_writer.py` / `ytd_writer.py` / `ytyp_writer.py` | Native `.ydr` / `.ytd` / `.ytyp` writers |
| `tools/build_prop.py` | Builds all three stream files |
| `tools/verify_native.py` | Independent structural verifier (112 checks) |
| `tools/make_blend.py` | Editable Blender scene + preview renders |
| `source/blender/` | `ado_parasol_08.blend` (packed textures) |
| `source/textures/` | Painted atlas PNG/DDS + contact sheet |
| `previews/` | Cycles renders (front/back/three-quarter/top) |
| `integration/` | `ricx_parasol` patch notes + VORP item snippet + icon |
| `checks/` | Verifier log (`verify_native.log`) |
| `documentation/` | `BUILD_NOTES.md` |

## Rebuild

```bash
cd tools
python3 paint_textures.py   # only if the painting changed
python3 build_prop.py       # writes ../../ado_rose_parasol/stream/*
python3 verify_native.py    # must print ALL CHECKS PASSED
```

Blender source + previews (run inside Blender's Python, or with the
standalone `bpy` wheel):

```bash
python3 make_blend.py           # ado_parasol_08.blend only
python3 make_blend.py --render  # + previews in ../previews/
```

Requirements: Python 3 with Pillow + NumPy. UVs in the `.blend` are
V-flipped relative to the game files (Blender image origin is
bottom-left); model space is identical (metres, +Z up the shaft, origin
at the grip, cat face +Y, hook +X).
