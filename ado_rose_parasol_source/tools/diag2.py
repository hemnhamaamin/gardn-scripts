#!/usr/bin/env python3
"""Second-pass shading diagnostics:
- canopy sheet direction per normal-group x radial band
- mesh openness (boundary edge fraction) per part
- tangent handedness agreement (encoded w vs geometric expectation)
- extremal-face normals for shaft / rib_tips / crown
"""
import os
import struct
import sys
from collections import Counter, defaultdict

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
    return (a[0] / l, a[1] / l, a[2] / l) if l > 0 else (0.0, 0.0, 0.0)


def face_geom(mesh, f):
    p0, p1, p2 = mesh.v[f[0]], mesh.v[f[1]], mesh.v[f[2]]
    n = cross(sub(p1, p0), sub(p2, p0))
    cen = ((p0[0] + p1[0] + p2[0]) / 3, (p0[1] + p1[1] + p2[1]) / 3, (p0[2] + p1[2] + p2[2]) / 3)
    return cen, n


def canopy_bands(mesh):
    print("=== canopy per-nk radial bands (mean normal.z / mean radial dot) ===")
    nk = mesh.nk
    bands = [(0.0, 0.10), (0.10, 0.22), (0.22, 0.32), (0.32, 0.40)]
    stats = defaultdict(lambda: [0, 0.0, 0.0])
    for f in mesh.f:
        cen, n = face_geom(mesh, f)
        if dot(n, n) == 0:
            continue
        nn = norm(n)
        r = (cen[0] ** 2 + cen[1] ** 2) ** 0.5
        rad = norm((cen[0], cen[1], 0.0))
        for bi, (r0, r1) in enumerate(bands):
            if r0 <= r < r1:
                s = stats[(nk[f[0]], bi)]
                s[0] += 1; s[1] += nn[2]; s[2] += dot(nn, rad)
                break
    for key in sorted(stats):
        cnt, sz, sr = stats[key]
        print(f"  nk={key[0]} r[{bands[key[1]][0]:.2f},{bands[key[1]][1]:.2f}) faces={cnt:5d} "
              f"mean_nz={sz/cnt:+.3f} mean_radial={sr/cnt:+.3f}")


def openness(parts):
    print("=== openness (boundary-edge fraction; 0 = closed solid) ===")
    for name, mesh in parts:
        edges = Counter()
        for f in mesh.f:
            for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
                edges[(min(a, b), max(a, b))] += 1
        tot = len(edges)
        boundary = sum(1 for c in edges.values() if c == 1)
        nonman = sum(1 for c in edges.values() if c > 2)
        print(f"  {name:14s} edges={tot:6d} boundary={boundary:6d} ({100.0*boundary/max(tot,1):5.1f}%) nonmanifold={nonman}")


def dec3n_to_vec4(u):
    def comp(v):
        s = v & 0x200 != 0
        return ((v if s else (~v & 0xFFFFFFFF)) & 0x1FF) / (511.0 if s else -511.0)
    uw = (u >> 30) & 3
    return (comp(u & 0x3FF), comp((u >> 10) & 0x3FF), comp((u >> 20) & 0x3FF),
            -1.0 if uw == 3 else float(uw))


