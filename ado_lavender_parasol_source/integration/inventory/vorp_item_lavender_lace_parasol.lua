-- VORP inventory item for the Lavender Lace parasol (ado_parasol_09).
-- Paste into your vorp_inventory items configuration (same shape as the
-- template commented in ricx_parasol/config.lua), then register the item
-- as usable in ricx_parasol/server.lua -- see ../ricx_parasol/README.md.
--
-- The icon file itself is not shipped: drop a 600x600 PNG named
-- "parasol_lavender_lace.png" into your inventory images folder.

["parasol_lavender_lace"] =
{
    label = "Lavender Lace Parasol",
    description = "A lilac lace parasol embroidered with gold vines and pink roses, long satin ribbon tails, and a purple cat clinging to its golden handle.",
    weight = 1.0,
    canBeDropped = true,
    canBeUsed = true,
    requireLvl = 0,
    limit = 1,
    imgsrc = "items/parasol_lavender_lace.png",
    type = "item_standard",
},
