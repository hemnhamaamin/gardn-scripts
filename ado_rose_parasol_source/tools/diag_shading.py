#!/usr/bin/env python3
"""Shading diagnostic for the black-in-daylight bug.

Checks, independently of the writer:
1. Face winding direction per part (outwardness vs part centroid; extremal
   face normals for canopy top/bottom sheets).
2. Decoded YDR vertex normals/tangents (DEC3N) vs geometric expectations.
3. VertexFormat COLOR slot presence.
4. Texture channel statistics (diffuse/specular/normal PNGs).

Run: python3 diag_shading.py
"""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import build_prop


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def norm(a):
    l = (a[0] ** 2 + a[1] ** 2 + a[2] ** 2) ** 0.5
    return (a[0] / l, a[1] / l, a[2] / l) if l > 0 else (0, 0, 0)


def face_geom(mesh, f):
    p0, p1, p2 = mesh.v[f[0]], mesh.v[f[1]], mesh.v[f[2]]
    n = cross(sub(p1, p0), sub(p2, p0))
    cen = ((p0[0] + p1[0] + p2[0]) / 3, (p0[1] + p1[1] + p2[1]) / 3, (p0[2] + p1[2] + p2[2]) / 3)
    return cen, n


def audit_winding(parts):
    print("=== winding / outwardness per part ===")
    for name, mesh in parts:
        vs = mesh.v
        C = tuple(sum(v[i] for v in vs) / len(vs) for i in range(3))
        tot = pos = 0.0
        for f in mesh.f:
            cen, n = face_geom(mesh, f)
            area2 = (n[0] ** 2 + n[1] ** 2 + n[2] ** 2) ** 0.5
            if area2 == 0:
                continue
            d = dot(norm(n), norm(sub(cen, C)))
            tot += area2
            pos += area2 * d
        out = pos / tot if tot else 0.0
        flag = "OUTWARD ok" if out > 0.15 else ("INWARD?!" if out < -0.15 else "ambiguous")
        print(f"{name:14s} outwardness={out:+.3f}  {flag}")
        if name == "canopy":
            # split faces by normal-group key (top grid vs bottom grid vs decor)
            nk = getattr(mesh, "nk", None)
            print(f"  nk groups: {sorted(set(nk)) if nk else 'NONE'}")
            groups = {}
            for f in mesh.f:
                cen, n = face_geom(mesh, f)
                if (n[0] ** 2 + n[1] ** 2 + n[2] ** 2) ** 0.5 == 0:
                    continue
                key = nk[f[0]] if nk and f[0] < len(nk) else "?"
                groups.setdefault(key, []).append((cen, norm(n)))
            for key in sorted(groups, key=lambda k: str(k)):
                sel = groups[key]
                mz = sum(c[2] for c, _ in sel) / len(sel)
                up_acc = dn_acc = 0.0
                for cen, n in sel:
                    up_acc += dot(n, norm((cen[0], cen[1], cen[2] - 0.285)))
                    dn_acc += dot(n, norm((cen[0], cen[1], cen[2] - 0.475)))
                print(f"  nk={key!r}: faces={len(sel)} mean_cen_z={mz:.3f} "
                      f"dot_up_ref={up_acc/len(sel):+.3f} dot_down_ref={dn_acc/len(sel):+.3f}")
            # extremal non-degenerate faces
            faces = [(c, n) for sel in groups.values() for c, n in sel]
            top = max(faces, key=lambda t: t[0][2])
            bot = min(faces, key=lambda t: t[0][2])
            rim = max(faces, key=lambda t: t[0][0] ** 2 + t[0][1] ** 2)
            print(f"  topmost face cen={tuple(round(x,3) for x in top[0])} normal={tuple(round(x,2) for x in top[1])} (want +Z)")
            print(f"  bottom  face cen={tuple(round(x,3) for x in bot[0])} normal={tuple(round(x,2) for x in bot[1])} (want -Z)")
            print(f"  rim face cen={tuple(round(x,3) for x in rim[0])} normal={tuple(round(x,2) for x in rim[1])} (want +radial)")


def dec3n_to_vec4(u):
    def comp(v):
        s = v & 0x200 != 0
        return ((v if s else (~v & 0xFFFFFFFF)) & 0x1FF) / (511.0 if s else -511.0)
    uw = (u >> 30) & 3
    return (comp(u & 0x3FF), comp((u >> 10) & 0x3FF), comp((u >> 20) & 0x3FF),
            -1.0 if uw == 3 else float(uw))


