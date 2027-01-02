# ADO Amethyst Rose Parasol — `ado_rose_parasol`

A custom parasol prop for RedM, built to plug into the **ricx_parasol**
script as a replacement (or addition) for the stock `p_parasol02x` model.
The parasol is procedurally modelled and painted: cream embroidered canopy
with big amethyst roses, gold rib tips, a cat-faced medallion on the crown
with a satin bow, ribbon tails and a leaf plume, and a cane handle clasped
by two little paws with gold toe bands.

> **Read the status box first.** The stream files are built and
> structurally verified offline. They have **not** been load-tested on a
> live RedM server yet, because no game build was available where this was
> made. First-launch fixes, if any are needed, are listed under
> ["If something looks wrong in game"](#if-something-looks-wrong-in-game).

## Status

| Part | State | Evidence |
|---|---|---|
| Drawable `stream/ado_parasol_08.ydr` (12 draw parts, `standard` shader) | **BUILT (offline-verified)** | Native RSC8 v162 writer; independent re-parse passes 112 checks — positions/UVs/indices round-trip exactly, shader params, bounds (`ado_rose_parasol_source/checks/verify_native.log`) |
| Textures `stream/ado_parasol_08.ytd` (diffuse/normal/specular 2048² atlas + tint palette + blank) | **BUILT (offline-verified)** | BC1 block counts match the game's formula exactly; dictionary ordering/hashes/SRVs verified by re-parse |
| Archetype `stream/ado_parasol_08.ytyp` (one DRAWABLE archetype) | **BUILT (offline-verified)** | RSC8 v3 meta file; schema records copied from the game's own RDR2 class definitions; all block/class/enum pointers verified by re-parse |
| Black in daylight (live tests) | **FIXED (2nd attempt) — needs live re-test** | Root causes: specular-map B=0 zeroed ambient occlusion (packing is R=metallic, G=roughness, B=AO — cloth now 0/~220/255), coincident canopy top/underside sheets z-fighting (underside offset 2.2 mm, hem re-profiled), rose petal back-sheet typo. The white vertex-COLOR stream from the first attempt is retained (matches reference FVF). Details in `../ado_rose_parasol_source/documentation/BUILD_NOTES.md` |
| Load in RedM via `ricx_parasol` | **PENDING LIVE TEST** | Patch snippets in `../ado_rose_parasol_source/integration/` |

## Install

1. Copy the `ado_rose_parasol` folder into your `resources` folder.
2. In `server.cfg`, start it **before** `ricx_parasol`:

   ```
   ensure ado_rose_parasol
   ensure ricx_parasol
   ```

3. Point `ricx_parasol` at the new model — see
   `../ado_rose_parasol_source/integration/ricx_parasol/README.md`
   (one-line config change, or an extra VORP item).
4. Add the inventory item (`parasol_amethyst_rose`) — snippet in
   `../ado_rose_parasol_source/integration/inventory/`.

## Files

| File | Contents |
|---|---|
| `fxmanifest.lua` | Resource manifest; registers the archetype (`DLC_ITYP_REQUEST`) |
| `stream/ado_parasol_08.ytyp` | `CMapTypes` with one `CBaseArchetypeDef`: model `ado_parasol_08`, texture dictionary `ado_parasol_08`, bbox/lod distances |
| `stream/ado_parasol_08.ydr` | Drawable, 12 geometries (canopy, crown, bow, ribbon tails, plume, shaft, finial, cat head, paws, hook band), collision bounds |
| `stream/ado_parasol_08.ytd` | `ado_parasol_08_ab` (diffuse), `_nm` (normal), `_ma` (specular/roughness), `_pal` (tint palette), `blank_mb` |

Editable source (Blender scene, texture painting, geometry builders and
the file writers) lives in `../ado_rose_parasol_source/`.

## Model orientation (for attach tweaks)

Model space: metres, origin at the handle grip, **+Z up the shaft** toward
the canopy, cat face toward **+Y**, cane hook curving toward **+X**.
Overall size ≈ 0.72 m canopy diameter × 1.37 m tall.

`ricx_parasol` attaches the prop with the stock rotation
`{-90.0, 0.0, 0.0}`, which was tuned for the stock `p_parasol02x`. If the
canopy ends up sideways or upside-down in game, adjust the `Attach`
rotation in the `ricx_parasol` config using the axes above (e.g. add
`90.0` to the X rotation, or set `{0.0, 0.0, 0.0}` to keep the shaft
vertical in model space).

## If something looks wrong in game

- **Textures swapped** (e.g. flat purple canopy): the `standard` shader
  texture slots map palette→diffuse→normal→specular→blank→detail. The
  slot order was resolved against a real prop's shader, but if your build
  disagrees, reorder `tex_names` in `../ado_rose_parasol_source/tools/build_prop.py`
  and rebuild.
- **Prop tilted after attaching**: see "Model orientation" above.
- **Model fails to load at all**: compare the `.ytyp` against a compiled
  reference (e.g. export the tipi archetype with Sollumz); the meta file
  was synthesised from the game's schema definitions (details in
  `../ado_rose_parasol_source/documentation/BUILD_NOTES.md`).
