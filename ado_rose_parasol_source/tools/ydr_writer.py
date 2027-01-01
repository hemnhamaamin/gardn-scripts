#!/usr/bin/env python3
"""Native .ydr writer for ado_parasol_08 (RDR2 drawable, RSC8 version 162).

Layout follows RedForge's `formats/ydr` writers (Simomagy/RedForge) and the
byte patterns of a real working RedM prop (da_tipi_blanket01.ydr):

- Drawable (208 B) -> BlockMap, ShaderGroup(null TXD), Lod[High] ->
  DrawableLod (1 model) -> DrawableModel (64 B, 12 geometries) ->
  Geometry (64 B) -> VertexBuffer/IndexBuffer (non-interleaved SOA:
  positions, DEC3N normals, DEC3N tangents, white COLOUR, FLOAT2 UVs) + SRVs.
- One `standard` shader (joaat 0xBCF03FC1): 512 B constant buffer with 32
  vec4 slots (values = engine defaults copied from the reference prop),
  6 texture slots as sparse external TextureBase refs
  [tint palette, diffuse, bump, specular, specular2, detail-array-n], and
  the game-style parameter_data_size of 4256.
- Collision bounds: Composite (type 6) with one Basic Box child.

Vertex normals/tangents are smoothed per (position, normal-group) so UV
seams stay continuous; tangents carry the binormal handedness in w.
"""
import math
import struct

import rsc8writer as RW

VERSION_YDR = 162

# grcFvf slot indices
SLOT_POS, SLOT_NRM, SLOT_TAN, SLOT_COLOR, SLOT_UV0 = 0, 4, 8, 24, 28
# file element formats
FF_FLOAT3, FF_DEC3N, FF_TYPELESS2, FF_COLOUR = 6, 24, 16, 28
STRIDE = 12 + 4 + 4 + 4 + 8  # 32, matches the reference prop

STD_SHADER_HASH = 0xBCF03FC1
# texture slot hashes in shader9 order (tintpalette, diffuse, bump, specular,
# specular2, detailtexarrayn) - same order as the reference prop.
STD_TEX_HASHES = (0x2C8D7182, 0xC8E8C282, 0x1E77BF4C, 0xC6F46E79, 0x739E3D0D, 0x0CD27763)
# 32 constant-buffer params (hash, offset), dumped verbatim from the
# reference prop's `standard` shader (offsets 0..496 step 16).
STD_CBUF_PARAMS = [
    (0xFDD796CF, 0), (0xB51E2E8F, 16), (0xCC2FED8E, 32), (0xB5FE3ACB, 48),
    (0xFF11711D, 64), (0xF08653A5, 80), (0x93F106FF, 96), (0x48A892C5, 112),
    (0x9FE5F2B2, 128), (0xD6659424, 144), (0x3E9E055F, 160), (0xE7851D21, 176),
    (0x37120671, 192), (0x3942822D, 208), (0x1B5A9556, 224), (0x1C1ACF8C, 240),
    (0x48C7E72B, 256), (0x1A33BFED, 272), (0xA0C55C99, 288), (0xC4B7D819, 304),
    (0x9861B27C, 320), (0xF6712B81, 336), (0x32DD9FF5, 352), (0x66035C96, 368),
    (0x4620A35D, 384), (0xE9437406, 400), (0xA6934C16, 416), (0x5CE9B178, 432),
    (0x042A8B79, 448), (0xD87B4F49, 464), (0xFB382D27, 480), (0x381999F3, 496),
]
# Non-zero default values in the 512 B buffer (offset -> vec4), verbatim from
# the reference prop's standard shader.
STD_CBUF_VALUES = {
    16: (0.0, 1.0, 24.0, 24.0),   # detailsettings
    32: (-1.0, 0.0, 0.0, 0.0),    # detailindexoverride
    64: (1.0, 0.0, 0.0, 0.0),
    80: (1.0, 1.0, 1.0, 0.0),     # tintoverride
    240: (-1.0, 0.0, 0.0, 0.0),
    336: (1.0, 0.0, 0.0, 0.0),    # bumpiness
    352: (1.0, 0.0, 0.0, 0.0),    # wetnessmultiplier
    368: (0.5, 0.0, 0.0, 0.0),    # porosity
    480: (2.0, 0.0, 0.0, 0.0),    # puddlemaskscale
}
PARAM_DATA_SIZE = 4256
SRV_VFT = 0x140910080


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def _len(a):
    return math.sqrt(_dot(a, a))


