# ADO Lavender Lace Parasol — `ado_lavender_parasol`

A custom parasol prop for RedM, built to plug into the **ricx_parasol**
script as a replacement (or addition) for the stock `p_parasol02x`
model, alongside its sister model `ado_parasol_08` (Amethyst Rose).

Procedurally modelled and painted from a reference illustration: pale
lilac canopy with a broad white lace border and scalloped edge, gold
embroidered vines, leaves and sparkle stars, soft pink roses, slender
gold ribs over the cloth, an oversized lavender satin bow with long
flowing ribbon tails at the crown, a polished gold shaft, and the
signature purple cat clinging to the handle — enamel body and curled
tail forming the hook, pink star gem at the tail tip.

> **Honest notes:** the reference fabric is semi-sheer; this in-game
> version renders the canopy and ribbons as pale opaque lace/satin
> (the proven, safe material route). The stream files are built with
> the same native writer pipeline as `ado_parasol_08` and pass the
> same structural verifier offline, but this variant has **not yet
> been live-tested in RedM**. First test: overhead view in daylight.

## Status

| Part | State | Evidence |
|---|---|---|
| Drawable `stream/ado_parasol_09.ydr` (12 draw parts, `standard` shader) | **BUILT (offline-verified)** | `ado_lavender_parasol_source/checks/verify_native.log` — 124 PASS; decoded specular B=255 on all cloth (the `ado_parasol_08` daylight-black lesson applied from the start) |
| Textures `stream/ado_parasol_09.ytd` | **BUILT (offline-verified)** | BC1 formats/mips as 08; lavender atlas painted by `paint_textures.py` |
| Archetype `stream/ado_parasol_09.ytyp` | **BUILT (offline-verified)** | Same schema records as 08 |
| Load in RedM via `ricx_parasol` | **PENDING LIVE TEST** | Patch snippets in `../ado_lavender_parasol_source/integration/` |

## Install

1. Copy the `ado_lavender_parasol` folder into your `resources` folder.
2. In `server.cfg`, start it **before** `ricx_parasol`:

   ```
   ensure ado_lavender_parasol
   ensure ricx_parasol
   ```

3. Point `ricx_parasol` at the new model — see
   `../ado_lavender_parasol_source/integration/ricx_parasol/README.md`
   (one-line config change, or an extra VORP item `parasol_lavender_lace`).
4. Add the inventory item — snippet in `../ado_lavender_parasol_source/integration/inventory/`.

## Files

| File | Contents |
|---|---|
| `fxmanifest.lua` | Resource manifest; registers the archetype (`DLC_ITYP_REQUEST`) |
| `stream/ado_parasol_09.ytyp` | One DRAWABLE archetype: model `ado_parasol_09`, texture dictionary `ado_parasol_09` |
| `stream/ado_parasol_09.ydr` | Drawable, 12 geometries (canopy, rib tips/gold ribs, crown, bow, long ribbon tails, bow plume loops, shaft, finial, cat on handle, paws, hook band) |
| `stream/ado_parasol_09.ytd` | `ado_parasol_09_ab` (diffuse), `_nm` (normal), `_ma` (specular/roughness/AO), `_pal` (tint palette), `blank_mb` |

Editable source lives in `../ado_lavender_parasol_source/` (reference
image, geometry/texture builders, writers, verifier, previews, docs).
The `.blend`/Blender previews from the 08 pipeline were not regenerated
for this variant (no Blender in the build environment); the PNG
previews in `../ado_lavender_parasol_source/previews/` are rough
software renders for shape/colour checking only.

## Model orientation

Identical axes/dimensions/attach assumptions to `ado_parasol_08`:
metres, origin at the handle grip, +Z up the shaft, cat face toward
+Y, cane hook curving toward +X. Keep the stock ricx_parasol attach
rotation to start with. The long ribbon tails hang on the +X/+Y side
and reach ~0.49 m below the canopy rim — check they clear the
character's head/shoulders at the stock attach offsets.
