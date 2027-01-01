# ADO Kawaii Cat Wand — `ado_cat_wand`

A custom magic-wand prop for RedM, built from a reference illustration
with the same native pipeline as the ADO parasols (`ado_parasol_08/09`):
soft-pink cat head with big glossy eyes, pink ears with a gold gem and
floating star, white feathered wings, a big pink satin bow with a
cream pearl centre and a tiny gold paw peeking out, a pink-and-white
candy-striped stick, a pink heart bead and a gold bell end.

> **Height: exactly 75 cm** (0.750 m from bell bottom to the highest
> point, verified in the built bounding box). Width across the wings
> ≈ 40 cm, depth ≈ 20 cm.

## Status

| Part | State | Evidence |
|---|---|---|
| Drawable `stream/ado_cat_wand_01.ydr` (7 draw parts, `standard` shader) | **BUILT (offline-verified)** | `ado_cat_wand_source/checks/verify_native.log` — 119 PASS; bbox z-span = 0.7500 m |
| Textures `stream/ado_cat_wand_01.ytd` | **BUILT (offline-verified)** | Painted atlas; specular B=255 on all islands (same lesson as the parasol daylight fix) |
| Archetype `stream/ado_cat_wand_01.ytyp` | **BUILT (offline-verified)** | Same schema records as the parasols |
| In-game look / attach | **PENDING LIVE TEST** | No RedM access in the build environment; previews in `../ado_cat_wand_source/previews/` are software renders (flat-shaded facets will look softer in game) |

## Install

1. Copy the `ado_cat_wand` folder into your `resources` folder.
2. In `server.cfg`: `ensure ado_cat_wand`
3. Spawn in your script:

   ```lua
   local model = GetHashKey("ado_cat_wand_01")
   -- place it standing upright (origin is the grip, 30 cm above the bell):
   local obj = CreateObject(model, x, y, z + 0.30, true, true, false)
   -- or attach it to a ped's hand with your wand/parasol script and
   -- adjust the offset so the hand meets the grip (model origin).
   ```

## Model orientation

- **+Z** along the stick toward the cat head; **face toward +Y**.
- Origin = intended hand grip, **30 cm above the bell bottom** and
  45 cm below the top (total height 75 cm).
- Standing the prop with zero rotation puts the cat on top and the
  bell at the bottom.

## Files

| File | Contents |
|---|---|
| `fxmanifest.lua` | Resource manifest; registers the archetype |
| `stream/ado_cat_wand_01.ytyp` | One DRAWABLE archetype: model + texture dictionary `ado_cat_wand_01` |
| `stream/ado_cat_wand_01.ydr` | Drawable: cat head, wings, bow, stick + heart bead, bell, ear gem + star, gold paw |
| `stream/ado_cat_wand_01.ytd` | `_ab` diffuse, `_nm` normal, `_ma` specular/roughness/AO, `_pal` palette, `blank_mb` |

Editable source (reference image, builders, painter, verifier,
previews, docs) is in `../ado_cat_wand_source/`.
