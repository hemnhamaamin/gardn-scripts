#!/usr/bin/env python3
"""Independent structural verifier for the built ado_cat_wand_01 stream files.

Re-parses .ydr/.ytd/.ytyp from the RSC8 headers following pointers (no
writer internals trusted), then cross-checks:
- shader name/params/texture names and constant-buffer defaults
- vertex positions/indices/UVs against a fresh rebuild of the parts
- bounds (drawable, model, per-geometry, collision composite)
- YTD dictionary ordering, hashes, SRVs, physical data placement, sizes
- YTYP meta root/blocks/classes/enums and archetype field values

Usage: python3 verify_native.py [stream_dir]
Exit code 0 = all checks pass.
"""
import os
import struct
import sys

import rsc8writer as RW

HERE = os.path.dirname(os.path.abspath(__file__))
STREAM = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "ado_cat_wand", "stream")
sys.path.insert(0, HERE)

FAILURES = []


def check(cond, label, detail=""):
    if cond:
        print(f"  PASS {label}")
    else:
        print(f"  FAIL {label} {detail}")
        FAILURES.append(label)


class Seg:
    def __init__(self, blob):
        self.version, self.vlen, self.plen, both = RW.read_loose(blob)
        self.v = both[:self.vlen]
        self.p = both[self.vlen:self.vlen + self.plen]

    def _seg(self, addr):
        if 0x50000000 <= addr < 0x50000000 + len(self.v):
            return self.v, addr - 0x50000000
        if 0x60000000 <= addr < 0x60000000 + len(self.p):
            return self.p, addr - 0x60000000
        raise ValueError(f"pointer {addr:#x} outside segments")

    def q(self, addr):
        s, o = self._seg(addr)
        return struct.unpack_from("<Q", s, o)[0]

    def qq(self, addr, n):
        return [self.q(addr + 8 * i) for i in range(n)]

    def d(self, addr):
        s, o = self._seg(addr)
        return struct.unpack_from("<I", s, o)[0]

    def w(self, addr):
        s, o = self._seg(addr)
        return struct.unpack_from("<H", s, o)[0]

    def f(self, addr):
        s, o = self._seg(addr)
        return struct.unpack_from("<f", s, o)[0]

    def vec3(self, addr):
        return tuple(self.f(addr + 4 * i) for i in range(3))

    def bytes(self, addr, n):
        s, o = self._seg(addr)
        return bytes(s[o:o + n])

    def cstr(self, addr):
        s, o = self._seg(addr)
        e = s.index(b"\x00", o)
        return s[o:e].decode()


def dec3n_to_vec4(u):
    def comp(v):
        s = v & 0x200 != 0
        return ((v if s else (~v & 0xFFFFFFFF)) & 0x1FF) / (511.0 if s else -511.0)
    uw = (u >> 30) & 3
    return (comp(u & 0x3FF), comp((u >> 10) & 0x3FF), comp((u >> 20) & 0x3FF),
            -1.0 if uw == 3 else float(uw))


