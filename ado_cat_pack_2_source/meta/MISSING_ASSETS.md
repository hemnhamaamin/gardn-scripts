# ADO Cat Pack 2 — asset status: props DONE, one file remains (the `.ymt`)

Updated 2026-12-30 (v2.1.0). Offline verification:
`python3 ado_cat_pack_2_source/tools/verify.py` (see `ado_cat_pack_2/checks/`).

## DONE and integrated — props (from `hemnhamaamin/ado-cat-pack-2`)

These were found in the owner's `ado-cat-pack-2` GitHub repository
(`stream/`) and copied into `ado_cat_pack_2/stream/`, then re-verified
offline (RSC8 headers, YTD parse-back, archetype names/bounds):

| File | What |
|---|---|
| `ado_cat2_bowl.ydr` / `ado_cat2_post.ydr` / `ado_cat2_bed.ydr` | compiled prop drawables (RSC8 v162), sizes per spec |
| `ado_cat2_bowl.ytd` / `ado_cat2_post.ytd` / `ado_cat2_bed.ytd` | four maps each (`_ab/_nm/_ma/_mb`) |
| `ado_cat2_props.ytyp` | three archetypes (`ado_cat2_bowl/post/bed`), **raw XML**, bounds from the `.ydr` headers |
| `ado_cat2_cat.ytd` | 42 full coat textures (Option B set, see below) |

Registered in `fxmanifest.lua`:
```lua
files { 'stream/ado_cat2_props.ytyp' }
data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2_props.ytyp'
```
Caveats: the `.ytyp` is raw XML — if a build does not register it, open it
in CodeX/CodeWalker's YTYP editor and save a compiled `.ytyp` over it.
The drawables carry **no collision** (decorative). Live spawn/pivot/scale
test is still **PENDING LIVE** (`/adocat props` in the tester).

## Still missing — ped metadata `.ymt` (the one remaining file)

The 12 coats become selectable only with compiled ped metadata. Two routes
— pick ONE:

### Option A (simpler, try first) — standalone `a_c_cat_01.ymt`, no new `.ydd`
- Source XML already built: `meta/a_c_cat_01.ymt.xml` (v7 layout) and
  `meta/a_c_cat_01.ymt.v6.xml` (v6 layout). 15 outfits: vanilla 0–2
  preserved, ADO2 appended 3–14 (salt, bengal, cinnamon, ghost, calico,
  tuxedo × short/fluffy), reusing the vanilla drawables
  (short `EIrDKDA_0x4EDA21A3`; fluffy `BuRZpAA_0xC6F111CB` + SLOD
  `RgVWOBA_0xFFF69AE6`), head albedo `a_c_cat_01_head_ado2_<key>_ab`
  from the shipped `ado_cat2_coats.ytd`.
- Convert in CodeX (RedM): open the XML's folder in RPF Explorer, Edit
  mode ON, **Edit > Import XML** → binary `a_c_cat_01.ymt`. (CodeWalker
  on FiveM is not needed; CodeX is the RedM tool.)
- Round-trip check: export the binary back to XML in CodeX; confirm
  15 outfits and the ADO2 albedo names survived.

### Option B (full texture set) — new drawables + merged `peds.ymt`
- Follow `docs/BUILD.md` in `hemnhamaamin/ado-cat-pack-2`: duplicate the
  vanilla `a_c_cat_01.ydd` drawables 12× with the `ado_cat2_<coat>_*`
  texture names from the shipped `ado_cat2_cat.ytd`, compile
  `stream/a_c_cat_01.ydd`, and merge the 12 presets into your own
  `peds.ymt` (or save as `ado_cat2_cat.ymt`), presets 0–2 untouched.
- Then decode the real indices from the compiled file (never guess) —
  procedure in that repo's `stream/BUILD_BLOCKER.md` (also copied to
  `meta/` here).

### Registration once the `.ymt` exists
```lua
files { 'stream/a_c_cat_01.ymt' }   -- plus the ytyp line above
data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'
```
Only ONE resource may own `a_c_cat_01` metadata: if Cat Pack 1 also
registers `PED_METADATA_FILE`, merge both packs into one `.ymt`.
Verify in game: `/adocat show` reports the ped's preset count via
`GetNumOutfitPresets` — **15** = ADO2 metadata loaded, **3** = not.

## What is NOT the fix (owner-tested dead ends)
- `AddReplaceTexture` — unavailable in this RedM build.
- `AddTextureLayer` — returned `-1` for streamed-YTD textures.
- Shipping XML or a `.ytd` alone does not attach textures to a ped;
  the metadata `.ymt` above is the registration step.
