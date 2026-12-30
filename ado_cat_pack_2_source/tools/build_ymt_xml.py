#!/usr/bin/env python3
"""Build the ADO2 MetaPed outfit definition (XML source) for a_c_cat_01.

Source of truth template: the owner's exported mycat/7/a_c_cat_01.ymt.pso.xml
(vanilla 3 outfits, indices 0-2). This script appends the 12 ADO2 outfits
after them, cloning the vanilla explicit-asset structure:

  short  coats -> head drawable EIrDKDA_0x4EDA21A3 (narrowest bounds, no SLOD),
                  the choice that matches vanilla outfit 0.
  fluffy coats -> head drawable BuRZpAA_0xC6F111CB (widest bounds),
                  slodDwd RgVWOBA_0xFFF69AE6, matching vanilla outfit 2.
The assignment is derived from the decoded YDD bounds widths
(EIrDKDA 0.1504 m < dQvNnCA 0.1530 m < BuRZpAA 0.1561 m) and is marked
PENDING LIVE visual confirmation in the docs.

Resulting array order (planned numeric indices in the compiled file):
  0-2 vanilla (unchanged), 3 salt_short, 4 salt_fluffy, 5 bengal_short,
  6 bengal_fluffy, 7 cinnamon_short, 8 cinnamon_fluffy, 9 ghost_short,
  10 ghost_fluffy, 11 calico_short, 12 calico_fluffy, 13 tuxedo_short,
  14 tuxedo_fluffy.
These become the real indices only when this XML is compiled to binary
(see README "Build status": binary compilation BLOCKED offline).

Run: python3 build_ymt_xml.py
"""
import copy
import os
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
TPL = os.path.join(HERE, "..", "..", "mycat", "7", "a_c_cat_01.ymt.pso.xml")
OUT = os.path.join(HERE, "..", "meta", "a_c_cat_01.ymt.xml")

SHORT_DRAWABLE = "EIrDKDA_0x4EDA21A3"
FLUFFY_DRAWABLE = "BuRZpAA_0xC6F111CB"
FLUFFY_SLOD = "RgVWOBA_0xFFF69AE6"
KEYS = ["salt_short", "salt_fluffy", "bengal_short", "bengal_fluffy",
        "cinnamon_short", "cinnamon_fluffy", "ghost_short", "ghost_fluffy",
        "calico_short", "calico_fluffy", "tuxedo_short", "tuxedo_fluffy"]


def main():
    tree = ET.parse(TPL)
    root = tree.getroot()
    outfits = root.find("outfits")
    items = outfits.findall("Item")
    assert len(items) == 3, len(items)
    short_tpl, fluffy_tpl = items[0], items[2]

    for key in KEYS:
        fluffy = key.endswith("_fluffy")
        item = copy.deepcopy(fluffy_tpl if fluffy else short_tpl)
        # <slodDwd>: empty for short (vanilla outfit 0), fluffy SLOD otherwise
        slod = item.find("slodDwd")
        slod.text = FLUFFY_SLOD if fluffy else None
        # first explicit asset = head: drawable + ADO2 albedo texture
        head_asset = item.find("explicitAssets").findall("Item")[0]
        head_asset.find("drawable").text = FLUFFY_DRAWABLE if fluffy else SHORT_DRAWABLE
        head_asset.find("albedo").text = f"a_c_cat_01_head_ado2_{key}_ab"
        outfits.append(item)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    ET.indent(tree, space=" ")
    tree.write(OUT, encoding="UTF-8", xml_declaration=True)
    check = ET.parse(OUT)
    n = len(check.getroot().find("outfits").findall("Item"))
    print(f"wrote {OUT} with {n} outfits (3 vanilla + 12 ADO2)")


if __name__ == "__main__":
    main()
