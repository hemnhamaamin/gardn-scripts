#!/usr/bin/env python3
"""Build the streamed .ytd files of ado_cat_pack_2 from the PNG sources.

Outputs (into ../../ado_cat_pack_2/stream/):
  ado_cat2_coats.ytd   - 12 coat head albedo textures (BC1 sRGB, full mips)
  ado_cat2_bowl.ytd    - feeding bowl diffuse
  ado_cat2_post.ytd    - scratching post diffuse atlas
  ado_cat2_bed.ytd     - pet bed diffuse
Texture names use the ADO2 prefix so they can never collide with vanilla
or Cat Pack 1 names. Run: python3 build_stream.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image

from ytd_writer import build_ytd, mip_chain_bc1, parse_ytd

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..")
STREAM = os.path.join(HERE, "..", "..", "ado_cat_pack_2", "stream")

COAT_KEYS = ["salt_short", "salt_fluffy", "bengal_short", "bengal_fluffy",
             "cinnamon_short", "cinnamon_fluffy", "ghost_short", "ghost_fluffy",
             "calico_short", "calico_fluffy", "tuxedo_short", "tuxedo_fluffy"]


def tex_from_png(path, name):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    data, levels = mip_chain_bc1(im, w, h)
    return {"name": name, "width": w, "height": h, "depth": 1, "levels": levels, "data": data}


def write_ytd(path, textures):
    blob = build_ytd(textures)
    with open(path, "wb") as fh:
        fh.write(blob)
    back = parse_ytd(blob)
    assert back["version"] == 2 and back["count"] == len(textures), back["count"]
    for t in back["textures"]:
        assert t["hash_ok"], t["name"]
        assert t["format"] == 72, (t["name"], t["format"])
    print(f"{os.path.basename(path)}: {len(blob)} bytes, {back['count']} textures, "
          f"system={back['vlen']} graphics={back['plen']} (parse-back OK)")
    return blob


def main():
    os.makedirs(STREAM, exist_ok=True)
    coats = []
    for key in COAT_KEYS:
        coats.append(tex_from_png(os.path.join(SRC, "coats", f"ado2_{key}_head_ab.png"),
                                  f"a_c_cat_01_head_ado2_{key}_ab"))
    write_ytd(os.path.join(STREAM, "ado_cat2_coats.ytd"), coats)
    for prop in ("bowl", "post", "bed"):
        t = tex_from_png(os.path.join(SRC, "props", f"ado_cat2_{prop}_ab.png"),
                         f"ado_cat2_{prop}_ab")
        write_ytd(os.path.join(STREAM, f"ado_cat2_{prop}.ytd"), [t])


if __name__ == "__main__":
    main()