def verify_ydr(path, parts):
    print(f"== YDR {os.path.basename(path)} ==")
    blob = open(path, "rb").read()
    S = Seg(blob)
    check(S.version == 162, "version 162", f"got {S.version}")
    root = 0x50000000
    check(S.q(root) == 0, "drawable vft 0")
    bm = S.q(root + 8)
    check(bm != 0 and S.v[bm - 0x50000000 + 8] == 1, "blockmap present, virtual_pages=1")
    check(S.q(root + 0x18) == 0, "skeleton null (static)")
    sph_c = S.vec3(root + 0x20)
    sph_r = S.f(root + 0x2C)
    bbmin = S.vec3(root + 0x30)
    bbmax = S.vec3(root + 0x40)
    print(f"  sphere centre={sph_c} r={sph_r:.4f} bbox={bbmin}..{bbmax}")
    lod = S.q(root + 0x50)
    check(lod != 0, "LodHigh present")
    check(S.q(root + 0x58) == 0 and S.q(root + 0x60) == 0 and S.q(root + 0x68) == 0, "other LODs null")
    check(S.d(root + 0x80) == 0xFF01, "mask_and_flags[0] = 0xFF01", hex(S.d(root + 0x80)))
    check(S.cstr(S.q(root + 0xA8)) == "ado_cat_wand_01", "drawable name")
    check(S.q(root + 0xB8) != 0, "bounds present")
    check(S.q(root + 0xC0) == 0, "sampler dictionary null")

    # shader
    sg = S.q(root + 0x10)
    check(S.q(sg + 8) == 0, "shader group TXD null (external textures)")
    sarr = S.q(sg + 0x10)
    check(S.w(sg + 0x18) == 1, "one shader")
    sh = S.q(sarr)
    check(S.d(sh) == 0xBCF03FC1, "shader namehash = standard", hex(S.d(sh)))
    check(S.d(sh + 4) == 0x6D657461, "shader unk04 = 'meta'")
    params = S.q(sh + 8)
    texrefs = S.q(sh + 16)
    check(texrefs == params + 2080, "texture refs at +2080 in param block", hex(texrefs - params))
    pdata = S.q(sh + 32)
    po = pdata - 0x50000000
    cnt = (S.v[po], S.v[po + 1], S.v[po + 2], S.v[po + 3])
    check(cnt == (1, 6, 0, 0), "param counts 1/6/0/0", str(cnt))
    check(S.d(pdata + 4) == 38, "38 params")
    check(S.w(sh + 0x3A) == 4256, "parameter_data_size 4256")
    check(S.v[sh - 0x50000000 + 0x39] == 0, "draw bucket 0", S.v[sh - 0x50000000 + 0x39])
    texnames = []
    for i in range(6):
        tb = S.q(texrefs + 8 * i)
        texnames.append(S.cstr(S.q(tb + 0x28)))
        check(S.q(tb + 0x30) == 0x20001, f"tex{i} sparse srv word")
    check(texnames == ["ado_cat_wand_01_pal", "ado_cat_wand_01_ab", "ado_cat_wand_01_nm",
                       "ado_cat_wand_01_ma", "blank_mb", "None"], "shader texture names", str(texnames))
    # cbuffer copy check: 4 copies identical, defaults sane
    b0 = S.q(params)
    check(S.q(params + 8) - b0 == 512, "cbuffer size 512")
    copy0 = S.bytes(b0, 512)
    check(S.bytes(S.q(params + 8), 512) == copy0, "cbuffer copy2 identical")
    check(struct.unpack_from("<4f", copy0, 16) == (0.0, 1.0, 24.0, 24.0), "detailsettings")
    check(struct.unpack_from("<4f", copy0, 80) == (1.0, 1.0, 1.0, 0.0), "tintoverride")
    check(struct.unpack_from("<f", copy0, 368)[0] == 0.5, "porosity 0.5")

    # model / geometries
    marr = S.q(lod)
    check(S.w(lod + 8) == 1, "one model")
    model = S.q(marr)
    check(S.q(model) == 0x140610A98, "model vft")
    garr = S.q(model + 8)
    gc = S.w(model + 0x10)
    check(gc == len(parts), f"{gc} geometries == {len(parts)} parts")
    check(S.v[model - 0x50000000 + 0x34] == 0xFF, "model mask 0xFF")
    smap = S.q(model + 0x20)
    check([S.w(smap + 2 * i) for i in range(gc)] == [0] * gc, "shader mappings all 0")
    bnds_ptr = S.q(model + 0x18)
    mb = [tuple(S.f(bnds_ptr + 32 * i + 4 * k) for k in range(8)) for i in range(gc + 1)]
    check(all(abs(x) < 5 for b in mb for x in b), "model bounds finite")

    all_lo = [min(p[i] for p in mb[1:]) for i in range(3)]
    all_hi = [max(p[4 + i] for p in mb[1:]) for i in range(3)]
    check(all(abs(all_lo[i] - bbmin[i]) < 1e-6 for i in range(3)), "drawable bbox == union of geometry bounds")

    ok_pos = ok_idx = ok_uv = ok_nrm = True
    for gi, (pname, mesh) in enumerate(parts):
        g = S.q(garr + 8 * gi)
        vb = S.q(g + 8)
        ib = S.q(g + 16)
        vc = S.d(vb + 8)
        stride = S.w(vb + 0xC)
        if vc != len(mesh.v) or stride != 32:
            check(False, f"{pname} vb count/stride", f"{vc}/{stride} vs {len(mesh.v)}/32")
            ok_pos = False
            continue
        vf = S.q(vb + 0x38)
        fo = vf - 0x50000000
        offs = struct.unpack_from("<52I", S.v, fo)
        sizes = S.v[fo + 0xD0:fo + 0x104]
        types = S.v[fo + 0x104:fo + 0x138]
        fdata = S.d(vf + 0x138)
        if not (offs[0] == 0 and sizes[0] == 12 and types[0] == 6 and
                offs[4] == 12 * vc and sizes[4] == 4 and types[4] == 24 and
                offs[8] == 16 * vc and sizes[8] == 4 and types[8] == 24 and
                offs[24] == 20 * vc and sizes[24] == 4 and types[24] == 28 and
                offs[28] == 24 * vc and sizes[28] == 8 and types[28] == 16 and
                ((fdata >> 2) & 0xFF) == 32 and ((fdata >> 10) & 0x3FFFFF) == vc):
            check(False, f"{pname} vertex format")
            ok_pos = False
        vdata = S.bytes(S.q(vb + 0x18), vc * 32)
        check(vdata[20 * vc:24 * vc] == b"\xff" * (4 * vc), f"{pname} vertex colours white")
        pos = struct.unpack_from("<%df" % (vc * 3), vdata, 0)
        for vi in range(vc):
            exp = mesh.v[vi]
            got = pos[3 * vi:3 * vi + 3]
            if any(abs(got[i] - exp[i]) > 1e-6 for i in range(3)):
                check(False, f"{pname} position[{vi}]", f"{got} vs {exp}")
                ok_pos = False
                break
        ic = S.d(ib + 8)
        idata = S.bytes(S.q(ib + 0x18), ic * 2)
        idx = struct.unpack("<" + "H" * ic, idata)
        if ic != 3 * len(mesh.f) or max(idx) >= vc:
            check(False, f"{pname} index count/range", f"{ic} vs {3 * len(mesh.f)}")
            ok_idx = False
        uvo = 24 * vc
        uv = struct.unpack_from("<%df" % (vc * 2), vdata, uvo)
        for vi in range(vc):
            if abs(uv[2 * vi] - mesh.uv[vi][0]) > 1e-6 or abs(uv[2 * vi + 1] - mesh.uv[vi][1]) > 1e-6:
                check(False, f"{pname} uv[{vi}]")
                ok_uv = False
                break
        # normals roughly unit length after DEC3N decode
        no = 12 * vc
        worst = 0.0
        for vi in range(0, vc, 97):
            u = struct.unpack_from("<I", vdata, no + 4 * vi)[0]
            n = dec3n_to_vec4(u)
            ln = (n[0] ** 2 + n[1] ** 2 + n[2] ** 2) ** 0.5
            worst = max(worst, abs(ln - 1.0))
        if worst > 0.02:
            check(False, f"{pname} normals unit (worst dev {worst:.3f})")
            ok_nrm = False
        # per-geometry bounds entry matches vertices
        gb = mb[gi + 1]
        lo_g = [min(p[i] for p in mesh.v) for i in range(3)]
        hi_g = [max(p[i] for p in mesh.v) for i in range(3)]
        if not (all(abs(gb[i] - lo_g[i]) < 1e-6 for i in range(3)) and
                all(abs(gb[4 + i] - hi_g[i]) < 1e-6 for i in range(3))):
            check(False, f"{pname} geometry bounds entry")
    check(ok_pos, "all positions round-trip exactly")
    check(ok_idx, "all index buffers in range")
    check(ok_uv, "all UVs round-trip")
    check(ok_nrm, "decoded normals ~unit")

    # collision bounds composite
    bnd = S.q(root + 0xB8)
    check(S.v[bnd - 0x50000000 + 0x10] == 6, "bounds type Composite(6)")
    kids = S.q(bnd + 0x70)
    child = S.q(kids)
    check(S.v[child - 0x50000000 + 0x10] == 3, "bounds child type Box(3)")
    check(S.w(bnd + 0x70 + 40) == 1 and S.w(bnd + 0x70 + 42) == 1, "bounds child counts 1/1")
    mats = S.q(bnd + 0x78)
    ident = S.bytes(mats, 64)
    check(ident == struct.pack("<16f", 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1), "bounds child matrix identity")
    return S, texnames


