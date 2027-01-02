#!/usr/bin/env python3
"""Per-part geometry builders for the Amethyst Rose parasol.

Every builder returns a Mesh in model space (metres, +Z shaft up,
origin at GRIP_CENTER, cat face toward +Y).  UVs are in game space.

Part list (one mesh per part; draw call per part):
  canopy          - dome + lathed rolled rim hem
  rib_tips        - 12 brass tips, one merged mesh
  crown           - hub/cap/ferrule + bow + ribbon tails + knot
  shaft           - wooden shaft + concealed brass collar
  finial          - turned cap + ball + faceted star gem
  cat_head        - face, inner ears, wrapped collar
  paw_l, paw_r    - hook shell, pads, collar bands, toe bands
  hook_band       - brass band + tiny bow + rosebud (on the cane hook)
Sections: A canopy, B ribs, C crown, D shaft, E finial, F cat, G hook.
"""
import math
import parasol_geom as G
from parasol_geom import (add, sub, mul, norm, cross, dot, vlerp, Mesh,
                          uv_of, canopy_point, canopy_normal, canopy_z,
                          tangent_frame, CANOPY_R, RIM_Z, RISE, PANELS)

TOP_Z = RIM_Z + RISE          # 0.430 canopy apex (excluding crown fittings)
RIB_N = 12
TIP_THETA0 = math.pi / 2      # one rib points +Y (12 o'clock, toward cat face)


def rib_theta(k):
    return TIP_THETA0 + 2 * math.pi * k / RIB_N


def rib_r(k):
    return 0.298


def rib_z(k):
    th = rib_theta(k)
    return canopy_z(rib_r(k), th) + 0.0075   # rib sits on the cloth surface


def rib_point(k, t):
    th = rib_theta(k)
    r = rib_r(k) * (1 - t)
    z = canopy_z(r, th) + 0.0075 * (1 - 0.35 * t)
    return (r * math.cos(th), r * math.sin(th), z)


# ================================================================ A canopy
def build_canopy():
    m = Mesh()
    rings = 14
    segs = 96
    # top surface (nk=0, wound up) and underside (nk=1, wound down) use
    # separate vertex copies so smooth normals do not cancel across sides.
    top_idx = []
    bot_idx = []
    for i in range(rings + 1):
        t = i / rings
        r = CANOPY_R * t
        trow, brow = [], []
        for j in range(segs):
            th = 2 * math.pi * j / segs
            p = canopy_point(r, th)
            # planar disc UV (top view) mapped into canopy_disc island
            u = 0.5 + (r / CANOPY_R) * math.cos(th) * 0.5
            v = 0.5 - (r / CANOPY_R) * math.sin(th) * 0.5
            uv = uv_of("canopy_disc", u, v)
            trow.append(m.vert(p, uv, nk=0))
            # underside sheet offset 2.2 mm below the top sheet: the two
            # sheets must NOT be coincident, or they z-fight (the wrong-
            # normal sheet wins depth ties and renders black in daylight)
            pb = canopy_point(r, th, dz=-0.0022)
            brow.append(m.vert(pb, uv, nk=1))
        top_idx.append(trow)
        bot_idx.append(brow)
    for i in range(rings):
        for j in range(segs):
            j2 = (j + 1) % segs
            m.quad(top_idx[i][j], top_idx[i + 1][j], top_idx[i + 1][j2], top_idx[i][j2])
            m.quad(bot_idx[i][j], bot_idx[i][j2], bot_idx[i + 1][j2], bot_idx[i + 1][j])
    # centre line: duplicate row0 verts folded (degenerate at r=0 is fine
    # because canopy_fitter hides it under the crown cap)
    # ---- lathed rolled rim hem (rect outer_lace, v chosen mid-band) ----
    # bead profile bottom->top (lathe winds outward in that order) bridging
    # the underside sheet edge (z=RIM_Z-0.0022) to the top sheet edge
    # (z=RIM_Z) at r=CANOPY_R, tucked onto both sheets at its ends
    hem_prof = [(0.3495, RIM_Z - 0.0028), (0.3540, RIM_Z - 0.0032),
                (0.3575, RIM_Z - 0.0024), (0.3592, RIM_Z - 0.0011),
                (0.3575, RIM_Z + 0.0002), (0.3540, RIM_Z + 0.0010),
                (0.3495, RIM_Z + 0.0006)]
    hem = G.lathe(hem_prof, "outer_lace", segs=96,
                  vmap=lambda z: 0.40 + 0.03 * (z - (RIM_Z - 0.0011)) / 0.0042)
    m.extend(hem)
    # scalloped lace edge: flattened bobbles around the rim (reference
    # canopy ends in a scalloped white lace border)
    for k in range(48):
        th = 2 * math.pi * k / 48
        radv = (math.cos(th), math.sin(th), 0)
        tanv = (-math.sin(th), math.cos(th), 0)
        cen = (0.3575 * math.cos(th), 0.3575 * math.sin(th), RIM_Z - 0.004)
        m.extend(G.sphere(cen, (0.020, 0.0045, 0.008), "outer_lace",
                          segs=8, rings=5, basis=(tanv, radv, (0, 0, 1))))
    return m


