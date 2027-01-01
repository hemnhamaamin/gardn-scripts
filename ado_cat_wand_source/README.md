# ADO Kawaii Cat Wand — editable source (`ado_cat_wand_01`)

Source tree for the cat wand prop, built from
`reference/cat_wand_reference.png` with the proven ADO parasol
pipeline (same writers, same 31-island atlas layout, new painting and
geometry). The parasol trees are untouched.

## Rebuild

```
cd tools
python3 paint_textures.py   # 2048^2 atlas -> ../source/textures
python3 build_prop.py       # -> ../../ado_cat_wand/stream/
python3 verify_native.py    # 119 structural checks vs the built files
```

`build_prop.py` models the wand at ~0.95 m then uniformly scales all
parts so the bounding-box **Z span is exactly 0.75 m** (bell bottom ->
highest point) and shifts the origin (hand grip) to 0.30 m above the
bottom. Model space: +Z toward the cat, face +Y.

## Layout

- `tools/parasol_geom.py` — vec math, mesh helpers, atlas (copied from
  the parasol pipeline)
- `tools/build_prop.py` — wand part builders (cat head, custom smooth
  wing feathers, teardrop bow loops + tails + pearl, candy stick +
  heart bead, gold bell, ear gem + floating star, gold paw) and the
  exact-height scaling
- `tools/paint_textures.py` — kawaii atlas painting (face with glossy
  eyes, satin pink, candy stripes, white feathers, pale gold)
- `tools/{ydr,ytd,ytyp}_writer.py`, `bc.py`, `rsc8writer.py` — native
  RSC8 writers, copied unchanged from the verified parasol pipeline
- `tools/verify_native.py` — independent re-parser/verifier (119 checks)
- `source/textures/` — painted atlas PNG/DDS
- `previews/` — per-pixel software renders (shape/colour check only;
  flat facets in previews are smoother under game lighting)
- `documentation/BUILD_NOTES.md` — reference→build mapping + decisions
- `integration/` — spawn/attach notes
