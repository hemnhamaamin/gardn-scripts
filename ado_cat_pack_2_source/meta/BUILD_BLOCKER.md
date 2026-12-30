# BUILD STATUS — read this before opening `stream/`

`stream/` holds **eight files**: seven compiled RDR2 resources (four texture
dictionaries, three prop drawables) plus `ado_cat2_props.ytyp` in its raw XML
form. Two files are still missing because they need the game itself:
`a_c_cat_01.ydd` and the ped metadata `.ymt`.

Everything below is verified by reading the bytes, not by trusting the build:

```bash
python3 source/tools/check_stream_files.py --dir ado_cat_pack_2/stream
python3 source/tools/finalize_stream.py                 # table + manifest plan
python3 source/tools/finalize_stream.py --write          # wire fxmanifest.lua
```

## Status

| Stage | State |
| --- | --- |
| Coat art (albedo, normal, packed, iris, cornea) | DONE — 2048² masters + 1024/512 shipping DDS |
| Fur control maps (12) | DONE |
| Prop geometry (3 props, UVs, bounds, pivots, collision) | DONE |
| Prop material sets (4 maps each, profile `_mb`) | DONE |
| Appearance table, selector, exports | DONE — 50/50 offline assertions |
| Test helper (`/adocat …`) | DONE — refuses cleanly while indices are unresolved |
| Compressed texture set (BC1/BC3 DDS + mips) | DONE — 54 files, verified by decode |
| Prop drawables (`.ydr`, 3) | DONE — RSC8 v162, read back and checked |
| Texture dictionaries (`.ytd`, 4) | DONE — RSC8 v2, 42 + 4 + 4 + 4 textures |
| **Prop archetypes (`.ytyp`)** | **RAW XML — 3 archetypes, wired with `DLC_ITYP_REQUEST`** |
| **Index decode + manifest wiring** | **TOOLED — `decode_ymt.py`, `apply_indices.py`, `finalize_stream.py`** |
| **Skinned cat components (`.ydd`)** | **BLOCKED — needs the vanilla skeleton** |
| **Ped outfit metadata (`.ymt`)** | **BLOCKED — needs a vanilla file as template** |

## The `.ytyp`: why it is raw XML

`source/tools/make_ytyp.py` writes `ado_cat2_props.ytyp` as an XML `CMapTypes`
document with the three archetypes (`ado_cat2_bowl`, `ado_cat2_post`,
`ado_cat2_bed`), using Disquse's RedM template shape and taking `bbMin/bbMax/
bsCentre/bsRadius` straight out of the compiled `.ydr` headers — so the
archetype describes exactly what the drawable contains.

There is no offline compiler for it. openRAGE's RDR2 meta writer rebuilds a
file *from its own XML* and needs the original binary as a layout template
(`crates/rage-formats/src/meta/write_rdr2.rs` says so in its first lines). With
no template file available here, a compiled `.ytyp` cannot be produced by this
repository. The raw XML form is the documented alternative: RedM parses an
XML-content `.ytyp` when the extension is `.ytyp`. If a given build does not
register the archetypes, open the file in CodeWalker's RDR2 YTYP editor and
save it — that is the whole job, three items, nothing to retype.

`fxmanifest.lua` already carries:

```lua
files { 'stream/ado_cat2_props.ytyp' }
data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2_props.ytyp'
```

If your build rejects the raw form, run `finalize_stream.py --write
--disable-ytyp` and compile the `.ytyp` first. **The props have no collision**
(the `.ydr` files carry none), so they are decorative: a cat can walk through
them. Collision needs a physics dictionary, which is a separate asset type.

## The two files that need the game

1. **`a_c_cat_01.ydd`.** A skinned appearance is a derivative of the model's
   own skeleton: bone order, named bone IDs, bind pose, inverse bind matrices,
   weight palette and part relationships all come from it. Twelve variations
   cannot be invented; they must be authored against that skeleton in Blender
   (Sollumz) using the atlas plan in `export_inputs/meshes/atlas_layout.json`
   and the DDS set already shipped here.
2. **The ped metadata `.ymt`.** It is a structure-described binary. Two limits
   meet: `peds.ymt` describes thousands of peds and only the shipped file
   describes `a_c_cat_01` (0x573201B8) with its vanilla presets 0–2; and the
   RDR2 writer needs the original as template. So the pack cannot ship a
   self-contained `.ymt` — it ships a **procedure** instead: merge the twelve
   presets into your own `peds.ymt` (or a copy named `ado_cat2_cat.ymt`), keep
   presets 0–2 byte-identical, and there must be exactly one metadata owner
   (`docs/COEXISTENCE.md`).

## The indices: never guessed, decoded

`data/ado_cat2_outfits.lua` keeps `index_standalone = nil` until real numbers
exist, and the selector refuses to run on a nil index. The chain that fills
them is shipped and tested:

```bash
# 1. evidence: every place our twelve names occur, with the numbers around them
python3 source/tools/decode_ymt.py --dump peds.ymt.xml

# 2. a human confirms one integer per key, then it is written + applied
python3 source/tools/decode_ymt.py --dump peds.ymt.xml \
    --map salt_short=3,salt_fluffy=4,bengal_short=5,... \
    --ymt ado_cat_pack_2/stream/ado_cat2_cat.ymt --apply
```

`decode_ymt.py` has no mode that picks an index by itself — it prints the
numbers it found and waits. `apply_indices.py` refuses a table that is
incomplete, has duplicates, or touches the vanilla range 0–2, then regenerates
`ado_cat2_outfits.json`, `ado_cat2_presets.json` and `checks/outfits.csv` from
it. `finalize_stream.py` will not activate `PED_METADATA_FILE` until that record
exists — a resource cannot claim metadata it has not decoded.

## What the block does *not* affect

* The base game's cats — untouched. `a_c_cat_01` keeps its own presets 0–2.
* Cat Pack 1 v1.0.2 — untouched; nothing from another creator is shipped here.
* The accessory collection — untouched.
* The prop art — finished; drawables, textures and archetypes all shipped.

## Finish it

`docs/BUILD.md` has the ordered steps and the exact commands; the build chain
for every shipped binary is in `MAKING_THE_STREAM.md`.
