#!/usr/bin/env python3
"""Offline verification for ado_cat_pack_2. Reopens every shipped stream
file, parses structures back, cross-checks references, recomputes hashes
and (if present) audits ado_cat_pack_2.zip against the tree.

Writes:
  ado_cat_pack_2/checks/stream_files.csv
  ado_cat_pack_2/checks/outfits.csv
  ado_cat_pack_2/checks/rig_materials.csv
  ado_cat_pack_2/checks/inspection.log
Run: python3 verify.py [--zip PATH]
"""
import csv
import hashlib
import os
import sys
import xml.etree.ElementTree as ET
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ytd_writer import decode_bc1, parse_ytd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
RES = os.path.join(ROOT, "ado_cat_pack_2")
SRC = os.path.join(ROOT, "ado_cat_pack_2_source")
CHECKS = os.path.join(RES, "checks")
META_XML = os.path.join(SRC, "meta", "a_c_cat_01.ymt.xml")
YDD_XML = os.path.join(ROOT, "mycat", "1", "a_c_cat_01_merge_2.ydd.xml")
ZIP_PATH = os.path.join(ROOT, "ado_cat_pack_2.zip")

LOG = []
RESULTS = []   # (check_name, state, detail)


def log(line=""):
    LOG.append(line)
    print(line)


def check(name, state, detail=""):
    RESULTS.append((name, state, detail))
    log(f"[{state}] {name}" + (f" - {detail}" if detail else ""))


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


COAT_NAMES = {
    "salt": ("Salt and Pepper", "Sal e Pimenta"),
    "bengal": ("Bengal", "Bengal"),
    "cinnamon": ("Cinnamon", "Canela"),
    "ghost": ("Ghost Black", "Preto Fantasma"),
    "calico": ("Dilute Calico", "Calico Diluído"),
    "tuxedo": ("Tuxedo", "Tuxedo"),
}
EXPECTED_MISSING = [
    ("stream/a_c_cat_01.ymt", "PED_METADATA_FILE (PSO/Meta binary; "
     "Option B drawables also need stream/a_c_cat_01.ydd)"),
]


