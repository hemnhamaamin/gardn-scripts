# ricx_parasol integration — use `ado_parasol_08` instead of `p_parasol02x`

`ricx_parasol` spawns whatever model its config/server scripts pass to
`CreateObject`, so no code changes are needed — only the model name.
Start `ado_rose_parasol` **before** `ricx_parasol` in `server.cfg` so the
archetype is registered before anything tries to spawn the model.

## Option A — replace the stock parasol (simplest)

In `ricx_parasol/config.lua`, change the default model:

```lua
Config.Parasol = {
    model = GetHashKey("ado_parasol_08"),   -- was: GetHashKey("p_parasol02x")
    ...
}
```

The existing `parasol` item then opens the Amethyst Rose parasol.

## Option B — add it as its own item (VORP)

In `ricx_parasol/server.lua`, add an entry to the `Parasols` table:

```lua
local Parasols = {
    {item = "parasol", model = GetHashKey("p_parasol02x")},
    {item = "parasol_amethyst_rose", model = GetHashKey("ado_parasol_08")},
}
```

Then add the `parasol_amethyst_rose` inventory item (see
`../inventory/vorp_item_amethyst_rose_parasol.lua`). Using it triggers
`ricx_parasol:start` with the `ado_parasol_08` hash — exactly the path the
stock model takes.

(The RedEMRP branch of `server.lua` concatenates the table itself into
the event name — `"RegisterUsableItem:"..v` — which is a pre-existing bug
in ricx_parasol, unrelated to this model. If you use the RedEMRP path,
fix that loop to iterate `v.item`/`v.model` first.)

## Attach offsets

Keep the stock male/female `Attach` and `BoneIndex` values to start with.
Our model's axes are documented in `ado_rose_parasol/README.md`
("Model orientation") — if the parasol hangs sideways in game, adjust the
`Attach` rotation there.
