# Build notes — ado_parasol_08 native stream files

How `ado_parasol_08.ydr/.ytd/.ytyp` were produced, which references the
formats follow, and what is still assumed rather than proven. The files
are **structurally verified offline** (see `../checks/verify_native.log`,
112 passing checks) but have **not been load-tested in RedM** — no game
build was available in the build environment.

## Pipeline

1. `tools/parasol_geom.py`, `parasol_part_builders.py`,
   `parasol_assemble.py` — procedural geometry (12 draw parts), one
   shared 2048² texture atlas with 31 UV islands.
2. `tools/paint_textures.py` — paints diffuse/normal/specular atlas maps
   (PNG + standalone DDS in `../source/textures/`).
3. `tools/build_prop.py` — assembles parts + textures and emits the three
   stream files into `../../ado_rose_parasol/stream/`.
4. `tools/verify_native.py` — independent re-parse of the emitted files
   (no writer internals trusted): shader params, vertex round-trip,
   bounds, dictionary ordering/hashes/SRVs, meta blocks/classes/enums.
5. `tools/make_blend.py` — editable Blender scene
   (`../source/blender/ado_parasol_08.blend`) + preview renders
   (`../previews/`). In the original sandbox this needed the pip `bpy`
   wheel with stub GL/X11 libs (`LD_LIBRARY_PATH=/tmp/stublibs`); in real
   Blender just run it in the Scripting workspace.

## Format references used

Binary layouts were taken from the open-source RedForge project
(`formats/ydr`, `formats/ytd`, `formats/meta`, `formats/bounds`,
`rsc8/writer`) and cross-checked field-by-field against a real shipped
prop (`da_tipi_blanket01`, a RedM tipi blanket prop):

- **YDR** — RSC8 version 162. One `standard` shader cloned from the real
  prop (name hash `0xBCF03FC1`, 1 cbuffer / 6 textures / 38 params,
  512-byte cbuffer with the real prop's default values, 4 copies).
  Non-interleaved vertex buffers: POSITION float3, NORMAL/TANGENT DEC3N,
  TEXCOORD float2 (stride 28). Smooth normals/tangents are averaged per
  (position, normal-group) so seams stay crisp. External textures
  (ShaderGroup TXD pointer null) — the `.ytd` loads by archetype name.
- **YTD** — RSC8 version 2, TextureDictionary of 5 textures sorted by
  JOAAT name hash. BC1 block counts use the game's formula
  (verified against the reference file: e.g. 2048²/10 mips = 349696
  blocks). `vft` fields use RedForge's defaults
  (`TextureBase 0x1409100B0`, SRV `0x140910080`); the reference file
  zeroes them — if a future game build objects, zero the two constants
  in `tools/ytd_writer.py` and rebuild.
- **YTYP** — RSC8 version 3 meta file (`PRD0`, root block 1). The
  `.ytyp` is a compiled meta file, **not** XML (the reference tipi
  `.ytyp` happens to be XML source, useful only for field values).
  Class/enum schema records are copied from the game's RDR2 schema
  definitions (`CMapTypes`, `CBaseArchetypeDef`, `eAssetType`),
  including the `0x100` item-descriptor entries. Hash fields store
  `joaat(name)`; empty strings stay 0.
- **Texture slot order** in the `standard` shader was resolved by
  hashing candidate parameter names and matching the reference prop's
  param-name hashes: tintpalette → diffuse → bump(normal) →
  specular → specular2 → detail. Our slots: palette, `_ab`, `_nm`,
  `_ma`, `blank_mb`, `None` (detail array stub).

## Black-in-daylight fix (user-tested in RedM)

First live test: the parasol rendered almost completely black in
daylight, with correct colours only up close to a light source at night.
Diagnosis (tools/diag_shading.py, tools/diag2.py) found three defects:

1. **Missing vertex-COLOR stream (main cause).** The writer emitted
   stride-28 buffers (pos/normal/tangent/UV), dropping the COLOUR stream
   the reference prop carries (stride 32). The `standard` shader's
   ambient/AO term reads vertex colour; with the stream absent that term
   came out black, so the prop was black wherever ambient lighting
   dominates (daylight, shade) and only showed its albedo under direct
   point light at night. Fix: white COLOUR stream restored
   (slot 24, format 28), exactly matching the reference FVF.
2. **Specular map cloth values wrong.** Default/spec entries had
   R≈110–150, G≈140–210 — mirror-glossy under the R=F0 reading, and
   would be half-metallic under the R=metallic reading. Cloth repainted
   to values that are correct under either convention: R low (12–18),
   G high (205–238), B=0; metals kept R/B high with low G.
3. **Rim hem wound inward.** The lathed rolled hem at the canopy edge
   faced inward (mean radial dot −0.785). Profile order reversed in
   `build_canopy`; now +0.784.

Verified not at fault (offline audits): canopy top/bottom sheet
winding, DEC3N normal/tangent encoding, tangent handedness, texture
slot order, cbuffer defaults (cloned from the reference prop).

After the fix: `verify_native.py` passes 124 checks (stride 32, white
vertex colours asserted per geometry). Still needs a live re-test in
RedM to confirm daylight appearance.

Note: `../source/blender/ado_parasol_08.blend` and `../previews/`
predate this fix (the packed specular texture inside the `.blend` is
the old gloss-heavy one; geometry differs only in the hem winding,
which Cycles' double-sided rendering hides anyway). Regenerate both
with `make_blend.py --render` in a real Blender install.

## Assumptions / unverified points

- **Live load untested.** Pointer structures follow RedForge + the
  reference file, but only a real RedM launch proves the game accepts
  the files. Most likely first-launch issues: attach orientation
  (model axes vs stock `p_parasol02x` — see the resource README) and,
  less likely, meta class/enum emission order in the `.ytyp`
  (synthesised from schema + MetaWriter rules, not diffed against a
  compiled reference `.ytyp`).
- **Specular map channels** follow the `standard` shader convention
  R = F0, G = roughness, B = metallic, A = 255. If gold parts look
  too dull/shiny in game, adjust the specular painting
  (`paint_specular` in `paint_textures.py`).
- **Rose petals are open shells.** Petal front/back sheets are stitched
  only along selected edges (448 directed-edge mismatches remain at
  petal joins). At normal viewing distance the roses read as closed
  stylised blooms; extreme close-ups may show hairline seams. Closing
  them properly means reworking the petal sheet stitching in
  `parasol_geom.py`.
- **Collision** is a single composite box around the whole prop — fine
  for a hand-held parasol.
