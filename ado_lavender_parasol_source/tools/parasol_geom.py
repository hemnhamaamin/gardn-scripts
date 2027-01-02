#!/usr/bin/env python3
"""Procedural geometry for the Amethyst Rose parasol (ado_parasol_08).

Pure-python parametric builders shared by the Blender source builder
(make_blend.py) and the native YDR builder (build_ydr.py), so the
editable source scene and the shipped binary always describe the same
geometry.  All units are metres.

Local model space (RDR2 convention):
  +Z along the shaft, canopy at +Z, handle at -Z.
  Origin = GRIP_CENTER on the shaft (the intended hand grip).
  Cat face looks toward +Y.  Crown bow sits on the +X/+Y quadrant,
  ribbon tails flow down the +X side.
UVs are stored in *game* space (v=0 at the top of the 2048 atlas image,
matching DirectX/RAGE sampling).  make_blend.py flips v for Blender.
"""
import math

# ---------------------------------------------------------------- atlas
TEX = 2048
ATLAS = {
    # name: (x0, y0, x1, y1) in atlas pixels, y down from top.  Layout
    # verified pairwise-disjoint (see paint_textures.check_atlas).
    "canopy_disc": (24, 24, 936, 936),
    "bow_loop_l": (956, 24, 1386, 454),
    "bow_loop_r": (1406, 24, 1836, 454),
    "ribbon_a": (956, 474, 1386, 904),
    "ribbon_b": (1406, 474, 1836, 904),
    "gold": (1856, 24, 2024, 324),
    "leaf": (1856, 344, 2024, 634),
    "rose_h2": (1856, 654, 2024, 822),
    "outer_lace": (0, 956, 2048, 1226),
    "upper_lace": (0, 1246, 2048, 1406),
    "cat_face": (24, 1426, 464, 1866),
    "hook_band": (484, 1426, 924, 1866),
    "ear": (944, 1426, 1144, 1626),
    "paw_l": (1164, 1426, 1364, 1626),
    "paw_r": (1384, 1426, 1584, 1626),
    "collar": (1604, 1426, 1804, 1626),
    "shaft": (1824, 1426, 1984, 1846),
    "finial": (944, 1646, 1244, 1866),
    "gems": (1264, 1646, 1564, 1866),
    "star_gem": (1584, 1646, 1804, 1866),
    "rose_0": (24, 1886, 184, 2046),
    "rose_1": (204, 1886, 364, 2046),
    "rose_2": (384, 1886, 544, 2046),
    "rose_3": (564, 1886, 724, 2046),
    "rose_4": (744, 1886, 904, 2046),
    "rose_5": (924, 1886, 1084, 2046),
    "rose_6": (1104, 1886, 1264, 2046),
    "rose_7": (1284, 1886, 1444, 2046),
    "rose_8": (1464, 1886, 1624, 2046),
    "rose_h0": (1644, 1886, 1804, 2046),
    "rose_h1": (1824, 1886, 1984, 2046),
}


def uv_of(rect, u, v):
    x0, y0, x1, y1 = ATLAS[rect]
    return ((x0 + u * (x1 - x0)) / TEX, (y0 + v * (y1 - y0)) / TEX)


# ---------------------------------------------------------------- vec math
def add(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def mul(a, s):
    return (a[0] * s, a[1] * s, a[2] * s)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def norm(a):
    l = math.sqrt(dot(a, a)) or 1.0
    return (a[0] / l, a[1] / l, a[2] / l)


def vlerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)


