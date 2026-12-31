-- VORP inventory item for the Amethyst Rose parasol (ado_parasol_08).
-- Paste into your vorp_inventory items configuration (same shape as the
-- template commented in ricx_parasol/config.lua), then register the item
-- as usable in ricx_parasol/server.lua -- see ../ricx_parasol/README.md.
--
-- The icon file itself is not shipped: drop a 600x600 PNG named
-- "parasol_amethyst_rose.png" into your inventory images folder
-- (a usable starting point is rendered in this folder).

["parasol_amethyst_rose"] =
{
    label = "Amethyst Rose Parasol",
    description = "A cream parasol embroidered with amethyst roses — cat-faced crown medallion, satin ribbon tails, and little paws clasping the cane handle.",
    weight = 1.0,
    canBeDropped = true,
    canBeUsed = true,
    requireLvl = 0,
    limit = 1,
    imgsrc = "items/parasol_amethyst_rose.png",
    type = "item_standard",
},