# ================================================================ B ribs
def build_rib_tips():
    m = Mesh()
    for k in range(RIB_N):
        th = rib_theta(k)
        rad, tan, up = tangent_frame(th)
        tip_r, tip_z = rib_r(k), rib_z(k)
        tip_p = (tip_r * math.cos(th), tip_r * math.sin(th), tip_z)
        # slender gold rib line over the cloth, crown -> rim (reference
        # shows gold ribs from hub to scalloped edge)
        ribpts = [canopy_point(r, th, dz=0.0038)
                  for r in (0.075, 0.14, 0.20, 0.26, 0.315, 0.345)]
        m.extend(G.tube(ribpts, lambda s: 0.0013, 6, "gold",
                        init_normal=up, cap=False))
        # brass collar ring at tip
        pts = [rib_point(k, 0),
               rib_point(k, 0.06),
               add(tip_p, mul(rad, -0.004))]
        collar = G.tube(pts, lambda s: 0.0033 + 0.0012 * s, 10, "gold",
                        init_normal=up, cap=False)
        m.extend(collar)
        # pointed tip cone extending past the cloth edge
        base = add(tip_p, mul(rad, -0.002))
        apex = add(tip_p, add(mul(rad, 0.018), mul(up, 0.002)))
        segs = 10
        ring0, ring1 = [], []
        for j in range(segs):
            a = 2 * math.pi * j / segs
            off = add(mul(tan, math.cos(a)), mul(up, math.sin(a)))
            ring0.append(m.vert(add(base, mul(off, 0.0028)), uv_of("gold", 0.2 + 0.1 * j / segs, 0.3)))
            ring1.append(m.vert(add(base, mul(off, 0.0016)), uv_of("gold", 0.2 + 0.1 * j / segs, 0.45)))
        for j in range(segs):
            j2 = (j + 1) % segs
            m.quad(ring0[j], ring0[j2], ring1[j2], ring1[j])
            m.tri(ring1[j], ring1[j2], m.vert(apex, uv_of("gold", 0.25, 0.85)))
        # small faceted bead near apex
        bc = add(base, mul(rad, 0.008))
        for jj in range(2):
            pass
        bead = G.sphere(bc, (0.0026, 0.0026, 0.0026), "gems", segs=8, rings=6)
        m.extend(bead)
    return m


# ================================================================ C crown
def build_crown():
    idx_after = []  # bow/ribbon parts need the same shaft top; built by caller merge
    m = Mesh()
    # hub underside disk above canopy
    hub_prof = [(0.0001, 0.424), (0.030, 0.424), (0.042, 0.431), (0.046, 0.438),
                (0.040, 0.444), (0.026, 0.448), (0.0001, 0.449)]
    m.extend(G.lathe(hub_prof, "shaft", segs=28,
                     vmap=lambda z: 0.55 + 0.3 * (z - 0.424) / 0.025))
    # cap (satin) + thin gold rings
    cap_prof = [(0.0001, 0.447), (0.024, 0.447), (0.030, 0.452), (0.031, 0.458),
                (0.028, 0.464), (0.020, 0.468), (0.0001, 0.469)]
    m.extend(G.lathe(cap_prof, "collar", segs=28,
                     vmap=lambda z: 0.15 + 0.6 * (z - 0.447) / 0.022))
    ring1 = G.torus((0, 0, 0.450), 0.0305, 0.0016, "gold", segs=28, tube_segs=6)
    ring2 = G.torus((0, 0, 0.461), 0.0295, 0.0014, "gold", segs=28, tube_segs=6)
    m.extend(ring1)
    m.extend(ring2)
    return m


