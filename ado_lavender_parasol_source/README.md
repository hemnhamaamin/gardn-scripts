# ADO Lavender Lace Parasol — editable source (`ado_parasol_09`)

Source tree for the second ADO parasol, built from
`reference/lavender_parasol_reference.png` with the same proven
pipeline as `../ado_rose_parasol_source/` (that tree is untouched).

## Rebuild

```
cd tools
python3 paint_textures.py   # 2048^2 atlas -> ../source/textures
python3 build_prop.py       # -> ../../ado_lavender_parasol/stream/
python3 verify_native.py    # 124 structural checks vs the built files
```

## Layout

- `tools/parasol_geom.py` — vec math, mesh helpers, 31-island atlas
  (identical layout to 08, so both props share the writer pipeline)
- `tools/parasol_part_builders.py` — per-part geometry; Lavender
  changes vs 08: scalloped lace rim bobbles, gold rib lines over the
  canopy, larger crown bow, long hanging ribbon tails, plume replaced
  by back bow loops, cat moved to the handle with enamel body/tail
  tube + pink star gem
- `tools/parasol_assemble.py` — canopy roses/leaves/gems, handle roses
- `tools/paint_textures.py` — lavender/white-lace/gold atlas painting;
  specular packing R=metallic, G=roughness, B=AO (B=255 on all cloth)
- `tools/{ydr,ytd,ytyp}_writer.py`, `bc.py`, `rsc8writer.py` — native
  RSC8 writers, copied unchanged from the verified 08 pipeline
- `tools/verify_native.py` — independent re-parser/verifier (124 checks)
- `source/textures/` — painted atlas PNG/DDS
- `previews/` — rough painter-algorithm renders (shape check only)
- `integration/` — ricx_parasol + VORP inventory snippets
- `documentation/BUILD_NOTES.md` — variant decisions + the reference
  breakdown mapping every visual element to its build feature