def catmull(points, samples_per_seg):
    """Catmull-Rom spline through points, returns sampled polyline."""
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[i + 1], pts[i + 2]
        for s in range(samples_per_seg):
            t = s / samples_per_seg
            t2, t3 = t * t, t * t * t
            out.append(tuple(
                0.5 * ((2 * p1[k]) + (-p0[k] + p2[k]) * t +
                       (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t2 +
                       (-p0[k] + 3 * p1[k] - 3 * p2[k] + p3[k]) * t3)
                for k in range(3)))
    out.append(points[-1])
    return out


class Mesh:
    def __init__(self):
        self.v = []
        self.uv = []
        self.nk = []  # normal-group key per vertex (splits double-sided verts)
        self.f = []

    def vert(self, p, uv=(0.5, 0.5), nk=0):
        self.v.append(p)
        self.uv.append(uv)
        self.nk.append(nk)
        return len(self.v) - 1

    def tri(self, a, b, c):
        self.f.append((a, b, c))

    def quad(self, a, b, c, d):
        self.f.append((a, b, c))
        self.f.append((a, c, d))

    def extend(self, other):
        base = len(self.v)
        self.v.extend(other.v)
        self.uv.extend(other.uv)
        self.nk.extend(other.nk)
        self.f.extend((a + base, b + base, c + base) for a, b, c in other.f)


def grid_mesh(rows, cols, fn, wrap_u=False, flip=False, nk=0):
    """rows*cols grid; fn(i,j)->(pos,uv).  Returns Mesh (indices as tris)."""
    m = Mesh()
    ncols = cols if wrap_u else cols + 1
    idx = [[0] * ncols for _ in range(rows)]
    for i in range(rows):
        for j in range(ncols):
            jj = j % cols
            p, uv = fn(i, jj, j / cols)
            idx[i][j] = m.vert(p, uv, nk)
    for i in range(rows - 1):
        for j in range(cols):
            j2 = (j + 1) % ncols
            a, b = idx[i][j], idx[i][j2]
            c, d = idx[i + 1][j2], idx[i + 1][j]
            if flip:
                m.quad(a, d, c, b)
            else:
                m.quad(a, b, c, d)
    return m


def frames(points, init_normal):
    """Parallel-transport frames along a polyline. Returns (T, N, B) lists."""
    n = len(points)
    T = []
    for i in range(n):
        a = points[max(0, i - 1)]
        b = points[min(n - 1, i + 1)]
        T.append(norm(sub(b, a)))
    N0 = norm(sub(init_normal, mul(T[0], dot(init_normal, T[0]))))
    Ns, Bs = [], []
    cur = N0
    for i in range(n):
        cur = norm(sub(cur, mul(T[i], dot(cur, T[i]))))
        Ns.append(cur)
        Bs.append(cross(T[i], cur))
    return T, Ns, Bs


def tube(points, radius_fn, radial, rect, init_normal=(0, 1, 0), cap=True,
         v_scale=1.0, u_repeat=1.0):
    """Tube along points. radius_fn(s)->r. UV: u around (x repeat), v along."""
    T, Ns, Bs = frames(points, init_normal)
    n = len(points)

    def fn(i, j, fu):
        s = i / (n - 1)
        a = 2 * math.pi * (j / radial)
        off = add(mul(Ns[i], math.cos(a)), mul(Bs[i], math.sin(a)))
        p = add(points[i], mul(off, radius_fn(s)))
        return p, uv_of(rect, (fu * u_repeat) % 1.0, s * v_scale)

    m = grid_mesh(n, radial, fn, wrap_u=True)
    if cap:
        # start cap fan
        c0 = m.vert(points[0], uv_of(rect, 0.02, 0.0))
        c1 = m.vert(points[-1], uv_of(rect, 0.5, v_scale))
        ring0 = [0] * radial
        # first row verts are indices 0..radial-1 (grid row-major, wrap: cols verts)
        for j in range(radial):
            m.tri(c0, j + 1 if j + 1 < radial else 0, j)
        base = (n - 1) * radial
        for j in range(radial):
            m.tri(c1, base + j, base + (j + 1) % radial)
    return m


def ribbon(points, width_fn, roll_fn, across, thick, rect, init_normal=(0, 1, 0)):
    """Thick ribbon strip along points. UV: u across, v along."""
    T, Ns, Bs = frames(points, init_normal)
    n = len(points)
    m = Mesh()
    top, bot = [], []
    for i in range(n):
        s = i / (n - 1)
        roll = roll_fn(s)
        wdir = norm(add(mul(Ns[i], math.cos(roll)), mul(Bs[i], math.sin(roll))))
        ndir = norm(cross(wdir, T[i]))  # ribbon face normal
        w = width_fn(s) * 0.5
        row_t, row_b = [], []
        for j in range(across):
            f = j / (across - 1) - 0.5
            # slight cup across width
            cup = -0.10 * w * (1 - (2 * f) ** 2) * 0  # flat; cup added below via ndir offset
            base = add(points[i], mul(wdir, f * 2 * w))
            p_top = add(base, mul(ndir, 0.0012 + cup))
            p_bot = add(base, mul(ndir, -thick))
            row_t.append(m.vert(p_top, uv_of(rect, j / (across - 1), s)))
            row_b.append(m.vert(p_bot, uv_of(rect, j / (across - 1), s)))
        top.append(row_t)
        bot.append(row_b)
    for i in range(n - 1):
        for j in range(across - 1):
            m.quad(top[i][j], top[i][j + 1], top[i + 1][j + 1], top[i + 1][j])
            m.quad(bot[i][j], bot[i + 1][j], bot[i + 1][j + 1], bot[i][j + 1])
        m.quad(top[i][0], top[i + 1][0], bot[i + 1][0], bot[i][0])
        m.quad(top[i][-1], bot[i][-1], bot[i + 1][-1], top[i + 1][-1])
    return m


def sphere(center, radii, rect, segs=20, rings=14, basis=None, uv_mode="band",
           u_repeat=1.0):
    """Ellipsoid. basis=(bx,by,bz) local axes in world. uv_mode band|planar_front."""
    if basis is None:
        basis = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    bx, by, bz = basis

    def fn(i, j, fu):
        th = math.pi * i / rings          # polar from +bz
        ph = 2 * math.pi * (j / segs)
        d = (math.sin(th) * math.cos(ph), math.sin(th) * math.sin(ph), math.cos(th))
        p = add(center, add(add(mul(bx, d[0] * radii[0]), mul(by, d[1] * radii[1])),
                            mul(bz, d[2] * radii[2])))
        if uv_mode == "planar_front":
            u = 0.5 + d[0] * 0.5
            v = 0.5 - d[2] * 0.5
        elif uv_mode == "face_cyl":
            # azimuth around local z from +by (face dir), polar from +bz
            az = math.atan2(d[0], d[1])    # 0 at face centre
            u = 0.5 + az / (2 * math.pi)
            v = th / math.pi
        else:
            u = fu * u_repeat % 1.0
            v = i / rings
        return p, uv_of(rect, u % 1.0 if uv_mode == "face_cyl" else u, v)

    return grid_mesh(rings + 1, segs, fn, wrap_u=True, flip=True)


def cone_ear(base_c, height, radius, rect, segs=12, flat=0.45, tilt_dir=(1, 0, 0)):
    """Pointed ear: cone from base circle to apex, squashed in Y."""
    apex = add(base_c, (tilt_dir[0] * height * 0.25, 0, height))
    m = Mesh()
    ring = []
    for j in range(segs):
        a = 2 * math.pi * j / segs
        p = (base_c[0] + math.cos(a) * radius, base_c[1] + math.sin(a) * radius * flat,
             base_c[2] + math.sin(a) * radius * flat * 0.3)
        ring.append(m.vert(p, uv_of(rect, j / segs, 0.0)))
    top = m.vert(apex, uv_of(rect, 0.5, 1.0))
    cen = m.vert(base_c, uv_of(rect, 0.5, 0.0))
    for j in range(segs):
        m.tri(ring[j], ring[(j + 1) % segs], top)
        m.tri(ring[(j + 1) % segs], ring[j], cen)
    return m


def torus(center, R, r, rect, axis=(0, 0, 1), segs=24, tube_segs=8):
    ax = norm(axis)
    arb = (1, 0, 0) if abs(ax[0]) < 0.9 else (0, 1, 0)
    u = norm(cross(ax, arb))
    v = norm(cross(ax, u))

    def fn(i, j, fu):
        a = 2 * math.pi * i / segs
        b = 2 * math.pi * (j / tube_segs)
        cdir = add(mul(u, math.cos(a)), mul(v, math.sin(a)))
        p = add(center, add(mul(cdir, R + r * math.cos(b)), mul(ax, r * math.sin(b))))
        return p, uv_of(rect, fu, j / tube_segs)

    return grid_mesh(segs + 1, tube_segs, fn, wrap_u=False, flip=True)


def lathe(profile, rect, segs=20, vmap=None):
    """Surface of revolution around Z. profile=[(r,z),...] bottom->top.
    vmap(z)->v in rect overrides linear profile param."""
    n = len(profile)

    def fn(i, j, fu):
        r, z = profile[i]
        a = 2 * math.pi * j / segs
        p = (r * math.cos(a), r * math.sin(a), z)
        v = vmap(z) if vmap else i / (n - 1)
        return p, uv_of(rect, fu, v)

    m = grid_mesh(n, segs, fn, wrap_u=True)
    return m


def star_prism(center, basis_u, basis_v, normal, r_out, r_in, points, thick, rect):
    """Flat star polygon extruded along normal (front face toward +normal)."""
    poly = []
    for k in range(2 * points):
        a = math.pi * k / points - math.pi / 2
        r = r_out if k % 2 == 0 else r_in
        poly.append(add(center, add(mul(basis_u, math.cos(a) * r), mul(basis_v, math.sin(a) * r))))
    m = Mesh()
    fidx = []
    bidx = []
    for p in poly:
        u = 0.5 + dot(sub(p, center), basis_u) / (2 * r_out)
        v = 0.5 - dot(sub(p, center), basis_v) / (2 * r_out)
        fidx.append(m.vert(add(p, mul(normal, thick / 2)), uv_of(rect, u, v)))
        bidx.append(m.vert(add(p, mul(normal, -thick / 2)), uv_of(rect, u, v)))
    cf = m.vert(add(center, mul(normal, thick / 2)), uv_of(rect, 0.5, 0.5))
    cb = m.vert(add(center, mul(normal, -thick / 2)), uv_of(rect, 0.5, 0.5))
    nn = len(poly)
    for k in range(nn):
        k2 = (k + 1) % nn
        m.tri(cf, fidx[k2], fidx[k])
        m.tri(cb, bidx[k], bidx[k2])
        m.quad(fidx[k], bidx[k], bidx[k2], fidx[k2])
    return m


def leaf(center, dir_u, dir_v, normal, length, width, rect, fold=0.25):
    """Pointed leaf patch: rows along dir_u (length), cols across dir_v."""
    rows, cols = 5, 3
    m = Mesh()
    idx = []
    bidx = []
    for i in range(rows):
        t = i / (rows - 1)
        wprof = math.sin(math.pi * (0.12 + 0.76 * t)) * width * 0.5
        rowi = []
        browi = []
        for j in range(cols):
            f = j / (cols - 1) - 0.5
            p = add(center, add(mul(dir_u, (t - 0.5) * length),
                                add(mul(dir_v, f * 2 * wprof),
                                    mul(normal, (fold * width * (1 - abs(2 * f)) * math.sin(math.pi * t)
                                                 + 0.15 * width * math.sin(math.pi * t))))))
            uv = uv_of(rect, t, j / (cols - 1))
            rowi.append(m.vert(p, uv, nk=0))
            browi.append(m.vert(sub(p, mul(normal, 0.0012)), uv, nk=1))
        idx.append(rowi)
        bidx.append(browi)
    for i in range(rows - 1):
        for j in range(cols - 1):
            m.quad(idx[i][j], idx[i + 1][j], idx[i + 1][j + 1], idx[i][j + 1])
            m.quad(bidx[i][j], bidx[i][j + 1], bidx[i + 1][j + 1], bidx[i + 1][j])
    return m


# ---------------------------------------------------------------- canopy math
CANOPY_R = 0.355
RIM_Z = 0.270
RISE = 0.160
PANELS = 12


def canopy_z(r, theta=0.0):
    t = min(1.0, r / CANOPY_R)
    z = RIM_Z + RISE * (1 - t * t) ** 0.72
    # gentle panel swell between ribs
    z += 0.0035 * math.sin(PANELS * theta) * math.sin(math.pi * t)
    return z


def canopy_point(r, theta, dz=0.0):
    return (r * math.cos(theta), r * math.sin(theta), canopy_z(r, theta) + dz)


def canopy_normal(r, theta):
    e = 0.004
    p = canopy_point(r, theta)
    pr = canopy_point(min(CANOPY_R, r + e), theta)
    pt = canopy_point(r, theta + e / max(r, 0.01))
    n = norm(cross(sub(pt, p), sub(pr, p)))
    if n[2] < 0:
        n = mul(n, -1)
    return n


def tangent_frame(theta):
    """(radial, tangential, up) at canopy angle theta - approx frame."""
    rad = (math.cos(theta), math.sin(theta), 0.25)
    rad = norm((rad[0], rad[1], -0.35))
    tan = (-math.sin(theta), math.cos(theta), 0.0)
    up = norm(cross(tan, rad))
    if up[2] < 0:
        up = mul(up, -1)
    rad = norm(cross(up, tan))
    return rad, tan, up


# ---------------------------------------------------------------- roses
def rose(center, normal, radius, rect, detail="high", seed=0):
    """Layered cupped-petal rose facing along normal."""
    # build orthonormal basis (u,v) around normal, deterministic roll by seed
    arb = (1, 0, 0) if abs(normal[0]) < 0.9 else (0, 1, 0)
    u = norm(cross(normal, arb))
    v = norm(cross(normal, u))
    roll = seed * 1.7
    u2 = add(mul(u, math.cos(roll)), mul(v, math.sin(roll)))
    v2 = add(mul(u, -math.sin(roll)), mul(v, math.cos(roll)))
    u, v = u2, v2
    if detail == "high":
        rings = [(0.30, 0.95, 5, 5, 4), (0.62, 0.62, 8, 5, 4), (1.0, 0.30, 11, 4, 3)]
    elif detail == "med":
        rings = [(0.42, 0.85, 6, 4, 3), (1.0, 0.35, 9, 4, 3)]
    else:
        rings = [(1.0, 0.25, 8, 3, 2)]
    m = Mesh()
    for ri, (rfac, tilt, count, along, across) in enumerate(rings):
        base_r = radius * (0.16 + 0.30 * ri) if ri else radius * 0.14
        petal_len = radius * rfac * (1.15 if ri == len(rings) - 1 else 0.62)
        for k in range(count):
            ang = 2 * math.pi * k / count + ri * 0.55 + seed
            dirr = add(mul(u, math.cos(ang)), mul(v, math.sin(ang)))
            side = norm(cross(normal, dirr))
            # explicit petal grid (front sheet + back sheet share positions)
            cen_list = []
            side_list = []
            for i in range(along):
                t = i / (along - 1)
                rr = base_r + petal_len * t
                lift = radius * (0.34 * (1 - t) * (1 - tilt) + 0.30 * t * tilt
                                 + 0.10 * math.sin(t * math.pi) * (1 - 0.4 * ri))
                cen = add(center, add(mul(dirr, rr), mul(normal, lift)))
                wprof = petal_len * 0.34 * math.sin(math.pi * (0.15 + 0.7 * t)) + 0.001
                cen_list.append((cen, t, wprof))
            def petal_pos(cen, t, wprof, j):
                f = j / (across - 1) - 0.5
                return add(cen, add(mul(side, f * 2 * wprof),
                                    mul(normal, -0.16 * radius * f * f * (1 - t))))
            def petal_uv(p):
                # polar UV in the rose island
                loc_u = dot(sub(p, center), u) / radius
                loc_v = -dot(sub(p, center), v) / radius
                return uv_of(rect, 0.5 + 0.48 * loc_u, 0.5 + 0.48 * loc_v)
            idx = []
            bidx = []
            for cen, t, wprof in cen_list:
                rowi = []
                browi = []
                for j in range(across):
                    p = petal_pos(cen, t, wprof, j)
                    uv = petal_uv(p)
                    rowi.append(m.vert(p, uv, nk=0))
                    # back sheet offset behind the front sheet (never
                    # coincident: coincident sheets z-fight in game)
                    browi.append(m.vert(sub(p, mul(normal, 0.0012)), uv, nk=1))
                idx.append(rowi)
                bidx.append(browi)
            for i in range(along - 1):
                for j in range(across - 1):
                    m.quad(idx[i][j], idx[i + 1][j], idx[i + 1][j + 1], idx[i][j + 1])
                    m.quad(bidx[i][j], bidx[i][j + 1], bidx[i + 1][j + 1], bidx[i + 1][j])
            # stitched side + tip + base edges (closed petal solid)
            for i in range(along - 1):
                m.quad(idx[i][0], bidx[i][0], bidx[i + 1][0], idx[i + 1][0])
                m.quad(idx[i][across - 1], idx[i + 1][across - 1],
                       bidx[i + 1][across - 1], bidx[i][across - 1])
            for kk in range(across - 1):
                m.quad(idx[along - 1][kk], bidx[along - 1][kk],
                       bidx[along - 1][kk + 1], idx[along - 1][kk + 1])
                m.quad(idx[0][kk], idx[0][kk + 1], bidx[0][kk + 1], bidx[0][kk])
    # tight spiral centre cone
    cbase = add(center, mul(normal, radius * 0.30))
    apex = add(center, mul(normal, radius * 0.52))
    segs = 10 if detail == "high" else 8
    ring = []
    for j in range(segs):
        a = 2 * math.pi * j / segs
        p = add(cbase, mul(add(mul(u, math.cos(a)), mul(v, math.sin(a))), radius * 0.17))
        ring.append(m.vert(p, uv_of(rect, 0.5 + 0.15 * math.cos(a), 0.5 + 0.15 * math.sin(a))))
    top = m.vert(apex, uv_of(rect, 0.5, 0.5))
    for j in range(segs):
        m.tri(ring[j], ring[(j + 1) % segs], top)
    return m


def rosebud(center, normal, radius, rect, detail="high"):
    return rose(center, normal, radius * 0.55, rect, "low" if detail != "high" else "med", seed=3)