def _norm(a):
    n = _len(a)
    return (a[0] / n, a[1] / n, a[2] / n) if n > 0 else (0.0, 0.0, 1.0)


def compute_normals_tangents(mesh):
    """Smooth per-vertex normals and tangents.

    Accumulation is keyed by (rounded position, normal-group) so coincident
    seam vertices (sphere poles, tube wraps) shade continuously, while
    double-sided sheets (different nk groups) keep opposed normals.
    """
    nv = len(mesh.v)
    nacc = {}
    tacc = {}
    bacc = {}

    def key(i):
        p = mesh.v[i]
        return (round(p[0] * 20000), round(p[1] * 20000), round(p[2] * 20000), mesh.nk[i])

    for a, b, c in mesh.f:
        pa, pb, pc = mesh.v[a], mesh.v[b], mesh.v[c]
        fn = _cross(_sub(pb, pa), _sub(pc, pa))
        area2 = _len(fn)
        if area2 <= 0:
            continue
        for i in (a, b, c):
            k = key(i)
            acc = nacc.setdefault(k, [0.0, 0.0, 0.0])
            acc[0] += fn[0]; acc[1] += fn[1]; acc[2] += fn[2]
        ua, ub, uc = mesh.uv[a], mesh.uv[b], mesh.uv[c]
        du1, dv1 = ub[0] - ua[0], ub[1] - ua[1]
        du2, dv2 = uc[0] - ua[0], uc[1] - ua[1]
        if max(abs(du1), abs(dv1), abs(du2), abs(dv2)) > 0.5:
            continue  # UV seam face: skip tangent contribution
        det = du1 * dv2 - du2 * dv1
        if abs(det) < 1e-12:
            continue
        e1, e2 = _sub(pb, pa), _sub(pc, pa)
        t = ((e1[0] * dv2 - e2[0] * dv1) / det, (e1[1] * dv2 - e2[1] * dv1) / det, (e1[2] * dv2 - e2[2] * dv1) / det)
        bn = ((e2[0] * du1 - e1[0] * du2) / det, (e2[1] * du1 - e1[1] * du2) / det, (e2[2] * du1 - e1[1] * du2) / det)
        w = area2
        for i in (a, b, c):
            k = key(i)
            ta = tacc.setdefault(k, [0.0, 0.0, 0.0])
            ba = bacc.setdefault(k, [0.0, 0.0, 0.0])
            ta[0] += t[0] * w; ta[1] += t[1] * w; ta[2] += t[2] * w
            ba[0] += bn[0] * w; ba[1] += bn[1] * w; ba[2] += bn[2] * w

    normals = []
    tangents = []
    for i in range(nv):
        k = key(i)
        n = _norm(tuple(nacc.get(k, (0.0, 0.0, 1.0))))
        normals.append(n)
        t = tacc.get(k)
        if t is None or _len(t) < 1e-12:
            arb = (1.0, 0.0, 0.0) if abs(n[0]) < 0.9 else (0.0, 1.0, 0.0)
            t = _norm(_cross(n, arb))
            w = 1.0
        else:
            # orthogonalize against N
            d = _dot(t, n)
            t = _norm((t[0] - n[0] * d, t[1] - n[1] * d, t[2] - n[2] * d))
            ba = bacc.get(k, (0.0, 0.0, 0.0))
            w = 1.0 if _dot(_cross(n, t), ba) >= 0 else -1.0
        tangents.append((t[0], t[1], t[2], w))
    return normals, tangents


def vec4_to_dec3n(v):
    """RedForge `FloatUtil.Vector4ToDec3N`."""
    def comp(f):
        s = f >= 0.0
        x = min(511, int(abs(f) * 511.0))
        return ((x if s else (~x & 0xFFFFFFFF)) & 0x1FF) + (0x200 if s else 0)
    uw = min(2, int(v[3])) if v[3] >= 0 else 3
    return (comp(v[0]) | (comp(v[1]) << 10) | (comp(v[2]) << 20) | (uw << 30)) & 0xFFFFFFFF


