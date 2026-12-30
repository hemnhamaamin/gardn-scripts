#!/usr/bin/env python3
"""Minimal RDR2 YTD (resource version 2) + RSC8 writer, in pure Python.

Ported from the published layout rules of Two-Play/openRAGE
(crates/rage-formats/src/texture/ytd_rdr2.rs, ytd.rs and
crates/rage-rpf/src/rpf8/mod.rs `stream_file`), MIT-compatible open-source
reference code studied for this build. Only BC1 (DXT1) textures are written;
that is all this pack needs (opaque sRGB albedo maps).

A written file is: 16-byte RSC8 header (version 2 in the low info byte,
compressor 0 = raw-deflate pages, as used by files in a RedM `stream`
folder), then the raw-DEFLATE stream of the system pages followed by the
graphics pages.
"""
import struct
import zlib

SYSTEM_BASE = 0x5000_0000
GRAPHICS_BASE = 0x6000_0000
ROOT_SIZE = 64
TEXTURE_SIZE = 0xB0
PAGE = 0x1_0000
PIXEL_ALIGN = 256
PAGES_INFO = 16
VERSION_RDR2 = 2
FLAGS = 0x1800_8002          # texture flags, pixels in graphics segment
FORMAT_BC1_SRGB = 72         # DXGI BC1_UNORM_SRGB
BLOCK_BYTES = 8              # BC1: 8 bytes per 4x4 block


def joaat(s: str) -> int:
    h = 0
    for c in s.encode():
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h


def _next_pow2(n: int) -> int:
    p = 1
    while p < n:
        p <<= 1
    return p