def bow_knot(center, size):
    m = Mesh()
    # squashed rounded box knot
    m.extend(G.sphere(center, (size * 0.9, size * 0.7, size * 0.75), "collar",
                      segs=14, rings=10))
    return m


def bow_loop(center, base_dir, up_dir, side_dir, length, width, rect, curl_tip=True):
    """One bow loop: folded strap from knot out along base_dir, curling."""
    pts = [center,
           add(center, add(mul(base_dir, length * 0.35), mul(up_dir, width * 0.28))),
           add(center, add(mul(base_dir, length * 0.72), mul(up_dir, width * 0.10))),
           add(center, add(mul(base_dir, length * 0.95), mul(up_dir, -width * 0.12))),
           add(center, add(mul(base_dir, length), mul(up_dir, -width * 0.05)))]
    path = G.catmull(pts, 4)
    return G.ribbon(path, lambda s: width * (0.75 + 0.35 * math.sin(math.pi * min(1, s * 1.15))),
                    lambda s: 0.35 * math.sin(math.pi * s), 5, 0.0018, rect,
                    init_normal=side_dir)


def build_bow():
    m = Mesh()
    # bow sits on +X/+Y face of crown, knot above cap top (z 0.495), raised ~0.055
    knot = (0.028, 0.030, 0.490)
    out = norm((0.62, 0.62, 0.45))
    side = norm(cross((0, 0, 1), out))
    upv = norm(cross(out, side))
    m.extend(bow_knot(knot, 0.014))
    # two large loops: right loop toward +X/+Y-up, left loop toward -X/+Y-up
    # (reference bow spans roughly a third of the canopy diameter)
    d_r = norm(add(mul(out, 0.55), add(mul(side, 0.75), mul(upv, 0.55))))
    d_l = norm(add(mul(out, 0.55), add(mul(side, -0.75), mul(upv, 0.55))))
    m.extend(bow_loop(knot, d_r, upv, side, 0.088, 0.046, "bow_loop_r"))
    m.extend(bow_loop(knot, d_l, upv, side, 0.088, 0.046, "bow_loop_l"))
    # knot end fold (small strap hanging from knot front)
    fold_pts = [knot, add(knot, mul(out, 0.006)), add(knot, add(mul(out, 0.010), mul(upv, -0.010)))]
    m.extend(G.ribbon(G.catmull(fold_pts, 3), lambda s: 0.020, lambda s: 0.0, 4, 0.0018,
                      "collar", init_normal=side))
    return m, knot, {"out": out, "side": side, "up": upv}


def build_ribbon_tails(knot, frame):
    """Tails drape from the knot over the +X/+Y canopy slope (theta ~55deg,
    between the 30deg and 90deg roses), following the cloth down to the rim
    where they curl slightly below the rolled hem.  Gentle S-sway in theta."""
    m = Mesh()
    out, side, upv = frame["out"], frame["side"], frame["up"]

    def tail_path(theta0_deg, phase):
        pts = []
        # (r, lift above cloth) from near crown to just past rim, then curl down
        stops = [(0.045, 0.030), (0.10, 0.020), (0.17, 0.016), (0.24, 0.015),
                 (0.30, 0.014), (0.345, 0.012)]
        for r, lift in stops:
            th = math.radians(theta0_deg) + 0.10 * math.sin(phase + r * 9.0)
            pts.append(canopy_point(r, th, dz=lift))
        # off the rim: swing out, then hang freely down beside the canopy
        # in a long S-wave (reference tails fall ~0.48 m below the rim)
        hang = [(0.382, RIM_Z - 0.055, 0.00), (0.396, RIM_Z - 0.170, 0.055),
                (0.400, RIM_Z - 0.290, -0.045), (0.390, RIM_Z - 0.405, 0.050),
                (0.398, RIM_Z - 0.485, -0.010)]
        for rr, zz, dth in hang:
            th = math.radians(theta0_deg) + 0.10 * math.sin(phase + 3.1) + dth
            pts.append((rr * math.cos(th), rr * math.sin(th), zz))
        # start at the knot: prepend a short rise from knot to first stop
        pts = [knot] + pts
        return G.catmull(pts, 4)

    for theta0, rect, ph in ((50.0, "ribbon_a", 0.0), (63.0, "ribbon_b", 2.4)):
        path = tail_path(theta0, ph)
        m.extend(G.ribbon(path,
                          lambda s: 0.050 + 0.028 * s,
                          lambda s, ph=ph: 0.80 * math.sin(3.0 * s + ph), 6, 0.0016,
                          rect, init_normal=(0, 0, 1)))
    return m