def tangent_handedness(parts, path):
    print("=== tangent handedness: encoded w vs geometric sign(cross(N,T).B) ===")
    import rsc8writer as RW
    blob = open(path, "rb").read()
    ver, vlen, plen, both = RW.read_loose(blob)
    vseg = both[:vlen]

    def q(a):
        return struct.unpack_from("<Q", vseg, a - 0x50000000)[0]

    def dd(a):
        return struct.unpack_from("<I", vseg, a - 0x50000000)[0]

    def w16(a):
        return struct.unpack_from("<H", vseg, a - 0x50000000)[0]

    root = 0x50000000
    model = q(q(q(root + 0x50)))
    garr = q(model + 8)
    for gi, (pname, mesh) in enumerate(parts):
        g = q(garr + 8 * gi)
        vb = q(g + 8)
        vc = dd(vb + 8)
        vf = q(vb + 0x38)
        fo = vf - 0x50000000
        offs = struct.unpack_from("<52I", vseg, fo)
        vbase = q(vb + 0x18) - 0x50000000
        # geometric N, T, B per vertex (area weighted; nk-split accumulation)
        acc = {}
        for f in mesh.f:
            cen, n = face_geom(mesh, f)
            p0, p1, p2 = mesh.v[f[0]], mesh.v[f[1]], mesh.v[f[2]]
            u0, v0 = mesh.uv[f[0]]; u1, v1 = mesh.uv[f[1]]; u2, v2 = mesh.uv[f[2]]
            e1 = sub(p1, p0); e2 = sub(p2, p0)
            det = (u1 - u0) * (v2 - v0) - (u2 - u0) * (v1 - v0)
            if abs(det) < 1e-14 or dot(n, n) == 0:
                continue
            T = tuple((e1[i] * (v2 - v0) - e2[i] * (v1 - v0)) / det for i in range(3))
            B = tuple((e2[i] * (u1 - u0) - e1[i] * (u2 - u0)) / det for i in range(3))
            for vi in f:
                a = acc.setdefault((vi, mesh.nk[vi]), [[0.0]*3, [0.0]*3, [0.0]*3])
                for i in range(3):
                    a[0][i] += n[i]; a[1][i] += T[i]; a[2][i] += B[i]
        to = offs[8]
        agree = disagree = undecided = 0
        for vi in range(min(vc, len(mesh.v))):
            a = acc.get((vi, mesh.nk[vi]))
            if not a:
                continue
            N = norm(tuple(a[0])); T = norm(tuple(a[1])); B = norm(tuple(a[2]))
            s = dot(cross(N, T), B)
            if abs(s) < 0.2:
                undecided += 1
                continue
            tu = struct.unpack_from("<I", vseg, vbase + to + 4 * vi)[0]
            t = dec3n_to_vec4(tu)
            expected = 1.0 if s > 0 else -1.0
            if t[3] == expected:
                agree += 1
            else:
                disagree += 1
        print(f"  {pname:14s} agree={agree:5d} disagree={disagree:5d} undecided={undecided:5d}")


def extremal(parts):
    print("=== extremal face normals ===")
    want = {
        "shaft": ("max+x face normal.x", lambda c: c[0], (1, 0, 0)),
        "rib_tips": ("max+r face radial", lambda c: c[0] ** 2 + c[1] ** 2, None),
        "crown": ("max+x face normal.x", lambda c: c[0], (1, 0, 0)),
        "finial": ("max+z face normal.z", lambda c: c[2], (0, 0, 1)),
    }
    for name, mesh in parts:
        if name not in want:
            continue
        label, keyfn, axis = want[name]
        best = None
        for f in mesh.f:
            cen, n = face_geom(mesh, f)
            if dot(n, n) == 0:
                continue
            if best is None or keyfn(cen) > keyfn(best[0]):
                best = (cen, norm(n))
        cen, nn = best
        if axis is None:
            rad = norm((cen[0], cen[1], 0.0))
            print(f"  {name:14s} {label}: cen={tuple(round(x,3) for x in cen)} normal={tuple(round(x,2) for x in nn)} dot_radial={dot(nn, rad):+.3f}")
        else:
            print(f"  {name:14s} {label}: cen={tuple(round(x,3) for x in cen)} normal={tuple(round(x,2) for x in nn)} dot_axis={dot(nn, axis):+.3f}")


def main():
    parts = build_prop.build_parts()
    canopy = dict(parts)["canopy"]
    canopy_bands(canopy)
    openness(parts)
    extremal(parts)
    tangent_handedness(parts, os.path.join(HERE, "..", "..", "ado_rose_parasol", "stream", "ado_parasol_08.ydr"))


if __name__ == "__main__":
    main()
