# ADO Cat Pack 2 — live test TODO (RedM b1491)

Canonical checklist. Nothing here is ticked until it has actually been
observed in game. Offline status: 9 PASS, 5 BLOCKED, 0 FAIL
(`python3 ado_cat_pack_2_source/tools/verify.py`). The blocked items are
the compiled binaries — see `MISSING_ASSETS.md` in this folder.

Already confirmed live by the owner (2026-12-30, copy under
`resources/[hawk]/ado_cat_pack_2`):

- [x] Resource loads (needs the `rdr3_warning` line — now in both
      manifests, v2.0.1; remove any leftover copy that lacks it)
- [x] `a_c_cat_01` (`0x573201B8`) spawns; cats are vanilla outfits 0–2
- [x] Preset indices 3–14 do nothing without the compiled `.ymt`
      (expected — see below)
- [x] `AddReplaceTexture` unavailable in this build; `AddTextureLayer`
      returned `-1` for `ado_cat2_coats.ytd` textures — do not retry
      either; the fix is metadata registration, not texture natives

## Compile & register the metadata

- [ ] Decide texture set: 12-albedo `ado_cat2_coats.ytd` (option A,
      matches current XML — recommended first) or 42-texture
      `ado_cat2_cat.ytd` (option B). Ship the `.ytd` the `.ymt` references.
- [ ] If new drawables are introduced, export `stream/a_c_cat_01.ydd`
      from vanilla with skeleton/weights preserved (short
      `EIrDKDA_0x4EDA21A3`; fluffy `BuRZpAA_0xC6F111CB` + SLOD
      `RgVWOBA_0xFFF69AE6`).
- [ ] Compile `stream/a_c_cat_01.ymt` from `meta/a_c_cat_01.ymt.xml`
      (vanilla 0–2 first, ADO2 appended 3–14).
- [ ] Build `stream/ado_cat2.ytyp` (all three prop archetypes) from an
      exported vanilla prop template (see `Garden-Teddy_o/stream/ath_teddy.ytyp`).
- [ ] Export `stream/ado_cat2_bowl.ydr`, `ado_cat2_post.ydr`,
      `ado_cat2_bed.ydr` from `props/` sources.
- [ ] Register in `fxmanifest.lua`:
      ```lua
      files {
          'stream/a_c_cat_01.ymt',
          'stream/ado_cat2.ytyp',
      }
      data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'
      data_file 'DLC_ITYP_REQUEST' 'stream/ado_cat2.ytyp'
      ```
- [ ] Confirm only ONE resource registers `PED_METADATA_FILE` for
      `a_c_cat_01` (merge Cat Pack 1 + 2 into one `.ymt` if both are used).
- [ ] Verify compiled preset count/order matches the client table
      (15 total; salt 3/4 … tuxedo 13/14). `/adocat show` now reports
      the ped's real preset count via `GetNumOutfitPresets` — 3 with no
      `.ymt`, 15 with it.

## Client code (done in repo, verify live)

- [ ] `EquipMetaPedOutfitPreset` is now called as `(ped, index, false)`
      (documented 3-argument form; the earlier 2-argument call is fixed).
      Confirm on b1491 that the 3-argument call takes effect.
- [ ] Ready-to-render wait + variation refresh pair runs without errors.
- [ ] No `/spawncat`, `/clearcats` or texture-overlay experiments in the
      shipped copy — the repo client exposes only the `ApplyAdoCat`
      export / `ado_cat_pack_2:apply` event. (The owner's `[hawk]` copy
      had extras; use the repo copy as the baseline.)

## In-game verification

- [ ] All 12 keys apply: salt/bengal/cinnamon/ghost/calico/tuxedo ×
      short/fluffy — colours, markings, paws, tail.
- [ ] Short vs fluffy is a real silhouette difference per pair (same cat,
      same markings; fluffy reads bulkier, incl. SLOD at distance).
- [ ] Eyes preserved (no texture clash on `_iris`/`_cornea` if option B).
- [ ] Walk, run, sit, blink, tail animation intact (rig untouched).
- [ ] Atlas region tuning: if markings land in wrong places, adjust
      `coats/regions.json` mapping and rebuild the `.ytd`.
- [ ] Spawn `ado_cat2_bowl`, `ado_cat2_post`, `ado_cat2_bed` — scale,
      pivot at floor, collision, ground placement next to a cat.
- [ ] Coexistence with Cat Pack 1 v1.0.2 per README procedure; ambient
      (unscripted) cats still vanilla 0–2.
- [ ] Re-run `tools/verify.py`, rebuild both ZIPs, update
      `checks/outfits.csv` from the compiled `.ymt`.
