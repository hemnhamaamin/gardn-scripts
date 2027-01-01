# Using `ado_cat_wand_01` in your script

The wand is a normal streamed prop (same format as the ADO parasols).
`ensure ado_cat_wand` before whatever spawns it.

## Spawn standing upright

Model axes: +Z toward the cat, face +Y, origin at the hand grip
(30 cm above the bell bottom, 45 cm below the top; total height 75 cm).

```lua
local model = GetHashKey("ado_cat_wand_01")
RequestModel(model) -- / your usual loading pattern
local obj = CreateObject(model, x, y, z + 0.30, true, true, false)
-- zero rotation = cat on top, bell at the bottom, face toward +Y
```

## Attach to a ped (wand in hand)

Attach with your wand/parasol script's bone and adjust the offset so
the hand meets the grip at the model origin. Suggested starting point:
treat it exactly like the parasol attach in ricx_parasol (same axis
convention), then rotate/offset until the grip sits in the palm and
the cat faces outward. The bow sits on the +X/+Y side and the wings
span ±X behind the head — check for clipping against the head/shoulder
at your chosen offset.
