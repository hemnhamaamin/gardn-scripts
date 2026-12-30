# ADO Cat Pack 2 — missing compiled assets (what to deliver, and from what)

Status of this source tree: coat textures, prop textures and prop meshes are
built and verified offline (`ado_cat_pack_2_source/tools/verify.py` →
9 PASS, 5 BLOCKED, 0 FAIL). The five BLOCKED items below are the only thing
standing between this pack and selectable coats / spawnable props. They need
a desktop toolchain (CodeWalker / Sollumz+Blender / openRAGE built from
source); the offline sandbox has none of these and cannot download release
binaries.

Owner live test (RedM b1491), for reference: the resource loads and
`a_c_cat_01` spawns, but indices 3–14 do nothing without the compiled
`.ymt`, and the props cannot spawn without `.ydr`/`.ytyp`. That matches the
state documented here — nothing in the shipped code is filtering the
presets; the metadata simply is not registered yet.

## 1. Cat metadata — `stream/a_c_cat_01.ymt` (PED_METADATA_FILE)

Source: `meta/a_c_cat_01.ymt.xml` (15 outfits: vanilla 0–2 preserved,
ADO2 planned at 3–14). Compile it with a working RDR2 Meta/PSO writer.

Before compiling, decide which texture set the outfits reference, and make
sure that exact `.ytd` ships in `stream/`:

| Option | Texture dictionary | Texture names | Mesh (.ydd) needed? |
|---|---|---|---|
| A — albedo only (current XML) | `ado_cat2_coats.ytd` (ships now, 12 textures) | `a_c_cat_01_head_ado2_<key>_ab` | No — XML reuses the vanilla drawable GUIDs (short `EIrDKDA_0x4EDA21A3`, fluffy `BuRZpAA_0xC6F111CB` + SLOD `RgVWOBA_0xFFF69AE6`), which already live in the game's `a_c_cat_01.ydd` |
| B — full set | `ado_cat2_cat.ytd` (42 textures: `ado2_<coat>_ab/_n/_ma/_iris/_cornea/_*_fur`) | per-coat sets, short and fluffy sharing one coat's textures | Only if the drawables are new exports |

Notes:

- Option A matches the XML as generated and the `ado_cat2_coats.ytd` that
  already streams. It is the smallest change: compile the XML as-is.
- If you build Option B (or any new drawables), also deliver
  `stream/a_c_cat_01.ydd` exported from the vanilla model with skeleton
  and vertex weights preserved, short using `EIrDKDA_0x4EDA21A3` and fluffy
  using `BuRZpAA_0xC6F111CB` + SLOD `RgVWOBA_0xFFF69AE6`. A `.ydd` is
  streamed by file stem — no `data_file` line needed for it.
- After compiling, verify the compiled preset order/count against the
  `PRESETS` table in `ado_cat_pack_2/client/main.lua` (salt 3/4, bengal
  5/6, cinnamon 7/8, ghost 9/10, calico 11/12, tuxedo 13/14). The client's
  diagnostic (`GetNumOutfitPresets`) reports the real count in game:
  15 means the `.ymt` registered; 3 means it did not.
- Only ONE resource may register `PED_METADATA_FILE` for `a_c_cat_01`.
  If Cat Pack 1 also registers one, merge both packs' outfits into a
  single `.ymt` and keep only that registration.

## 2. Prop archetypes — `stream/ado_cat2.ytyp` (DLC_ITYP_REQUEST)

Build from an exported vanilla prop `.ytyp` template so the archetype
block format is known-good (a real one exists in this repo:
`Garden-Teddy_o/stream/ath_teddy.ytyp`, RSC8 v3). Register all three:

- `ado_cat2_bowl` — Ø 18.2 cm × 5.2 cm, hollow interior
- `ado_cat2_post` — 36 cm square foot × 58 cm high
- `ado_cat2_bed` — 56 × 43 × 11 cm oval cushion

## 3. Prop drawables — `stream/ado_cat2_{bowl,post,bed}.ydr`

Export from the OBJs in `ado_cat_pack_2_source/props/` (pivots already at
floor centre; sizes as above). The matching diffuse textures already ship
as `ado_cat2_bowl.ytd`, `ado_cat2_post.ytd`, `ado_cat2_bed.ytd`. Point each
.`ydr` material at its `ado_cat2_<prop>_ab` texture.

## Registration (fxmanifest) once the binaries exist

```lua
files {
    'stream/a_c_cat_01.ymt',
    'stream/ado_cat2.ytyp',
}
data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'
data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2.ytyp'
```

`.ydr`/`.ydd`/`.ytd` in `stream/` are streamed by file stem and need no
`data_file` line. Then re-run `python3 tools/verify.py`, rebuild
`ado_cat_pack_2.zip`, and update `checks/outfits.csv` from the compiled
`.ymt`.

## What is NOT the fix

- `AddReplaceTexture` does not exist in this RedM build (owner-tested).
- `AddTextureLayer` returned layer `-1` for the packed
  `ado_cat2_coats.ytd` textures (owner-tested) — a streamed `.ytd` alone
  is not reachable from ped variation code; the albedo must be registered
  through ped metadata (the `.ymt` above). Public RedM research agrees:
  custom MetaPed albedo assets are broken without metadata registration.
- A texture-dictionary `.ytd` in `stream/` by itself only makes the
  textures loadable for sprite/UI use; it does not attach them to a ped.