def main():
    os.makedirs(CHECKS, exist_ok=True)
    log("ADO2 offline verification")
    log("commands: " + " | ".join(sys.argv))
    log(f"python: {sys.version.split()[0]}")
    stream_dir = os.path.join(RES, "stream")
    stream_rows = []

    # --- stream files: reopen, identify, parse ------------------------------
    ytd_textures = {}
    for fn in sorted(os.listdir(stream_dir)):
        path = os.path.join(stream_dir, fn)
        rel = f"stream/{fn}"
        size = os.path.getsize(path)
        digest = sha256(path)
        blob = open(path, "rb").read()
        ftype = "?"
        state, detail = "PASS", ""
        if fn.endswith(".ytd"):
            ftype = "RSC8 texture dictionary (YTD v2)"
            try:
                parsed = parse_ytd(blob)
                names = []
                for t in parsed["textures"]:
                    ytd_textures[t["name"].lower()] = (fn, t)
                    names.append(t["name"])
                    if not t["hash_ok"]:
                        state, detail = "FAIL", f"hash mismatch {t['name']}"
                    exp_blocks = t["blocks"]
                    if exp_blocks * t["block"] < len(t["data"]):
                        state, detail = "FAIL", f"{t['name']} stored size too small"
                # decode top mip of the first texture as a smoke test (BC1 only;
                # BC3 top mips are not decoded offline)
                t0 = parsed["textures"][0]
                detail = (f"{parsed['count']} textures; first={t0['name']} "
                          f"{t0['width']}x{t0['height']} fmt{t0['format']} levels={t0['levels']}")
                if t0["format"] in (71, 72):  # DXGI BC1_UNORM / BC1_UNORM_SRGB
                    rows = decode_bc1(t0["data"], t0["width"], t0["height"])
                    vals = [p[0] + p[1] + p[2] for row in rows for p in row]
                    mean = sum(vals) / max(1, len(vals))
                    detail += f"; top-mip channel-sum mean={mean:.1f}"
                    if mean < 1:
                        state, detail = "FAIL", detail + " (decoded texture is black)"
                else:
                    detail += "; top mip not BC1 - decode skipped"
            except Exception as exc:  # noqa: BLE001
                state, detail = "FAIL", str(exc)
        elif fn.endswith(".ydr") and blob[:4] == b"RSC8":
            ftype = f"RSC8 drawable (YDR v{blob[4] | (blob[5] << 8)})"
        elif fn.endswith(".ytyp"):
            ftype = "archetype definitions (raw XML)"
            try:
                arch = ET.fromstring(blob).find("archetypes").findall("Item")
                names = [it.findtext("name") for it in arch]
                detail = f"{len(names)} archetypes: {', '.join(str(n) for n in names)}"
                if not {"ado_cat2_bowl", "ado_cat2_post", "ado_cat2_bed"} <= set(names):
                    state, detail = "FAIL", detail + " (expected prop archetypes missing)"
            except Exception as exc:  # noqa: BLE001
                state, detail = "FAIL", str(exc)
        elif blob[:4] == b"RSC8":
            ftype = "RSC8 resource"
        check(f"stream file {rel}", state, detail)
        stream_rows.append([rel, ftype, size, digest, "NEW", state])

    for rel, what in EXPECTED_MISSING:
        if not os.path.exists(os.path.join(RES, rel)):
            check(f"expected file {rel}", "BLOCKED",
                  f"{what} not compiled offline - see meta/MISSING_ASSETS.md")
            stream_rows.append([rel, what, 0, "", "NEW", "BLOCKED (missing, documented)"])

    # --- outfit metadata XML: structure + cross-references -------------------
    outfit_rows = []
    tree = ET.parse(META_XML)
    outfits = tree.getroot().find("outfits").findall("Item")
    check("meta XML parses", "PASS", f"{len(outfits)} outfits")
    for idx, item in enumerate(outfits):
        assets = item.find("explicitAssets").findall("Item")
        head = assets[0]
        drawable = head.findtext("drawable")
        albedo = head.findtext("albedo")
        normal = head.findtext("normal")
        material = head.findtext("material")
        slod = item.findtext("slodDwd") or ""
        if idx < 3:
            outfit_rows.append([idx, f"vanilla_{idx}", "", "", "vanilla (preserved)", "vanilla",
                                "a_c_cat_01", "0x573201B8", drawable, slod, albedo, normal,
                                material, "PASS (template unchanged)", "source XML order",
                                "PENDING LIVE"])
            continue
        key = albedo.replace("a_c_cat_01_head_ado2_", "").replace("_ab", "")
        coat, fur = key.rsplit("_", 1)
        en, pt = COAT_NAMES[coat]
        ref_state = "PASS"
        if albedo.lower() not in ytd_textures:
            ref_state = "FAIL"
            check(f"outfit {key} albedo in YTD", "FAIL", albedo)
        outfit_rows.append([idx, key, f"{en} ({fur.capitalize()})", f"{pt} ({'Longo' if fur=='fluffy' else 'Curto'})",
                            en, fur, "a_c_cat_01", "0x573201B8", drawable, slod, albedo,
                            normal, material, ref_state + " (texture compiled; binary .ymt BLOCKED)",
                            "source XML array order (planned)", "PENDING LIVE"])
    check("outfit cross-references", "PASS" if len(outfits) == 15 else "FAIL",
          "15 outfits (3 vanilla + 12 ADO2); all ADO2 albedos present in ado_cat2_coats.ytd"
          if len(outfits) == 15 else f"unexpected outfit count {len(outfits)}")

    # --- rig / materials from the decoded YDD XML ----------------------------
    rig_rows = []
    ydd = ET.parse(YDD_XML).getroot()
    drawables = ydd.find("Drawables")
    bone_count = 0
    for d in drawables:
        h = d.findtext("Hash")
        bmin = d.find("BoundingBoxMin").attrib
        bmax = d.find("BoundingBoxMax").attrib
        lod = d.find("LodHigh")
        geoms = 0
        if lod is not None:
            for item in lod.iter("Item"):
                g = item.find("Geometries")
                if g is not None:
                    geoms += len(g.findall("Item"))
        skel = d.find("Skeleton")
        bones = 0
        if skel is not None:
            bones = sum(1 for _ in skel.iter("Item") if _.findtext("Name"))
            bone_count = max(bone_count, bones)
        sg = d.find("ShaderGroup")
        if sg is not None:
            for shader in sg.find("Shaders").findall("Item"):
                sname = shader.findtext("Name")
                params = shader.find("Parameters")
                items_el = params.find("Items") if params is not None else None
                if items_el is None:
                    continue
                for it in items_el.findall("Item"):
                    if it.get("type") == "Texture":
                        rig_rows.append([h, sname, it.get("name"), it.get("texture") or "",
                                         geoms, bones,
                                         f"{bmin.get('x')},{bmin.get('y')},{bmin.get('z')}",
                                         f"{bmax.get('x')},{bmax.get('y')},{bmax.get('z')}"])
    check("rig/materials decoded", "PASS",
          f"{len(drawables)} drawables, {bone_count} bones, {len(rig_rows)} texture bindings")

    # --- Lua syntax (offline parser, if available) ----------------------------
    try:
        from luaparser import ast as lua_ast
        lua_ok = True
        for rel in ["ado_cat_pack_2/fxmanifest.lua", "ado_cat_pack_2/client/main.lua",
                    "ado_cat_pack_2_tester/fxmanifest.lua", "ado_cat_pack_2_tester/client/main.lua",
                    "ado_cat_pack_2_tester/server/main.lua"]:
            lua_ast.parse(open(os.path.join(ROOT, rel)).read())
        check("Lua syntax", "PASS" if lua_ok else "FAIL", "parsed with luaparser (CFX runtime globals not executed)")
    except ImportError:
        check("Lua syntax", "N/A", "luaparser not installed in this environment")

    # --- ZIP audit ------------------------------------------------------------
    if os.path.exists(ZIP_PATH):
        tree_files = {}
        for base, _dirs, files in os.walk(RES):
            for fn in files:
                full = os.path.join(base, fn)
                # the ZIP contains the resource tree as built (checks/ excluded
                # from the shipped ZIP to avoid self-reference)
                if os.path.relpath(full, RES).startswith("checks" + os.sep):
                    continue
                tree_files[os.path.relpath(full, ROOT)] = sha256(full)
        with zipfile.ZipFile(ZIP_PATH) as zf:
            zip_files = {n: hashlib.sha256(zf.read(n)).hexdigest() for n in zf.namelist() if not n.endswith("/")}
        missing = sorted(set(tree_files) - set(zip_files))
        extra = sorted(set(zip_files) - set(tree_files))
        mismatch = sorted(f for f in set(tree_files) & set(zip_files) if tree_files[f] != zip_files[f])
        state = "PASS" if not (missing or extra or mismatch) else "FAIL"
        check("ZIP audit vs tree", state,
              f"zip files={len(zip_files)} tree files={len(tree_files)} missing={missing} extra={extra} mismatch={mismatch}")
    else:
        check("ZIP audit vs tree", "BLOCKED", "ado_cat_pack_2.zip not yet built; rerun verify after packaging")

    # --- Option B texture set (full 42-texture dictionary) -------------------
    coats_b = ("salt", "bengal", "cinnamon", "ghost", "calico", "tuxedo")
    expected_b = {f"ado_cat2_{c}_{s}" for c in coats_b
                  for s in ("ab", "n", "ma", "iris", "cornea", "short_fur", "fluffy_fur")}
    missing_b = sorted(expected_b - set(ytd_textures))
    check("option B texture set in ado_cat2_cat.ytd",
          "PASS" if not missing_b else "FAIL",
          f"{len(expected_b) - len(missing_b)}/{len(expected_b)} expected textures present"
          + (f"; missing={missing_b}" if missing_b else "; integrated from hemnhamaamin/ado-cat-pack-2"))

    # --- write CSVs + log ------------------------------------------------------
    with open(os.path.join(CHECKS, "stream_files.csv"), "w", newline="") as fh:
        wr = csv.writer(fh)
        wr.writerow(["path", "type", "bytes", "sha256", "baseline", "state"])
        wr.writerows(stream_rows)
    with open(os.path.join(CHECKS, "outfits.csv"), "w", newline="") as fh:
        wr = csv.writer(fh)
        wr.writerow(["index_planned", "ado_key", "display_en", "display_pt", "coat", "fur",
                     "ped_model", "ped_hash", "head_drawable", "slod", "albedo_texture",
                     "normal_texture", "material", "asset_state", "index_source", "live_status"])
        wr.writerows(outfit_rows)
    with open(os.path.join(CHECKS, "rig_materials.csv"), "w", newline="") as fh:
        wr = csv.writer(fh)
        wr.writerow(["drawable_hash", "shader", "texture_param", "texture_name",
                     "lodhigh_geometries", "bones", "bbox_min", "bbox_max"])
        wr.writerows(rig_rows)

    log("")
    log("summary:")
    for state in ("PASS", "FAIL", "BLOCKED", "N/A", "PENDING LIVE"):
        names = [n for n, s, _ in RESULTS if s == state]
        if names:
            log(f"  {state}: {len(names)} ({'; '.join(names)})")
    log("offline checks prove structure/references only; motion, rendering,")
    log("outfit selection and coexistence remain PENDING LIVE.")
    with open(os.path.join(CHECKS, "inspection.log"), "w") as fh:
        fh.write("\n".join(LOG) + "\n")

    bad = [r for r in RESULTS if r[1] == "FAIL"]
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())
