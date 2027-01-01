#!/usr/bin/env python3
"""Assemble applied rose decorations (9 canopy roses + 3 handle roses),
leaves and gems onto the canopy / hook, returning them merged into the
corresponding part meshes.  Kept separate so builders stay readable."""
import math
import parasol_geom as G
from parasol_geom import add, mul, norm, cross, vlerp
import parasol_part_builders as P


def canopy_frame(theta_deg, r):
    th = math.radians(theta_deg)
    p = G.canopy_point(r, th, dz=0.0035)
    n = G.canopy_normal(r, th)
    rad, tan, up = G.tangent_frame(th)
    return th, p, n, rad, tan


def add_canopy_decorations(canopy):
    # roses 0 (12 o'clock, +Y, r 0.110) and 3 (6 o'clock, -Y, r 0.088)
    th, p, n, rad, tan = canopy_frame(90, 0.110)
    canopy.extend(G.rose(p, n, 0.047, "rose_0", "high", seed=0))
    th, p, n, rad, tan = canopy_frame(270, 0.088)
    canopy.extend(G.rose(p, n, 0.041, "rose_3", "high", seed=3))
    # roses 1,2,4,5 at r 0.205, 2 o'clock step 60 degrees (offset 15 deg)
    for deg, rect, seed in ((30, "rose_1", 1), (90, "rose_2", 2),
                            (210, "rose_4", 4), (270, "rose_5", 5)):
        th, p, n, rad, tan = canopy_frame(deg, 0.205)
        canopy.extend(G.rose(p, n, 0.052, "rose_1" if rect == "rose_1" else rect,
                             "high", seed=seed))
    # roses 6,7,8 at r 0.262, 10 o'clock step 60 degrees (offset 45 deg)
    for deg, rect, seed in ((70, "rose_6", 6), (250, "rose_7", 7), (310, "rose_8", 8)):
        th, p, n, rad, tan = canopy_frame(deg, 0.262)
        canopy.extend(G.rosebud(p, n, 0.034, rect, "high"))
    # leaves flanking roses 0, 2, 5, 7
    for deg, r in ((60, 0.150), (120, 0.150), (60, 0.245), (240, 0.245)):
        th = math.radians(deg)
        rad, tan, up = G.tangent_frame(th)
        c = G.canopy_point(r, th, dz=0.004)
        n = G.canopy_normal(r, th)
        canopy.extend(G.leaf(c, rad, tan, n, 0.055, 0.020, "leaf", fold=0.3))
    # amethyst gem studs between roses (r ~0.16)
    for deg in (45, 135, 225, 315):
        th = math.radians(deg)
        p = G.canopy_point(0.160, th, dz=0.006)
        canopy.extend(G.sphere(p, (0.0060, 0.0060, 0.0042), "gems", segs=10, rings=8))
    return canopy


def add_handle_roses(hook_band):
    # three roses crowning the hook band front (visible from front)
    spots = [((0.046, 0.037, -0.766), "rose_h0"),
             ((0.066, 0.040, -0.738), "rose_h1"),
             ((0.072, 0.036, -0.704), "rose_h2")]
    for c, rect in spots:
        n = norm((c[0] * 0.6, 1.0, 0.35))
        hook_band.extend(G.rose(c, n, 0.0155, rect, "med", seed=1))
    return hook_band
