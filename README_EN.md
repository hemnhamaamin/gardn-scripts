# ADO Cat Pack 2 — `ado_cat_pack_2`

Twelve coat presets for the domestic cat ped **`a_c_cat_01`**
(JOAAT hash `0x573201B8`, decoded offline from the ped list):
Salt and Pepper, Bengal, Cinnamon, Ghost Black, Dilute Calico and Tuxedo —
each in a short and a fluffy version — plus three placeable props
(`ado_cat2_bowl`, `ado_cat2_post`, `ado_cat2_bed`).

> **Read the status box first.** This release is honest about what is
> finished and what is not. Nothing below is marked "verified live" unless
> the owner runs it on a RedM build 1491 server.

## Status (offline build; partial live test 2026-12-30)

| Part | State | Evidence |
|---|---|---|
| Coat albedo textures (12 × 512² BC1, full mip chains) | **BUILT** | Procedurally painted in `ado_cat_pack_2_source/coats/`; compiled to `stream/ado_cat2_coats.ytd` by a pure-Python RDR2 YTD writer ported from the published openRAGE layout rules; file parses back cleanly (`checks/inspection.log`) |
| Prop diffuse textures (bowl / post / bed) | **BUILT** | `stream/ado_cat2_bowl.ytd`, `ado_cat2_post.ytd`, `ado_cat2_bed.ytd` (same writer, parse-back OK) |
| Prop meshes (source) | **BUILT (source)** | Editable OBJ + PNG in `ado_cat_pack_2_source/props/` at the specified sizes |
| Outfit metadata (XML source, 3 vanilla + 12 new) | **BUILT (source)** | `ado_cat_pack_2_source/meta/a_c_cat_01.ymt.xml`, generated from the owner's exported vanilla template; vanilla outfits 0–2 preserved byte-for-byte at XML level |
| Outfit metadata (**binary `.ymt`**) | **BLOCKED** | See "Build status — what is blocked and why" |
| Prop binaries (`.ydr`, `.ytyp`) | **DONE (integrated)** | Compiled `.ydr` (RSC8 v162), four-map `.ytd` sets and a raw-XML `.ytyp` integrated from `hemnhamaamin/ado-cat-pack-2` and re-verified offline; archetypes registered via `DLC_ITYP_REQUEST`. Live spawn **PENDING LIVE**; props have no collision by design |
| Standalone load in RedM | **LOADS (owner-tested, b1491)** | Resource loads and `a_c_cat_01` spawns; needs the `rdr3_warning` manifest line (fixed in v2.0.1 — delete older copies without it). Presets 3–14 stay inert until the compiled `.ymt` is registered (BLOCKED above); prop archetypes are registered (live spawn **PENDING LIVE**); the 12 coats become selectable only with the compiled `.ymt` (in-game behaviour **PENDING LIVE**) |
| Cat Pack 1 v1.0.2 coexistence | **NOT TESTED** | Cat Pack 1 is not present in this repository; procedure below |
| Tester resource (`/adocat …`) | **BUILT (code)** | Syntax-checked Lua; runtime behaviour **PENDING LIVE** |

## Install (standalone)

0. If an older copy is already installed (e.g. a duplicate folder such as
   `ado_cat_pack_2 (1)`), delete it first — keep exactly one copy. Older
   copies lack the `rdr3_warning` line and fail to load on current RedM.
1. Copy the `ado_cat_pack_2` folder into your resource folder.
2. In `server.cfg` add exactly:
   ```
   ensure ado_cat_pack_2
   ```
   (folder name and start line match).
3. Restart the server (or `ensure ado_cat_pack_2` in the console). Clients
   download the streamed `.ytd` dictionaries automatically.

No framework, VORP, shop or database is required. The base pack contains
no gameplay scripts beyond one small client file that exposes an export
(see "Selecting a coat").

### Removal / restore

1. Remove the `ensure ado_cat_pack_2` line (or `stop ado_cat_pack_2`).
2. Delete the `ado_cat_pack_2` folder.
3. The game falls back to its own vanilla `a_c_cat_01` outfits (0–2) and
   ambient cats behave exactly as before this pack. No game files were
   modified: everything this pack adds lives inside its own folder.

