# ricx_parasol integration — use `ado_parasol_09` instead of `p_parasol02x`

Same pattern as the Amethyst Rose (`ado_parasol_08`): `ricx_parasol`
spawns whatever model its config/server scripts pass to
`CreateObject`, so only the model name changes. Start
`ado_lavender_parasol` **before** `ricx_parasol` in `server.cfg`.

## Option A — replace the stock parasol (simplest)

In `ricx_parasol/config.lua`, change the default model:

```lua
Config.Parasol = {
    model = GetHashKey("ado_parasol_09"),   -- was: GetHashKey("p_parasol02x")
    ...
}
```

## Option B — add it as its own item (VORP)

In `ricx_parasol/server.lua`, add an entry to the `Parasols` table:

```lua
local Parasols = {
    {item = "parasol", model = GetHashKey("p_parasol02x")},
    {item = "parasol_amethyst_rose", model = GetHashKey("ado_parasol_08")},
    {item = "parasol_lavender_lace", model = GetHashKey("ado_parasol_09")},
}
```

Then add the `parasol_lavender_lace` inventory item (see
`../inventory/vorp_item_lavender_lace_parasol.lua`).

## Attach offsets

Identical model axes/dimensions to `ado_parasol_08` — keep the stock
male/female `Attach` and `BoneIndex` values. One thing to eyeball on
first spawn: the ribbon tails hang ~0.49 m below the canopy rim on
the +X/+Y side; if they clip the character, nudge the attach offset
outward slightly or shorten via `build_ribbon_tails` and rebuild.