def mesh_bounds(mesh):
    xs = [p[0] for p in mesh.v]; ys = [p[1] for p in mesh.v]; zs = [p[2] for p in mesh.v]
    return (min(xs), min(ys), min(zs)), (max(xs), max(ys), max(zs))


def vertex_format_block(w, vertex_count):
    b = RW.BlockBuf()
    offsets = [0] * 52
    sizes = [0] * 52
    types = [0] * 52
    elems = [(SLOT_POS, FF_FLOAT3, 12), (SLOT_NRM, FF_DEC3N, 4),
             (SLOT_TAN, FF_DEC3N, 4), (SLOT_COLOR, FF_COLOUR, 4),
             (SLOT_UV0, FF_TYPELESS2, 8)]
    off = 0
    for slot, tp, sz in elems:
        offsets[slot] = off
        sizes[slot] = sz
        types[slot] = tp
        off += sz * vertex_count
    for o in offsets:
        b.u32(o)
    b.bytes(bytes(sizes))
    b.bytes(bytes(types))
    b.u32(1 + (STRIDE << 2) + (vertex_count << 10))
    return w.add(b)


def buffer_srv_block(w, dimension):
    b = RW.BlockBuf()
    b.u64(SRV_VFT)
    b.u64(0)
    b.u64(dimension)
    b.u64(5)
    b.zeros(32)
    return w.add(b)


def write_vertex_buffer(w, mesh, normals, tangents):
    nv = len(mesh.v)
    data = bytearray()
    for p in mesh.v:
        data += struct.pack("<3f", *p)
    for n in normals:
        data += struct.pack("<I", vec4_to_dec3n((n[0], n[1], n[2], 1.0)))
    for t in tangents:
        data += struct.pack("<I", vec4_to_dec3n(t))
    # vertex COLOUR (white): present in the reference prop's FVF. The
    # standard shader's ambient/AO term reads this stream; when it is
    # absent the term comes out black (prop looks fine only under
    # direct light).
    data += b"\xff\xff\xff\xff" * nv
    for uv in mesh.uv:
        data += struct.pack("<2f", uv[0], uv[1])
    fmt_id = vertex_format_block(w, nv)
    srv_id = buffer_srv_block(w, 0x104)  # BUFFER
    b = RW.BlockBuf()
    b.u64(0x140912400)
    b.u32(nv)
    b.u16(STRIDE)
    b.u16(0)
    b.u32(0x00209000)
    b.u32(0)
    b.ptr(w.array(bytes(data)))
    b.u64(0)
    b.u64(0)
    b.ptr(srv_id)
    b.ptr(fmt_id)
    return w.add(b)


def write_index_buffer(w, mesh):
    idx = []
    for a, b, c in mesh.f:
        idx += [a, b, c]
    data = struct.pack("<%dH" % len(idx), *idx)
    srv_id = buffer_srv_block(w, 0x104)
    b = RW.BlockBuf()
    b.u64(0x1409123E0)
    b.u32(len(idx))
    b.u16(2)
    b.u16(0)
    b.u32(0x0020A000)
    b.u32(0)
    b.ptr(w.array(data))
    b.u64(0)
    b.u64(0)
    b.ptr(srv_id)
    b.u64(0)
    return w.add(b)


def write_geometry(w, mesh):
    normals, tangents = compute_normals_tangents(mesh)
    vb = write_vertex_buffer(w, mesh, normals, tangents)
    ib = write_index_buffer(w, mesh)
    b = RW.BlockBuf()
    b.u64(0)  # vft (game files carry 0 here)
    b.ptr(vb)
    b.ptr(ib)
    b.u64(0)  # bone ids
    b.u64(0)  # unknown_20h
    b.u32(0)  # unknown_28h
    b.u16(0)  # bones_count
    b.u16(0)  # unknown_2eh
    b.u32(0)  # unknown_30h
    b.u32(0)  # unknown_34h
    b.u64(0)  # unknown_38h
    return w.add(b)


def _external_texture_base(w, name):
    """Sparse external texture ref, byte-pattern copied from the reference
    prop: name pointer at +0x28 and 0x20001 at +0x30, everything else 0."""
    name_id = w.string(name)
    b = RW.BlockBuf()
    b.zeros(0x28)
    b.ptr(name_id)
    b.u64(0x20001)
    b.zeros(80 - 0x38)
    return w.add(b)


