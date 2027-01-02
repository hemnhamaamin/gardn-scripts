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
daylight (~95% of the canopy), with the correct cream/floral colours
only under a nearby lantern at night, and tiny disconnected coloured
fragments showing through the black in daylight.

A first fix attempt (ea87260) restored the missing white vertex-COLOR
stream (stride 28→32, matching the reference prop — kept, it is
correct), reversed the inward rim hem, and *claimed* a cloth-safe
specular repaint — but that repaint only changed the atlas background
fill, never the canopy island (still R110/G185/B0 in the shipped
texture), and the live re-test still failed identically. The second
investigation (final exported YDR/YTD re-parsed and compared against
working native-style props, da_props tipi/wikup blankets) found the
real root causes:

1. **Specular map B channel = 0 (main cause).** The RDR2 `standard`
   material map packing is R = metallic, G = roughness, B = ambient
   occlusion (verified: native fabric `_ma` textures e.g.
   `col_tarp02_ma` decode to ≈(0, 235, 255); SixNG/RedForge unpack
   R=metal/G=rough). Our atlas had B=0 on every cloth island, zeroing
   the ambient term — black in daylight/shade, visible only under a
   direct point light. Cloth also had R≈110–150 (half-metallic).
   Fix in `paint_textures.py` SPEC table: cloth R=0, G=205–238,
   B=255; metals R≈235–245, G≈55–75, B=255; gems dielectric
   (0, 55–70, 255). `blank_mb` now matches the game's placeholder
   (0, 0, 127) instead of black.
2. **Coincident canopy sheets z-fighting.** Top and underside canopy
   sheets occupied *identical* positions (6,019 duplicate-triangle
   pairs). With equal depth the down-facing underside sheet wins most
   fragments, and (per cause 1) renders pure black from above; the
   up-facing sheet pokes through only in tiny disconnected fragments —
   exactly the reported symptom. The lantern at night lights the
   down-facing sheet directly, hence the sudden correct colours.
   Fix: underside sheet offset 2.2 mm below the top sheet, rim hem
   re-profiled as a bead bridging both sheet edges
   (`build_canopy`). Rose petal and leaf back sheets get the same
   1.2 mm offset (`parasol_geom.rose/leaf`).
3. **Rose petal back-sheet typo.** `rose()` back-sheet quad passed
   `bidx[i][j+1]` twice, so every second back triangle was a reversed
   duplicate of the first and half the petal backs were missing.
   Fixed to `bidx[i+1][j]`.

Verified not at fault (final-asset audits vs reference props): global
winding/normal convention (dot(vertexN, faceN) ≈ +0.95–0.99 in both
ours and the reference), DEC3N encode (byte-identical algorithm to
RedForge `FloatUtil`), FVF slot layout/offsets, shader cbuffer
defaults (match reference by parameter name), texture slot order,
YTD formats/block counts.

After the fix: `verify_native.py` passes 124 checks; final-YDR audit
shows canopy duplicate triangles 6019 → 54 (remaining are sub-mm
pole/degenerate tris), canopy boundary edges 6.8% → 3.0%, decoded
`_ma` now (R≈0–15 cloth, G≈211, B=255). **Still needs the user's live
RedM re-test** (daylight overhead view is the decisive case) — this
build is offline-verified only.

Note: `../source/blender/ado_parasol_08.blend` and `../previews/`
predate this fix (old specular packing inside the `.blend`; geometry
differs by the sheet offsets/hem profile/petal fix, which Cycles'
double-sided rendering mostly hides). Regenerate both with
`make_blend.py --render` in a real Blender install.

## Assumptions / unverified points

- **Live load confirmed** (user-tested in RedM): the files load,
  spawn and attach correctly; only the daylight material defect above
  remained. The corrected build still needs a live re-test.
  Pointer structures follow RedForge + the reference file.
- **Specular map channels** follow the verified `standard` shader
  convention R = metallic, G = roughness, B = ambient occlusion,
  A = 255. If gold parts look too dull/shiny in game, adjust the
  specular painting (`build_specular` in `paint_textures.py`).
- **Rose petals are open shells.** Petal front/back sheets are stitched
  only along selected edges (448 directed-edge mismatches remain at
  petal joins). At normal viewing distance the roses read as closed
  stylised blooms; extreme close-ups may show hairline seams. Closing
  them properly means reworking the petal sheet stitching in
  `parasol_geom.py`.
- **Collision** is a single composite box around the whole prop — fine
  for a hand-held parasol.
