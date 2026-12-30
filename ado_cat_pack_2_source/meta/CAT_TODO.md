# ADO Cat Pack 2 — live test TODO (RedM b1491)

Canonical checklist. Nothing is ticked until observed in game. Offline
status lives in `ado_cat_pack_2/checks/inspection.log`
(`python3 ado_cat_pack_2_source/tools/verify.py`).

Already confirmed live by the owner (2026-12-30, RedM b1491):

- [x] Resource loads (needs `rdr3_warning` — in both manifests since
      v2.0.1; delete older copies without it, e.g. `ado_cat_pack_2 (1)`)
- [x] `a_c_cat_01` (`0x573201B8`) spawns; cats are vanilla outfits 0–2
- [x] Preset indices 3–14 do nothing without the compiled `.ymt`
- [x] `AddReplaceTexture` unavailable; `AddTextureLayer` returned `-1`
      for `ado_cat2_coats.ytd` textures — do not retry either

Done offline since (v2.1.0):

- [x] Prop binaries found in `hemnhamaamin/ado-cat-pack-2` and integrated:
      `ado_cat2_{bowl,post,bed}.ydr`, their four-map `.ytd`s, and
      `ado_cat2_props.ytyp` registered via `DLC_ITYP_REQUEST`
- [x] Full 42-texture `ado_cat2_cat.ytd` shipped (Option B set)
- [x] Client uses documented 3-arg `EquipMetaPedOutfitPreset(ped, index,
      false)` + ready wait + variation refresh; preset-count diagnostic
      (`GetNumOutfitPresets`: 3 = vanilla only, 15 = ADO2 loaded)

## Remaining: compile ped metadata (ONE file — see MISSING_ASSETS.md)

- [ ] Option A (try first): in CodeX, Import XML on
      `meta/a_c_cat_01.ymt.v6.xml` → binary `a_c_cat_01.ymt`; round-trip
      check = 15 outfits. No new `.ydd` needed.
- [ ] Option B (fallback): per `hemnhamaamin/ado-cat-pack-2` `docs/BUILD.md`
      — 12 duplicated drawables → `a_c_cat_01.ydd` + presets merged into
      `peds.ymt`/`ado_cat2_cat.ymt`; decode real indices, never guess.
- [ ] Register: `files { 'stream/a_c_cat_01.ymt' }` +
      `data_file 'PED_METADATA_FILE' 'stream/a_c_cat_01.ymt'`
- [ ] Confirm only ONE resource registers `PED_METADATA_FILE` for
      `a_c_cat_01` (merge Cat Pack 1 + 2 into one `.ymt` if combined)
- [ ] Upload the compiled `.ymt` (Drive) so it can be verified and baked
      into the ZIPs — or drop it in `stream/` yourself and uncomment

## In-game verification

- [ ] `/adocat show <key>` reports 15 presets (not 3)
- [ ] All 12 keys apply: salt/bengal/cinnamon/ghost/calico/tuxedo ×
      short/fluffy — colours, markings, paws, tail, eyes
- [ ] Short vs fluffy is a real silhouette difference per pair (same cat,
      same markings; fluffy bulkier incl. SLOD at distance)
- [ ] Walk, run, sit, blink, tail animation intact (rig untouched)
- [ ] Atlas region tuning if markings land wrong: adjust
      `coats/regions.json`, rebuild the `.ytd`
- [ ] `/adocat props`: bowl/post/bed spawn — scale, pivot at floor,
      orientation (no collision by design; cats may walk through)
- [ ] If props don't spawn: the raw-XML `.ytyp` may be rejected — open
      `ado_cat2_props.ytyp` in CodeX/CodeWalker's YTYP editor, save
      compiled over it, retest
- [ ] Coexistence with Cat Pack 1 v1.0.2 per README; ambient cats still
      vanilla 0–2
- [ ] Re-run `tools/verify.py`, rebuild both ZIPs, update
      `checks/outfits.csv` from the compiled `.ymt`