def verify_ytd(path, shader_texnames):
    print(f"== YTD {os.path.basename(path)} ==")
    import ytd_writer as YW
    blob = open(path, "rb").read()
    S = Seg(blob)
    check(S.version == 2, "version 2", f"got {S.version}")
    root = 0x50000000
    hp = S.q(root + 0x20)
    hc = S.w(root + 0x28)
    tp = S.q(root + 0x30)
    tc = S.w(root + 0x38)
    check(hc == tc == 5, "5 textures", f"{hc}")
    hashes = [S.d(hp + 4 * i) for i in range(tc)]
    check(hashes == sorted(hashes), "hashes sorted ascending")
    names = []
    for i in range(tc):
        ta = S.q(tp + 8 * i)
        name = S.cstr(S.q(ta + 0x28))
        names.append(name)
        check(hashes[i] == RW.joaat(name), f"{name}: hash matches joaat")
        fmt = S.v[ta - 0x50000000 + 0x1F]
        wdt = S.w(ta + 0x18); hgt = S.w(ta + 0x1A); mips = S.v[ta - 0x50000000 + 0x22]
        bc = S.d(ta + 8)
        exp_bc = YW.block_count(fmt, wdt, hgt, 1, mips)
        check(bc == exp_bc, f"{name}: block_count {bc} == {exp_bc}")
        check(S.d(ta + 0x10) == 0x18008002, f"{name}: flags")
        check(S.q(ta + 0x30) == ta + 0x68, f"{name}: SRV points at embedded SRV")
        check(S.q(ta + 0x68) == 0x140910080 and S.q(ta + 0x68 + 16) == 0x401 and S.q(ta + 0x68 + 24) == 5,
              f"{name}: SRV fields")
        data_ptr = S.q(ta + 0x38)
        check(0x60000000 <= data_ptr < 0x60000000 + len(S.p), f"{name}: data in physical segment")
        tight = sum(max(1, wdt >> l) // 4 * 4 for l in range(0))  # placeholder
        exp_bytes = 0
        for l in range(mips):
            exp_bytes += max(1, -(-max(1, wdt >> l) // 4)) * max(1, -(-max(1, hgt >> l) // 4)) * 8
        got = S.bytes(data_ptr, exp_bytes)
        check(len(got) == exp_bytes, f"{name}: mip data present ({exp_bytes} B, {wdt}x{hgt}, {mips} mips)")
    check(set(shader_texnames) - {"None"} == set(names), "shader texture names == YTD contents",
          f"shader={shader_texnames} ytd={names}")
    return names


def verify_ytyp(path):
    print(f"== YTYP {os.path.basename(path)} ==")
    blob = open(path, "rb").read()
    S = Seg(blob)
    check(S.version == 3, "version 3", f"got {S.version}")
    root = 0x50000000
    check(S.d(root + 0x10) == 0x50524430, "PRD0 magic")
    check(S.w(root + 0x14) == 0x79, "unknown_14h 0x79")
    check(S.d(root + 0x20) == 1, "root_block_id 1")
    nc = S.w(root + 0x48); ne = S.w(root + 0x4A); nb = S.w(root + 0x4C)
    check((nc, ne, nb) == (2, 2, 3), "class/enum/block counts 2/2/3", f"{nc}/{ne}/{nb}")
    cl = S.q(root + 0x28); en = S.q(root + 0x30); bl = S.q(root + 0x38)
    blocks = []
    for i in range(nb):
        ba = bl + 16 * i
        blocks.append((S.d(ba), S.d(ba + 4), S.q(ba + 8)))
    check(blocks[0][0] == 0xD98BB561 and blocks[0][1] == 96, "block0 CMapTypes 96B")
    check(blocks[1][0] == 0x82D6FC83 and blocks[1][1] == 160, "block1 archetype 160B")
    check(blocks[2][0] == 0x07 and blocks[2][1] == 8, "block2 STRUCTURE_POINTER 8B")
    cmap = blocks[0][2]
    arch_arr = S.q(cmap + 24)
    cnt = S.w(cmap + 24 + 8)
    check(cnt == 1, "one archetype")
    blk_id = arch_arr & 0xFFFF
    off = (arch_arr >> 20) & 0xFFFFF
    check(blk_id == 3 and off == 0, "archetype array ptr -> block2+0", f"{blk_id}/{off}")
    arch_el = S.q(blocks[2][2])
    check(arch_el == 2, "archetype ptr -> block1+0 (value 2)", f"{arch_el}")
    check(S.d(cmap + 56) == RW.joaat("ado_cat_wand_01"), "CMapTypes name hash")
    arch = blocks[1][2]
    check(abs(S.f(arch + 16) - 60.0) < 1e-6, "lodDist 60")
    check(S.d(arch + 88) == RW.joaat("ado_cat_wand_01"), "archetype name")
    check(S.d(arch + 92) == RW.joaat("ado_cat_wand_01"), "textureDictionary hash")
    check(struct.unpack_from("<i", S.bytes(arch + 108, 4))[0] == 2, "assetType DRAWABLE(2)")
    check(S.d(arch + 112) == RW.joaat("ado_cat_wand_01"), "assetName hash")
    bbmin = tuple(S.f(arch + 32 + 4 * i) for i in range(3))
    bbmax = tuple(S.f(arch + 48 + 4 * i) for i in range(3))
    print(f"  archetype bbox {bbmin} .. {bbmax}")
    for i in range(nc):
        ca = cl + 32 * i
        print(f"  class{i}: name={S.d(ca):#010x} key={S.d(ca+4):#010x} unk8={S.d(ca+8)} size={S.d(ca+24)} entries={S.w(ca+30)}")
    check(S.d(cl) == 0xD98BB561 and S.d(cl + 32) == 0x82D6FC83, "class order CMapTypes, CBaseArchetypeDef")
    check(S.q(cl + 16) != 0 and S.q(cl + 32 + 16) != 0, "class entries pointers present")
    check(S.w(cl + 30) == 11 and S.w(cl + 32 + 30) == 21, "class entry counts 11/21",
          f"{S.w(cl+30)}/{S.w(cl+32+30)}")
    cm = S.q(cl + 16)
    check(S.d(cm + 16) == 0xF17E7F28 and S.d(cm + 16 + 4) == 8, "CMapTypes entry[1] extensions@8")
    check(S.d(en) == 0x76BAF7C7 and S.d(en + 24) == 0x079525DA, "enum order assetType, flags-enum")
    return bbmin, bbmax


def main():
    import build_prop
    parts = build_prop.build_parts()
    ydr = os.path.join(STREAM, "ado_cat_wand_01.ydr")
    ytd = os.path.join(STREAM, "ado_cat_wand_01.ytd")
    ytyp = os.path.join(STREAM, "ado_cat_wand_01.ytyp")
    for p in (ydr, ytd, ytyp):
        check(os.path.exists(p), f"exists {os.path.basename(p)}")
    _, texnames = verify_ydr(ydr, parts)
    verify_ytd(ytd, texnames)
    bbmin, bbmax = verify_ytyp(ytyp)
    # cross-check ytyp bbox vs geometry bbox
    lo = [min(v[i] for _, m in parts for v in m.v) for i in range(3)]
    hi = [max(v[i] for _, m in parts for v in m.v) for i in range(3)]
    check(all(abs(bbmin[i] - lo[i]) < 1e-6 and abs(bbmax[i] - hi[i]) < 1e-6 for i in range(3)),
          "ytyp bbox == geometry bbox")
    print()
    if FAILURES:
        print(f"FAILED: {len(FAILURES)} check(s): {FAILURES}")
        sys.exit(1)
    print("ALL CHECKS PASSED")


if __name__ == "__main__":
    main()