def write_shader(w, tex_names):
    """One `standard` shader. tex_names: 6 names in slot order
    [tintpalette, diffuse, bump, specular, specular2, detailtexarrayn]."""
    tex_ids = [_external_texture_base(w, n) for n in tex_names]
    # constant buffer image (512 B, 4 identical copies in the param block)
    cbuf = bytearray(512)
    for off, v in STD_CBUF_VALUES.items():
        struct.pack_into("<4f", cbuf, off, *v)
    pid = w.reserve()
    b = RW.BlockBuf()
    for copy in range(4):
        b.ptr_offset(pid, 32 + copy * 512)
    for copy in range(4):
        b.bytes(bytes(cbuf))
    for copy in range(4):
        for t in tex_ids:
            b.ptr(t)
    b.pad_to(PARAM_DATA_SIZE)
    w.set(pid, b)
    # parameter data (counts + infos)
    infos = [(h, 0) for h in STD_TEX_HASHES] + \
            [(h, 3 | (16 << 20) | (off << 8)) for h, off in STD_CBUF_PARAMS]
    assert len(infos) == 38, len(infos)
    db = RW.BlockBuf()
    db.u8(1); db.u8(6); db.u8(0); db.u8(0)
    db.u32(len(infos))
    for h, dat in infos:
        db.u32(h); db.u32(dat)
    pdata_id = w.add(db)
    sb = RW.BlockBuf()
    sb.u32(STD_SHADER_HASH)
    sb.u32(0x6D657461)  # "meta"
    sb.ptr(pid)
    sb.ptr_offset(pid, 2080)  # texture refs (32 + 4*512)
    sb.u64(0)                 # unknowns: null (none)
    sb.ptr(pdata_id)
    sb.u64(0)
    sb.u64(0)
    sb.u8(0)      # unk_38
    sb.u8(0)      # draw bucket 0 (solid)
    sb.u16(PARAM_DATA_SIZE)
    sb.u8(1)      # draw_bucket_mask
    sb.u8(0xFF)   # unk_3d
    sb.u16(0)     # unk_3e
    return w.add(sb)


def write_shader_group(w, tex_names):
    shader_id = write_shader(w, tex_names)
    gid = w.reserve()
    b = RW.BlockBuf()
    b.u64(0)  # vft
    b.u64(0)  # embedded TXD: none (textures are external, by name)
    w.write_ptr_arr(b, [shader_id], capacity=1)
    b.u64(0)  # unk20 array
    b.u16(0); b.u16(0)
    b.u32(0)  # unk20 pad
    b.u64(0)  # unk30
    b.u64(0)  # unk38
    w.set(gid, b)
    return gid


def _bounds_base(w, btype, sphere_r, box_min, box_max):
    """Writes the shared 112 B bounds header into a fresh BlockBuf."""
    b = RW.BlockBuf()
    b.u64(0)               # vft
    b.u64(0)               # block map
    b.u8(btype)
    b.u8(0)                # unknown_11h
    b.u16(0)               # unknown_12h
    b.f32(sphere_r)
    b.u32(0)               # unknown_18h
    b.u32(0)               # unknown_1ch
    b.vec3(box_max)
    b.f32(0.0)             # margin
    b.vec3(box_min)
    b.u32(1)               # unknown_3ch
    center = tuple((box_min[i] + box_max[i]) / 2 for i in range(3))
    b.vec3(center)         # box_center
    b.u32(0)               # material
    b.vec3(center)         # sphere_center
    b.u32(0)               # material2
    b.vec3((0.0, 0.0, 0.0))  # inertia
    b.f32(0.0)             # mass
    return b