def build_plume(knot, frame):
    # back bow loops: three further satin loops fanning up/back from the
    # knot, giving the full multi-loop bow silhouette of the reference
    m = Mesh()
    out, side, upv = frame["out"], frame["side"], frame["up"]
    for sgn, rect in ((-1, "bow_loop_l"), (1, "bow_loop_r")):
        d = norm(add(mul(upv, 1.15), add(mul(side, sgn * 0.55), mul(out, -0.35))))
        m.extend(bow_loop(knot, d, upv, side, 0.075, 0.040, rect))
    d = norm(add(mul(upv, 1.4), mul(out, -0.30)))
    m.extend(bow_loop(knot, d, upv, side, 0.070, 0.038, "bow_loop_r"))
    return m


# ================================================================ D shaft
SHAFT_TOP = 0.455
SHAFT_BOT = -0.770
COLLAR_BOT = -0.250
COLLAR_TOP = -0.170


def build_shaft():
    m = Mesh()
    prof = [(0.0001, SHAFT_BOT), (0.0085, SHAFT_BOT), (0.0098, SHAFT_BOT + 0.012),
            (0.0098, COLLAR_BOT - 0.010), (0.0104, COLLAR_BOT), (0.0110, -0.210),
            (0.0110, COLLAR_TOP), (0.0100, COLLAR_TOP + 0.008), (0.0096, -0.050),
            (0.0096, 0.100), (0.0092, 0.300), (0.0092, SHAFT_TOP), (0.0001, SHAFT_TOP)]
    shaft = G.lathe(prof, "shaft", segs=20,
                    vmap=lambda z: 0.06 + 0.82 * (z - SHAFT_BOT) / (SHAFT_TOP - SHAFT_BOT))
    m.extend(shaft)
    # concealed brass collar (polished band over the shaft, z -0.250..-0.170)
    cprof = [(0.0106, COLLAR_BOT), (0.0118, COLLAR_BOT + 0.006), (0.0118, COLLAR_TOP - 0.006),
             (0.0106, COLLAR_TOP)]
    m.extend(G.lathe(cprof, "gold", segs=20,
                     vmap=lambda z: 0.30 + 0.25 * (z - COLLAR_BOT) / (COLLAR_TOP - COLLAR_BOT)))
    # thin decorative rings at collar edges (no movable clasp)
    m.extend(G.torus((0, 0, COLLAR_BOT + 0.003), 0.0114, 0.0011, "gold", segs=24, tube_segs=6))
    m.extend(G.torus((0, 0, COLLAR_TOP - 0.003), 0.0114, 0.0011, "gold", segs=24, tube_segs=6))
    return m


# ================================================================ E finial
def build_finial():
    m = Mesh()
    prof = [(0.0092, 0.448), (0.0105, 0.452), (0.0115, 0.458), (0.0080, 0.464),
            (0.0108, 0.468), (0.0120, 0.473), (0.0090, 0.478), (0.0060, 0.481)]
    m.extend(G.lathe(prof, "finial", segs=20,
                     vmap=lambda z: 0.05 + 0.5 * (z - 0.448) / 0.033))
    # ball (faceted-look via low segs + star gem front/back)
    ball_c = (0, 0, 0.492)
    m.extend(G.sphere(ball_c, (0.0135, 0.0135, 0.0145), "finial", segs=16, rings=12))
    # brass ring at ball equator bottom
    m.extend(G.torus((0, 0, 0.4795), 0.0105, 0.0016, "gold", segs=24, tube_segs=6))
    m.extend(G.torus((0, 0, 0.5055), 0.0095, 0.0014, "gold", segs=24, tube_segs=6))
    # star gems floating front (+Y) and back (-Y) of the ball
    for sgn in (1, -1):
        nrm = (0, sgn, 0.12)
        nrm = norm(nrm)
        cen = add(ball_c, mul(nrm, 0.0132))
        basis_u = norm(cross(nrm, (0, 0, 1)))
        basis_v = norm(cross(basis_u, nrm))
        if sgn < 0:
            basis_u, basis_v = mul(basis_u, -1), mul(basis_v, -1)
        m.extend(G.star_prism(cen, basis_u, basis_v, nrm, 0.0095, 0.0042, 5, 0.0022,
                              "star_gem"))
    return m