def _ceil16(n: int) -> int:
    return ((n + 15) // 16) * 16


def reserved_blocks(width, height, depth, levels, block_bytes=BLOCK_BYTES):
    """Port of rdr2_reserved_blocks for BC formats (4x4 blocks)."""
    per_block = 4
    mipped = levels > 1

    def padded(n):
        return _next_pow2(max(1, n)) if mipped else max(1, n)

    w, h, slices = padded(width), padded(height), padded(depth)
    total = 0
    for level in range(levels):
        def grid(side):
            mip = max(1, side >> level)
            return _ceil16_blocks(mip, per_block)
        cols, rows = grid(w), grid(h)
        while (cols * rows * block_bytes) % 256 != 0:
            cols += 8
        total += cols * rows
    return total * slices


def _ceil16_blocks(side, per_block):
    """ceil(side/per_block) rounded up to a multiple of 8 (the `grid` helper)."""
    n = (side + per_block - 1) // per_block
    return ((n + 7) // 8) * 8


def level_size(w, h, level, block_bytes=BLOCK_BYTES):
    mw = max(1, w >> level)
    mh = max(1, h >> level)
    return ((mw + 3) // 4) * ((mh + 3) // 4) * block_bytes


def expected_size(w, h, depth, levels, block_bytes=BLOCK_BYTES):
    return sum(level_size(w, h, l, block_bytes) for l in range(levels)) * max(1, depth)


# ---------------------------------------------------------------- BC1 codec

def _q565(r, g, b):
    return ((round(r / 255 * 31) & 31) << 11) | ((round(g / 255 * 63) & 63) << 5) | (round(b / 255 * 31) & 31)


def _x565(v):
    r = (v >> 11) & 31
    g = (v >> 5) & 63
    b = v & 31
    return ((r << 3) | (r >> 2), (g << 2) | (g >> 4), (b << 3) | (b >> 2))


def encode_bc1_block(px):
    """px: 16 (r,g,b) tuples of a 4x4 block. Returns 8 bytes."""
    lum = [0.299 * r + 0.587 * g + 0.114 * b for r, g, b in px]
    hi = px[lum.index(max(lum))]
    lo = px[lum.index(min(lum))]
    c0 = _q565(*hi)
    c1 = _q565(*lo)
    if c0 <= c1:
        c1 = c0 - 1 if c0 > 0 else 1
        if c0 <= c1:
            c0, c1 = c1 + 1, c1
    a = _x565(c0)
    b = _x565(c1)
    pal = [a, b,
           tuple((2 * a[i] + b[i]) // 3 for i in range(3)),
           tuple((a[i] + 2 * b[i]) // 3 for i in range(3))]
    bits = 0
    for i, p in enumerate(px):
        best, bd = 0, 1 << 30
        for j, c in enumerate(pal):
            d = (p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 + (p[2] - c[2]) ** 2
            if d < bd:
                bd, best = d, j
        bits |= best << (2 * i)
    return struct.pack("<HHI", c0, c1, bits)


def encode_bc1(pixels, w, h):
    """pixels: list of rows of (r,g,b,a). w,h multiples of 4. Returns bytes."""
    out = bytearray()
    for by in range(0, h, 4):
        for bx in range(0, w, 4):
            px = []
            for y in range(by, by + 4):
                for x in range(bx, bx + 4):
                    r, g, b, a = pixels[y][x]
                    px.append((r, g, b))
            out += encode_bc1_block(px)
    return bytes(out)


def decode_bc1(data, w, h):
    """Returns list of rows of (r,g,b,a); alpha is 255 unless c0<=c1 block."""
    rows = [[(0, 0, 0, 255)] * w for _ in range(h)]
    off = 0
    for by in range(0, h, 4):
        for bx in range(0, w, 4):
            c0, c1, bits = struct.unpack_from("<HHI", data, off)
            off += 8
            a, b = _x565(c0), _x565(c1)
            if c0 > c1:
                pal = [a + (255,), b + (255,),
                       tuple((2 * a[i] + b[i]) // 3 for i in range(3)) + (255,),
                       tuple((a[i] + 2 * b[i]) // 3 for i in range(3)) + (255,)]
            else:
                pal = [a + (255,), b + (255,),
                       tuple((a[i] + b[i]) // 2 for i in range(3)) + (255,),
                       (0, 0, 0, 0)]
            for i in range(16):
                idx = (bits >> (2 * i)) & 3
                rows[by + i // 4][bx + i % 4] = pal[idx]
    return rows


def mip_chain_bc1(pixels, w, h):
    """pixels: PIL Image RGB. Returns (concat_bytes, levels)."""
    from PIL import Image
    levels_data = []
    im = pixels.convert("RGB")
    lw, lh = w, h
    while True:
        px = im.load()
        rows = [[(*px[x, y][:3], 255) for x in range(lw)] for y in range(lh)]
        levels_data.append((lw, lh, encode_bc1(rows, lw, lh)))
        if lw <= 4 or lh <= 4:
            break
        nw, nh = max(4, lw // 2), max(4, lh // 2)
        im = im.resize((nw, nh), Image.BOX)
        lw, lh = nw, nh
    return b"".join(d for _, _, d in levels_data), len(levels_data)


# ------------------------------------------------------------------- layout

class _Segment:
    def __init__(self, base):
        self.data = bytearray()
        self.base = base

    def reserve(self, align, length):
        at = ((len(self.data) + align - 1) // align) * align
        if len(self.data) < at + length:
            self.data.extend(b"\x00" * (at + length - len(self.data)))
        return self.base + at

    def add(self, align, blob):
        at = self.reserve(align, len(blob))
        self.put(at, blob)
        return at

    def put(self, address, blob):
        at = address - self.base
        self.data[at:at + len(blob)] = blob

    def add_pixels(self, blob, reserved):
        at = self.reserve(PIXEL_ALIGN, reserved)
        self.put(at, blob)
        return at

    def finish(self):
        unit = 16 if len(self.data) < PAGE else PAGE
        pad = ((len(self.data) + unit - 1) // unit) * unit
        self.data.extend(b"\x00" * (pad - len(self.data)))
        return bytes(self.data)


def _new_slot_template():
    t = bytearray(TEXTURE_SIZE)
    struct.pack_into("<Q", t, 0x00, 0x1_4091_00B0)
    struct.pack_into("<I", t, 0x10, FLAGS)
    t[0x20] = 0x0D
    struct.pack_into("<I", t, 0x24, 0x1_0000)
    struct.pack_into("<Q", t, 0x68, 0x1_4091_0080)
    t[0x80] = 5
    return t


def _put_shape(t, w, h, depth, levels, reserved):
    struct.pack_into("<I", t, 0x08, reserved // BLOCK_BYTES)
    struct.pack_into("<I", t, 0x0C, BLOCK_BYTES)
    struct.pack_into("<H", t, 0x18, w)
    struct.pack_into("<H", t, 0x1A, h)
    struct.pack_into("<H", t, 0x1C, max(1, depth))
    t[0x1E] = 1                      # Texture2D
    t[0x1F] = FORMAT_BC1_SRGB & 0xFF
    t[0x22] = levels
    struct.pack_into("<Q", t, 0x78, 0x401 if depth <= 1 else 0x601)


def build_ytd(textures):
    """textures: list of dicts {name, width, height, depth, levels, data(BC1 tight)}.
    Returns complete .ytd file bytes (RSC8, raw-deflate pages)."""
    # sort by joaat(name) ascending; reject duplicate hashes
    slots = sorted(textures, key=lambda t: joaat(t["name"]))
    seen = {}
    for t in slots:
        hh = joaat(t["name"])
        if hh in seen:
            raise ValueError(f"duplicate texture hash: {t['name']} vs {seen[hh]}")
        seen[hh] = t["name"]
        exp = expected_size(t["width"], t["height"], t.get("depth", 1), t["levels"])
        if len(t["data"]) != exp:
            raise ValueError(f"{t['name']}: data {len(t['data'])} != expected {exp}")
        t["_reserved"] = reserved_blocks(t["width"], t["height"], t.get("depth", 1), t["levels"]) * BLOCK_BYTES

    system = _Segment(SYSTEM_BASE)
    graphics = _Segment(GRAPHICS_BASE)

    head = bytearray(ROOT_SIZE)
    head[0x18] = 1
    dictionary = system.add(16, bytes(head))
    structures = system.reserve(16, len(slots) * TEXTURE_SIZE)
    pages = system.reserve(16, PAGES_INFO + 8 * (1 + (1 if slots else 0)))
    lst = system.reserve(16, len(slots) * 8)

    names = []
    for t in slots:
        names.append(system.add(16, t["name"].encode() + b"\x00"))
    hashes_blob = b"".join(struct.pack("<I", joaat(t["name"])) for t in slots)
    hashes = system.add(16, hashes_blob) if slots else 0

    order = sorted(range(len(slots)), key=lambda i: -slots[i]["_reserved"])
    for i in order:
        t = slots[i]
        pixels = graphics.add_pixels(t["data"], t["_reserved"])
        at = structures + i * TEXTURE_SIZE
        tmpl = _new_slot_template()
        _put_shape(tmpl, t["width"], t["height"], t.get("depth", 1), t["levels"], t["_reserved"])
        struct.pack_into("<Q", tmpl, 0x28, names[i])
        struct.pack_into("<Q", tmpl, 0x30, at + 0x68)
        struct.pack_into("<Q", tmpl, 0x38, pixels)
        system.put(at, bytes(tmpl))
        system.put(lst + i * 8, struct.pack("<Q", at))

    for at, addr in ((0x20, hashes), (0x30, lst)):
        struct.pack_into("<Q", head, at, addr if slots else 0)
        struct.pack_into("<I", head, at + 8, (len(slots) << 16) | len(slots))
    system.put(dictionary, bytes(head))
    struct.pack_into("<I", system.data, (pages - SYSTEM_BASE) + 8, 1 | ((1 if graphics.data else 0) << 8))

    sys_pages = system.finish()
    gfx_pages = graphics.finish()
    return _stream_file(sys_pages, gfx_pages, VERSION_RDR2, deflate=True)


def _stream_file(system, graphics, version, deflate=True):
    pages = bytearray(system)
    pages.extend(b"\x00" * (_ceil16(len(pages)) - len(pages)))
    sys_len = len(pages)
    pages.extend(graphics)
    pages.extend(b"\x00" * (_ceil16(len(pages)) - len(pages)))
    gfx_len = len(pages) - sys_len
    flags = sys_len | ((version >> 4) & 0xF) | ((gfx_len | (version & 0xF)) << 32)
    info = version if deflate else (version | 0x1F << 8)
    out = bytearray()
    out += b"RSC8"
    out += struct.pack("<I", info)
    out += struct.pack("<Q", flags)
    if deflate:
        comp = zlib.compressobj(6, zlib.DEFLATED, -15)
        out += comp.compress(bytes(pages)) + comp.flush()
    else:
        out += pages
    return bytes(out)


# ------------------------------------------------------------------- parser

def parse_ytd(blob):
    """Parse a written .ytd back. Returns dict with header info + textures."""
    if blob[:4] != b"RSC8":
        raise ValueError("not RSC8")
    info, flags = struct.unpack_from("<IQ", blob, 4)
    compressor = (info >> 8) & 0x1F
    vlen = flags & 0xFFFF_FFF0
    plen = (flags >> 32) & 0xFFFF_FFF0
    version = ((flags & 0xF) << 4) | ((flags >> 32) & 0xF)
    total = vlen + plen
    body = blob[16:]
    if compressor == 0x1F:
        pages = body[:total]
    elif compressor == 1:
        raise ValueError("Oodle pages not supported by this checker")
    else:
        d = zlib.decompressobj(-15)
        pages = d.decompress(body)
        pages += d.flush()
    if len(pages) < total:
        raise ValueError(f"pages short: {len(pages)} < {total}")
    system, graphics = pages[:vlen], pages[vlen:total]

    def u64(seg, off):
        return struct.unpack_from("<Q", seg, off)[0]

    root = SYSTEM_BASE
    roff = root - SYSTEM_BASE
    list_ptr = u64(system, roff + 0x30)
    count = struct.unpack_from("<H", system, roff + 0x38)[0]
    hashes_ptr = u64(system, roff + 0x20)
    texs = []
    for i in range(count):
        tp = u64(system, list_ptr - SYSTEM_BASE + i * 8)
        toff = tp - SYSTEM_BASE
        name_ptr = u64(system, toff + 0x28)
        noff = name_ptr - SYSTEM_BASE
        end = system.index(b"\x00", noff)
        name = system[noff:end].decode()
        blocks, block = struct.unpack_from("<II", system, toff + 0x08)
        w, h = struct.unpack_from("<HH", system, toff + 0x18)
        depth = struct.unpack_from("<H", system, toff + 0x1C)[0]
        fmt = system[toff + 0x1F]
        levels = system[toff + 0x22]
        data_ptr = u64(system, toff + 0x38)
        exp = expected_size(w, h, depth, levels)
        goff = data_ptr - GRAPHICS_BASE
        texs.append(dict(name=name, width=w, height=h, depth=depth, format=fmt,
                         levels=levels, blocks=blocks, block=block,
                         data=bytes(graphics[goff:goff + exp]),
                         hash_ok=struct.unpack_from("<I", system, hashes_ptr - SYSTEM_BASE + i * 4)[0] == joaat(name)))
    return dict(info=info, compressor=compressor, version=version, vlen=vlen, plen=plen,
                count=count, textures=texs, system=bytes(system), graphics=bytes(graphics))