## The twelve presets

Order below is the front-row presentation order. **Indices are the planned
positions in the ADO2 outfit array** (the three vanilla outfits keep
indices 0–2; ADO2 outfits were appended after them in the XML source).
They become the real numeric indices only when that XML is compiled to
the binary `.ymt` (currently BLOCKED — see below) and are marked
**planned / offline-derived, PENDING LIVE** everywhere in this pack.
Never guess an index from a screenshot; the authoritative mapping will be
regenerated from the compiled file when it exists (`checks/outfits.csv`
will be updated then).

| # (planned) | ADO key | Display name | Fur | Head drawable | Albedo texture (in `ado_cat2_coats.ytd`) | SLOD |
|---|---|---|---|---|---|---|
| 3 | `salt_short` | Salt and Pepper (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_salt_short_ab` | — |
| 4 | `salt_fluffy` | Salt and Pepper (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_salt_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 5 | `bengal_short` | Bengal (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_bengal_short_ab` | — |
| 6 | `bengal_fluffy` | Bengal (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_bengal_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 7 | `cinnamon_short` | Cinnamon (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_cinnamon_short_ab` | — |
| 8 | `cinnamon_fluffy` | Cinnamon (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_cinnamon_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 9 | `ghost_short` | Ghost Black (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_ghost_short_ab` | — |
| 10 | `ghost_fluffy` | Ghost Black (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_ghost_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 11 | `calico_short` | Dilute Calico (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_calico_short_ab` | — |
| 12 | `calico_fluffy` | Dilute Calico (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_calico_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |
| 13 | `tuxedo_short` | Tuxedo (Short) | short | `EIrDKDA_0x4EDA21A3` | `a_c_cat_01_head_ado2_tuxedo_short_ab` | — |
| 14 | `tuxedo_fluffy` | Tuxedo (Fluffy) | fluffy | `BuRZpAA_0xC6F111CB` | `a_c_cat_01_head_ado2_tuxedo_fluffy_ab` | `RgVWOBA_0xFFF69AE6` |

Shared by every outfit (unchanged vanilla assets, referenced by name/hash
in the metadata): body drawable `TzTWdGA_0xCC8D3D37` (eyes,
`a_c_cat_01_task_000_c0_000_*`), teeth/mouth drawable `FeQjTEA_0x477D98C6`
(`a_c_cat_01_teef_000_c0_000_*`), head normal/material
(`a_c_cat_01_head_000_c0_000_nm`, material `RDEMlXA_0x3AC11D65`) and the
fur-noise texture. No vanilla texture or binary is shipped in this ZIP;
those names resolve to the game's own dictionaries at runtime.

How the short/fluffy drawable choice was derived (offline evidence):
decoded YDD front-view widths are EIrDKDA 0.1504 m < dQvNnCA 0.1530 m <
BuRZpAA 0.1550 m, and the vanilla outfits pair EIrDKDA with no SLOD and
BuRZpAA with `RgVWOBA_0xFFF69AE6`. The narrowest/widest pairing is used
here and is **PENDING LIVE visual confirmation** (see the silhouette
preview in the source archive). The third head drawable (dQvNnCA) is not
used by ADO2 outfits.

Coat look summary (starting sRGB working values from the brief; final
tuning after the first live look): Salt — broken black marble, dark chest,
pale front legs. Bengal — honey-gold, open dark rosettes, cheek stripes,
foreleg bracelets. Cinnamon — warm red-brown, broad ivory bib, white
muzzle, short white toe caps. Ghost Black — near-black charcoal with
low-contrast smoke bars revealed by grazing light. Dilute Calico — ivory
base, asymmetric blue-grey cap and shoulder blanket, pale apricot islands.
Tuxedo — black jacket, white shirtfront shield, muzzle blaze, four white
socks, solid dark tail. Fluffy versions keep the same face/markings/paws
and add volume via the wider fur drawable plus longer texture streaks
(shape difference is visible in the silhouette preview).

## Selecting a coat

With a verified compiled `.ymt` installed, any compatible ped menu,
spawner or script can use:

```lua
-- export (returns true + preset info, or false + reason)
exports.ado_cat_pack_2:ApplyAdoCat(ped, 'bengal_fluffy')

-- or the event form
TriggerEvent('ado_cat_pack_2:apply', ped, 'bengal_fluffy')
```

`ApplyAdoCat` only dresses the ped you pass in. It validates that the ped
is an `a_c_cat_01` cat and that the key exists, then calls the outfit
preset native (`_EQUIP_META_PED_OUTFIT_PRESET`, `0x77FF8D35EEC6BBC4` —
research lead from the brief; **verify signature/result live** before
relying on it in production). It never changes the player model and never
retargets ambient cats.

### Test helper (separate resource, not in the production start path)

`ado_cat_pack_2_tester` is a standalone test resource. Grant access in
`server.cfg`:

```
add_ace group.admin adocat.test allow
add_principal identifier.<your-license> group.admin
```

Start it only while testing (`ensure ado_cat_pack_2_tester`), then:

```
/adocat list                       show keys and the planned mapping
/adocat show bengal_short          spawn (or re-dress) one test cat
/adocat show bengal_fluffy         switch the same cat to its pair
/adocat lineup short               six short coats in reference order
/adocat lineup fluffy              six fluffy coats in reference order
/adocat pair ghost                 Ghost Black short + fluffy together
/adocat props                      place the three props once
/adocat clear                      remove only the tester's entities
```

Spawning is server-checked against the `adocat.test` ACE; `/adocat clear`
and cleanup on resource stop only ever delete entities this tester created.

## Props

| Prop | Size (source mesh) | Texture in release | Binary status |
|---|---|---|---|
| `ado_cat2_bowl` | Ø 18.2 cm × 5.2 cm, real hollow interior | `stream/ado_cat2_bowl.ytd` (ab/nm/ma/mb) | `.ydr` + archetype **DONE** (integrated; live spawn PENDING LIVE) |
| `ado_cat2_post` | 36 cm square foot × 58 cm high, sisal-wrapped post | `stream/ado_cat2_post.ytd` (ab/nm/ma/mb) | `.ydr` + archetype **DONE** (integrated; live spawn PENDING LIVE) |
| `ado_cat2_bed` | 56 × 43 × 11 cm oval cushion, raised rim, central hollow | `stream/ado_cat2_bed.ytd` (ab/nm/ma/mb) | `.ydr` + archetype **DONE** (integrated; live spawn PENDING LIVE) |

Editable sources (OBJ + PNG + bounds) are in
`ado_cat_pack_2_source/props/`. Props are independent of the cats and of
any pet script; no feeding/scratching/sleeping gameplay is required (or
provided) to use them once exported.

## Using this alongside Cat Pack 1 v1.0.2

**Status: NOT TESTED** — Cat Pack 1 is not present in this repository, so
its installed version and metadata ownership could not be checked here.
Procedure when you test it:

1. Confirm the installed Cat Pack 1 really is v1.0.2 and note which
   resource registers its cat metadata (`PED_METADATA_FILE`). Two
   resources must not both register a metadata file for the same ped:
   start order does **not** merge outfit lists — the later registration
   wins and the earlier pack's presets silently break.
2. Standalone mode (this pack only): `ensure ado_cat_pack_2`, Cat Pack 1
   stopped. Vanilla outfits 0–2 plus ADO2 3–14 are selectable.
3. Combined mode: build **one** combined `a_c_cat_01.ymt` whose outfit
   array is [vanilla 0–2, Cat Pack 1 presets in their original order,
   ADO2 presets] from both packs' editable XML sources, register that
   single file from one resource, and stop the other pack's metadata
   registration. Regenerate the index table from the compiled combined
   file — never reuse numbers from either standalone build.
4. Never ship one creator's pack inside the other's ZIP, and never make
   clients depend on another pack's assets. After combining, re-check
   that every Cat Pack 1 preset still resolves to its original cat
   (the live checklist below has this step).

## Build status — what is blocked and why

Last successful stage: **texture generation + RDR2 YTD compilation +
offline verification** (see `checks/`). One export step remains — the ped metadata
`.ymt` — and it needs a toolchain that is not available in the offline sandbox
(no Rust/.NET, no Blender/Sollumz, no CodeWalker, and the sandbox proxy
blocks release-binary downloads — only source repositories are reachable).
The exact files to deliver, the texture-set options for the `.ymt`, and
the manifest registration snippet are listed in
`ado_cat_pack_2_source/meta/MISSING_ASSETS.md`; the owner's live-test
checklist (build 1491) is `ado_cat_pack_2_source/meta/CAT_TODO.md`:

1. **Binary `.ymt` (outfits).** The owner's exported template binaries
   (`mycat/6`, `mycat/7`) do **not** follow the standard PSO section
   layout (`PSIN` sits at offset 8 behind an 8-byte prefix and the
   `PMAP`/`PSCH`/`PSIG`/`CHKS` markers are not at section-aligned
   offsets), so the standard readers (openRAGE `pso.rs`) reject them.
   Their XML exports are complete, however, and `build_ymt_xml.py`
   generates the ADO2 XML from them. To finish: compile
   `meta/a_c_cat_01.ymt.xml` with a working RDR2 Meta/PSO writer
   (openRAGE from source, or CodeWalker) using the template as schema
   donor, save as `stream/a_c_cat_01.ymt`, register
   `data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'` in
   `fxmanifest.lua`, then regenerate `checks/outfits.csv` from the
   compiled file and update the index table above.
2. **Prop `.ydr` + shared `.ytyp` — DONE (v2.1.0).** Compiled drawables
   (`ado_cat2_bowl/post/bed.ydr`, RSC8 v162), their four-map texture
   dictionaries and `ado_cat2_props.ytyp` (raw-XML archetypes with bounds
   taken from the `.ydr` headers) were integrated from the owner's
   `hemnhamaamin/ado-cat-pack-2` repository and re-verified offline
   (`checks/`). The archetypes are registered with `DLC_ITYP_REQUEST`.
   Caveats: if a build rejects the raw-XML `.ytyp`, open it in CodeX/
   CodeWalker's YTYP editor and save a compiled `.ytyp` over it; and the
   drawables carry **no collision** (decorative). Live spawn, ground
   pivot, orientation and scale against a cat are **PENDING LIVE**.

Until that step is done, do not expect `/adocat show` to change a
cat's coat in game (the vanilla 3-outfit set is still loaded), and do not
treat any screenshot of Pack 1 as evidence for this pack.

## Source archive & rebuilding

`ado_cat_pack_2_source.zip` contains everything needed to rebuild and
tune: painted coat PNGs + atlas region map (`coats/`), prop OBJs/PNGs
(`props/`), outfit XML (`meta/`), rig notes (`rig/`), previews
(`previews/`, all labelled source previews — none are live screenshots),
checks, and the generator scripts (`tools/`).

Rebuild (Python 3.11, Pillow, NumPy, texture2ddecoder):

```
cd ado_cat_pack_2_source/tools
python3 build_coats.py     # 12 coat PNGs from the vanilla island mask
python3 build_props.py     # prop OBJs + PNGs
python3 build_ymt_xml.py   # 15-outfit XML (3 vanilla + 12 ADO2)
python3 build_stream.py    # stream/*.ytd (BC1, parse-back checked)
python3 build_previews.py  # contact sheets, silhouettes, prop renders
python3 verify.py          # checks/*.csv + inspection.log, ZIP audit
```

Toolchain used offline: Python 3.11.2, Pillow 13.0.0, NumPy 2.4.6,
texture2ddecoder (pip), gcc 12 (present, unused). YTD layout rules were
ported from the published openRAGE Rust sources (Two-Play/openRAGE);
the writer itself is new Python in `tools/ytd_writer.py`.

Coordinates/conventions: prop OBJs are Z-up metres with the pivot at
floor centre; the cat YDD bind pose has its origin mid-body
(z range −0.202…0.225 m) — the preview renderer handles this explicitly.
Texture names are ADO2-namespaced (`a_c_cat_01_head_ado2_<key>_ab`,
`ado_cat2_<prop>_ab`) so they cannot collide with vanilla or Cat Pack 1.

## Offline checks

Run `python3 verify.py` (in `ado_cat_pack_2_source/tools/`). It reopens
every shipped stream file, identifies its type, parses the YTD structure
and texture table back, checks the XML outfit list and Lua syntax,
recomputes SHA-256 for every file, and audits the release ZIP against
the tree. Outputs:

- `ado_cat_pack_2/checks/stream_files.csv` — path, type, bytes, SHA-256, state (new files marked `NEW`)
- `ado_cat_pack_2/checks/outfits.csv` — the mapping table above in CSV form
- `ado_cat_pack_2/checks/rig_materials.csv` — drawables, shaders, textures, bones, bounds from the decoded YDD
- `ado_cat_pack_2/checks/inspection.log` — human-readable run log with the exact commands

States used: `PASS`, `FAIL`, `BLOCKED`, `N/A`, `PENDING LIVE`. Offline
checks prove structure and references only. Motion, rendering, outfit
selection and coexistence are **PENDING LIVE** until observed in game.

## Live test checklist for the owner (RedM build 1491)

Leave every item unchecked until actually performed. On failure record:
preset key, outfit ID, resource versions, time of day, nearby entities,
exact repro steps, and the verbatim client/server error.
(The working copy of this checklist, updated with the 2026-12-30 live
findings — `rdr3_warning`, the 3-argument preset call, the preset-count
diagnostic, single-`PED_METADATA_FILE` rule — is
`ado_cat_pack_2_source/meta/CAT_TODO.md`.)

- [ ] Before starting the resource, record the original cat presets and a sample of naturally spawned animals.
- [ ] Start the standalone resource with no previous cat pack. Check logs for metadata, texture, rig, model and streaming errors.
- [ ] Select each of the twelve appearances explicitly. Confirm the matching fur, face, paws, eyes and tail. Verify no crash, no default fallback and no missing or invisible body.
- [ ] Compare short and fluffy side by side for each coat. Check hair volume at the cheeks, chest and tail, then compare the same markings during movement.
- [ ] Walk, run, turn, sit, blink and rest. Inspect all paws, eyes, muzzle, shoulders and tail. Watch for holes, sliding feet, collapsing joints and detached hair.
- [ ] Check noon, overcast shade, a warm interior and night point lights. Compare the two black coats and the two high-contrast black-and-white patterns. Check the palest fur for lost detail.
- [ ] Move toward and away from the group through all LOD changes. Check hair flicker, muzzle shape, disappearing fur, culling and reappearance.
- [ ] Place all three accessories on a flat surface. Check scale, orientation, clipping, collision and cleanup.
- [ ] Test outfit switching on the same cat. Reconnect, stream out and back in, restart the test helper and check the result on a second client where networked.
- [ ] Check original cats and normal ambient appearances again. Test the combined installation separately when available. Verify that older presets still resolve to their original cats.
- [ ] Remove test entities, stop the add-on and restore the baseline. Confirm unrelated animals remain intact.

## Troubleshooting

- **`/adocat` says permission denied** — grant the `adocat.test` ACE (above) and restart the resource.
- **Cat spawns but coat does not change** — expected until the compiled `stream/a_c_cat_01.ymt` is registered (see Build status). The tester and the `ApplyAdoCat` export now report the ped's real outfit-preset count via `GetNumOutfitPresets`: `3` means only the vanilla set is loaded (no `.ymt` registered), `15` means the ADO2 metadata registered. Visual confirmation is PENDING LIVE.
- **Cat looks vanilla / default fallback** — same cause: no compiled ADO2 metadata loaded yet.
- **Missing texture (checkerboard/pink)** — confirm `ado_cat2_coats.ytd` is inside `ado_cat_pack_2/stream/` and the resource is started before joining; texture names in the outfit must match `checks/outfits.csv` exactly (case-insensitive).
- **Two cat packs started together** — see the coexistence section: only one `PED_METADATA_FILE` registration for `a_c_cat_01` may be active.

## Credits & rights

ADO Cat Pack 2 by ADO. Built from the brief's written descriptions and
the owner's own exported `a_c_cat_01` reference files (used as rig/UV
reference only). No Rockstar game textures, models or binaries are
shipped in this release; vanilla assets are referenced by name/hash and
resolved from the game at runtime. YTD/RSC8 layout rules follow the
published openRAGE documentation/source (Two-Play/openRAGE).