# ================================================================ F cat on handle
def build_cat_head():
    """Purple cat clinging to the shaft just above the cane hook: head
    facing +Y, front paws gripping the shaft, enamel body/tail following
    the shaft down and around the hook (body tube in this mesh, uv island
    hook_band), pink star gem tucked inside the tail curl."""
    m = Mesh()
    hx, hy, hz = 0.006, 0.020, -0.548   # head centre, front of the shaft
    basis = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    m.extend(G.sphere((hx, hy, hz), (0.0345, 0.0285, 0.0320), "cat_face",
                      segs=24, rings=16, basis=basis, uv_mode="face_cyl"))
    # cheeks: two soft spheres low-front
    for sx in (-1, 1):
        cc = (hx + sx * 0.019, hy + 0.012, hz - 0.015)
        m.extend(G.sphere(cc, (0.0175, 0.0145, 0.0155), "cat_face", segs=16, rings=12,
                          basis=basis, uv_mode="face_cyl"))
    # muzzle: small forward bump
    mc = (hx, hy + 0.023, hz - 0.012)
    m.extend(G.sphere(mc, (0.0135, 0.0105, 0.0105), "cat_face", segs=16, rings=12,
                      basis=basis, uv_mode="face_cyl"))
    # ears: pointed cones at top corners, tilted slightly outward
    for sx in (-1, 1):
        base_c = (hx + sx * 0.0215, hy + 0.004, hz + 0.026)
        m.extend(G.cone_ear(base_c, 0.022, 0.0115, "ear", segs=12, flat=0.5,
                            tilt_dir=(sx * 0.45, 0, 1)))
    # front paws gripping the shaft below the cheeks
    for sx, island in ((-1, "paw_l"), (1, "paw_r")):
        pc = (hx + sx * 0.017, 0.010, hz - 0.034)
        m.extend(G.sphere(pc, (0.0105, 0.0095, 0.0155), island,
                          segs=14, rings=10, basis=basis, uv_mode="face_cyl"))
    # wrapped satin collar under the chin
    m.extend(G.torus((hx, hy - 0.004, hz - 0.026), 0.0205, 0.0090, "collar",
                     axis=(0, 0.25, 1), segs=24, tube_segs=10))
    # tiny bow on the collar front-left
    bk = (hx - 0.013, hy + 0.014, hz - 0.030)
    out = norm((-0.4, 0.85, -0.1))
    side = norm(cross((0, 0, 1), out))
    upv = norm(cross(out, side))
    m.extend(bow_knot(bk, 0.005))
    m.extend(bow_loop(bk, norm(add(mul(out, 0.4), add(mul(side, 0.55), mul(upv, 0.45)))),
                      upv, side, 0.020, 0.011, "collar"))
    m.extend(bow_loop(bk, norm(add(mul(out, 0.4), add(mul(side, -0.55), mul(upv, 0.45)))),
                      upv, side, 0.020, 0.011, "collar"))
    # enamel body + tail: tapered tube from the neck, down the shaft front,
    # then around the cane hook to its tip inside the curl
    body_pts = [(hx, 0.014, hz - 0.020), (0.010, 0.016, -0.612),
                (0.016, 0.018, -0.662), (0.028, 0.016, -0.716),
                (0.048, 0.013, -0.760), (0.068, 0.012, -0.768),
                (0.078, 0.012, -0.736), (0.072, 0.012, -0.702),
                (0.064, 0.012, -0.680)]
    m.extend(G.tube(G.catmull(body_pts, 4), lambda s: 0.021 - 0.010 * s, 12,
                    "hook_band", init_normal=(0, 1, 0)))
    # pink star gem tucked inside the tail curl
    sc = (0.049, 0.020, -0.714)
    sn = norm((0, 1, 0.15))
    su = norm(cross(sn, (0, 0, 1)))
    sv = norm(cross(su, sn))
    m.extend(G.star_prism(sc, su, sv, sn, 0.0135, 0.0060, 5, 0.0032, "star_gem"))
    return m