def write_bounds(w, box_min, box_max):
    """Composite bounds (type 6) with one Basic Box child, like the
    reference prop. Child block is written first (its own block)."""
    center = tuple((box_min[i] + box_max[i]) / 2 for i in range(3))
    radius = math.sqrt(sum((box_max[i] - center[i]) ** 2 for i in range(3)))
    # child (Basic, type 3 = Box, 112 B)
    cb = _bounds_base(w, 3, radius, box_min, box_max)
    child_id = w.add(cb)
    # identity matrix (column-major Mat4, as stored in RAGE)
    ident = struct.pack("<16f",
                        1, 0, 0, 0,
                        0, 1, 0, 0,
                        0, 0, 1, 0,
                        0, 0, 0, 1)
    matrices_id = w.array(ident)
    ptrs_id = w.pointer_array([child_id])
    b = _bounds_base(w, 6, radius, box_min, box_max)
    b.ptr(ptrs_id)
    b.ptr(matrices_id)
    b.ptr(matrices_id)
    b.u64(0)  # flags1
    b.u64(0)  # flags2
    b.u16(1)
    b.u16(1)
    b.u32(0)  # unknown_a4h
    b.u64(0)  # bvh
    b.pad_to(176)
    return w.add(b)


def write_model(w, meshes):
    """DrawableModel with one geometry per mesh; returns (id, bounds_list)."""
    bounds = []
    lo = [min(mesh_bounds(m)[0][i] for m in meshes) for i in range(3)]
    hi = [max(mesh_bounds(m)[1][i] for m in meshes) for i in range(3)]
    bounds.append((lo, hi))
    geom_ids = []
    for m in meshes:
        bounds.append(mesh_bounds(m))
        geom_ids.append(write_geometry(w, m))
    mid = w.reserve()
    b = RW.BlockBuf()
    b.u64(0x140610A98)
    w.write_ptr_arr(b, geom_ids, capacity=len(geom_ids))
    bdata = bytearray()
    for mn, mx in bounds:
        bdata += struct.pack("<8f", mn[0], mn[1], mn[2], 0.0, mx[0], mx[1], mx[2], 0.0)
    b.ptr(w.array(bytes(bdata)))
    smap = struct.pack("<%dH" % len(meshes), *([0] * len(meshes)))
    b.ptr(w.array(smap))
    b.u64(0)  # bone mapping
    b.u8(0); b.u8(0); b.u8(0); b.u8(0)  # bones_count, has_skin, bind_unk, bone_index
    b.u8(0xFF)  # mask
    b.u8(0)     # flags
    b.u16(len(meshes))
    b.u64(0)    # unknown_38h
    w.set(mid, b)
    return mid, (tuple(lo), tuple(hi))


def build_ydr(name, meshes, tex_names):
    """Builds a complete .ydr: one LOD (high), one model, len(meshes)
    geometries all using shader 0. tex_names = 6 shader texture names."""
    w = RW.Rsc8Writer()
    root = w.reserve()
    w.write_block_map()
    group_id = write_shader_group(w, tex_names)
    model_id, (lo, hi) = write_model(w, meshes)
    # DrawableLod (16 B) pointing at the single model
    lod_id = w.reserve()
    lb = RW.BlockBuf()
    w.write_ptr_arr(lb, [model_id], capacity=1)
    w.set(lod_id, lb)
    bounds_id = write_bounds(w, lo, hi)
    center = tuple((lo[i] + hi[i]) / 2 for i in range(3))
    radius = math.sqrt(sum((hi[i] - center[i]) ** 2 for i in range(3)))
    b = RW.BlockBuf()
    b.u64(0)  # DrawableBase vft
    b.ptr(w.block_map)
    b.ptr(group_id)
    b.u64(0)  # skeleton (static prop)
    b.vec3(center)
    b.f32(radius)
    b.vec3(lo)
    b.u32(0)  # unknown_3ch
    b.vec3(hi)
    b.u32(0)  # unknown_4ch
    b.ptr(lod_id)
    b.u64(0); b.u64(0); b.u64(0)  # med/low/vlow
    for _ in range(4):
        b.f32(10000.0)
    b.u32(0xFF01)  # mask_and_flags[0]: flags 1, mask 0xFF (built mask)
    b.u32(0); b.u32(0); b.u32(0)
    b.u64(0)  # joint limits
    b.u32(0)  # unknown_98h
    b.u16(0)  # num extra skeletons
    b.u16(0)  # unknown_9eh
    b.u64(0)  # extra skeletons ptr
    b.ptr(w.string(name))
    b.u64(0)  # unknown_b0h
    b.ptr(bounds_id)
    b.u64(0)  # sampler dictionary
    b.u64(0)  # unknown_c8h
    assert len(b.data) == 208, len(b.data)
    w.set(root, b)
    return w.build(VERSION_YDR)