def audit_ydr(parts, path):
    print("=== YDR decoded normals/tangents vs geometry ===")
    import rsc8writer as RW
    blob = open(path, "rb").read()
    ver, vlen, plen, both = RW.read_loose(blob)
    vseg = both[:vlen]

    def q(a):
        return struct.unpack_from("<Q", vseg, a - 0x50000000)[0]

    def d(a):
        return struct.unpack_from("<I", vseg, a - 0x50000000)[0]

    def w16(a):
        return struct.unpack_from("<H", vseg, a - 0x50000000)[0]

    root = 0x50000000
    model = q(q(q(root + 0x50)))
    garr = q(model + 8)
    gc = w16(model + 0x10)
    for gi, (pname, mesh) in enumerate(parts):
        g = q(garr + 8 * gi)
        vb = q(g + 8)
        vc = d(vb + 8)
        stride = w16(vb + 0xC)
        vf = q(vb + 0x38)
        fo = vf - 0x50000000
        offs = struct.unpack_from("<52I", vseg, fo)
        sizes = vseg[fo + 0xD0:fo + 0x104]
        types = vseg[fo + 0x104:fo + 0x138]
        vdata = vseg[q(vb + 0x18) - 0x50000000: q(vb + 0x18) - 0x50000000 + vc * stride]
        # geometric smooth normals (area-weighted, per-vertex)
        gn = [[0.0, 0.0, 0.0] for _ in mesh.v]
        for f in mesh.f:
            cen, n = face_geom(mesh, f)
            for vi in f:
                for i in range(3):
                    gn[vi][i] += n[i]
        gn = [norm(tuple(x)) for x in gn]
        # expected tangents from UV gradients
        gt = [[0.0, 0.0, 0.0] for _ in mesh.v]
        gb = [[0.0, 0.0, 0.0] for _ in mesh.v]
        for f in mesh.f:
            p0, p1, p2 = mesh.v[f[0]], mesh.v[f[1]], mesh.v[f[2]]
            u0, v0 = mesh.uv[f[0]]; u1, v1 = mesh.uv[f[1]]; u2, v2 = mesh.uv[f[2]]
            e1 = sub(p1, p0); e2 = sub(p2, p0)
            du1, dv1 = u1 - u0, v1 - v0
            du2, dv2 = u2 - u0, v2 - v0
            det = du1 * dv2 - du2 * dv1
            if abs(det) < 1e-12:
                continue
            T = tuple((e1[i] * dv2 - e2[i] * dv1) / det for i in range(3))
            B = tuple((e2[i] * du1 - e1[i] * du2) / det for i in range(3))
            for vi in f:
                for i in range(3):
                    gt[vi][i] += T[i]; gb[vi][i] += B[i]
        gt = [norm(tuple(x)) for x in gt]
        gb = [norm(tuple(x)) for x in gb]
        no, to = offs[4], offs[8]
        ndots = []; tdots = []; ws = {}
        for vi in range(vc):
            nu = struct.unpack_from("<I", vdata, no + 4 * vi)[0]
            tu = struct.unpack_from("<I", vdata, to + 4 * vi)[0]
            n = dec3n_to_vec4(nu); t = dec3n_to_vec4(tu)
            ws[t[3]] = ws.get(t[3], 0) + 1
            if vi < len(gn):
                ndots.append(dot(n[:3], gn[vi]))
                tdots.append(dot(t[:3], gt[vi]))
        md = min(ndots); ad = sum(ndots) / len(ndots)
        mt = min(tdots); at = sum(tdots) / len(tdots)
        print(f"{pname:14s} stride={stride} COLORsize={sizes[24]} normal.dot min={md:+.3f} mean={ad:+.3f} | tangent.dot min={mt:+.3f} mean={at:+.3f} | tangent.w hist={ws}")


def audit_textures():
    print("=== texture channel stats ===")
    from PIL import Image
    import numpy as np
    tdir = os.path.join(HERE, "..", "source", "textures")
    for suf in ("diffuse", "normal", "specular"):
        im = np.asarray(Image.open(os.path.join(tdir, f"ado_parasol_08_{suf}.png")).convert("RGB")).astype(float)
        means = [im[:, :, c].mean() for c in range(3)]
        print(f"{suf:9s} channel means R={means[0]:6.1f} G={means[1]:6.1f} B={means[2]:6.1f}  (0-255)")


def main():
    parts = build_prop.build_parts()
    audit_winding(parts)
    audit_ydr(parts, os.path.join(HERE, "..", "..", "ado_rose_parasol", "stream", "ado_parasol_08.ydr"))
    audit_textures()


if __name__ == "__main__":
    main()