# ================================================================ G paws + hook
def cane_hook_points():
    # hook in +X/+Y plane curving from shaft bottom up; axis vertical-ish
    pts2d = [(-0.000, -0.770), (0.020, -0.782), (0.052, -0.776), (0.072, -0.752),
             (0.078, -0.718), (0.074, -0.688), (0.062, -0.670)]
    return [(x, 0.012, z) for x, z in pts2d]


def build_paw(side):
    """Two paws clasp the cane hook from front and back.
    side=+1 -> paw_l (front, +Y side, toes face +Y);
    side=-1 -> paw_r (back, -Y side, toes face -Y).
    The hook centreline passes (x~0.0755, y=0.012, z=-0.735); each paw
    centre is offset 0.0235 in Y so its inner face embeds in the hook tube."""
    m = Mesh()
    front = side > 0
    sgn = 1.0 if front else -1.0
    x = 0.0755
    cy = 0.012 + sgn * 0.0235
    island = "paw_l" if front else "paw_r"
    # gripping paw: ellipsoid shell against the hook, opening faces inward
    C = (x, cy, -0.735)
    basis = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    m.extend(G.sphere(C, (0.0215, 0.0195, 0.0305), island,
                      segs=18, rings=14, basis=basis, uv_mode="face_cyl"))
    # toe bumps on the outer face, three soft lobes
    for dz, rr in ((-0.016, 0.0085), (0.0, 0.0095), (0.016, 0.0085)):
        tc = (x, cy + sgn * 0.0165, -0.735 + dz)
        m.extend(G.sphere(tc, (rr * 0.9, rr * 0.75, rr), island,
                          segs=12, rings=10, basis=basis, uv_mode="face_cyl"))
    # collar band (satin torus hugging the upper paw, follows its taper)
    m.extend(G.torus((x, cy, -0.712), 0.0115, 0.0050, "collar", segs=20, tube_segs=8))
    # toe bands: three thin gold rings around the toe lobes (axis Y)
    for dz in (-0.016, 0.0, 0.016):
        m.extend(G.torus((x, cy + sgn * 0.0140, -0.735 + dz), 0.0090, 0.0016, "gold",
                         axis=(0, 1, 0), segs=16, tube_segs=6))
    return m


def build_canopy_hook_band():
    """Decorative brass band + tiny bow + rosebud on the cane hook curve."""
    m = Mesh()
    pts = cane_hook_points()
    # band follows hook centreline z -0.752..-0.688 area on the curve
    seg = pts[2:7]
    path = G.catmull(seg, 4)
    m.extend(G.tube(path, lambda s: 0.0115 + 0.0012 * math.sin(math.pi * s), 14,
                    "hook_band", init_normal=(0, 1, 0)))
    # tiny bow at hook front
    bk = (0.068, 0.034, -0.700)
    out = norm((0.55, 0.75, 0.15))
    side = norm(cross((0, 0, 1), out))
    upv = norm(cross(out, side))
    m.extend(bow_knot(bk, 0.0045))
    m.extend(bow_loop(bk, norm(add(mul(out, 0.35), add(mul(side, 0.6), mul(upv, 0.4)))),
                      upv, side, 0.016, 0.009, "hook_band"))
    m.extend(bow_loop(bk, norm(add(mul(out, 0.35), add(mul(side, -0.6), mul(upv, 0.4)))),
                      upv, side, 0.016, 0.009, "hook_band"))
    # rosebud beside bow
    m.extend(G.rosebud(add(bk, (0.010, 0.004, 0.012)), norm((0.4, 0.8, 0.45)), 0.011,
                       "rose_h0", "high"))
    return m
