#!/usr/bin/env python3
"""BC1 (DXT1) codec + RAGE texture block accounting.

Block accounting ported from the local proven writer (openRAGE-derived):
block_count includes per-mip grid padding to 8-block multiples and the
256-byte row alignment rule; verified against RedForge's published test
vector (BC1 512x512, 10 mips, flags 0x18008002 -> 22144 blocks).
"""
import struct
import numpy as np
from PIL import Image

DXGI_BC1_UNORM_SRGB = 72
FLAGS = 0x18008002
BLOCK_BYTES = 8


def _next_pow2(n):
    p = 1
    while p < n:
        p <<= 1
    return p


def _ceil8_blocks(side, per_block=4):
    n = (side + per_block - 1) // per_block
    return ((n + 7) // 8) * 8


def reserved_blocks(width, height, depth, levels, block_bytes=BLOCK_BYTES):
    mipped = levels > 1

    def padded(n):
        return _next_pow2(max(1, n)) if mipped else max(1, n)

    w, h, slices = padded(width), padded(height), padded(depth)
    total = 0
    for level in range(levels):
        def grid(side):
            mip = max(1, side >> level)
            return _ceil8_blocks(mip)
        cols, rows = grid(w), grid(h)
        while (cols * rows * block_bytes) % 256 != 0:
            cols += 8
        total += cols * rows
    return total * slices


def block_count(width, height, depth, levels, flags=FLAGS):
    n = reserved_blocks(width, height, depth, levels)
    if flags == 0x18228002:
        n += 0x2000
    return n


def level_size(w, h, level, block_bytes=BLOCK_BYTES):
    mw = max(1, w >> level)
    mh = max(1, h >> level)
    return ((mw + 3) // 4) * ((mh + 3) // 4) * block_bytes


def expected_size(w, h, depth, levels, block_bytes=BLOCK_BYTES):
    return sum(level_size(w, h, l, block_bytes) for l in range(levels)) * max(1, depth)


def mip_levels_for(w, h):
    """Levels of the successive BOX-halving chain down to a 4x4 mip
    (matches mip_chain_bc1)."""
    n = 1
    cw, ch = w, h
    while cw > 4 or ch > 4:
        cw = max(4, cw // 2)
        ch = max(4, ch // 2)
        n += 1
    return n


def _q565(c):
    r = (np.round(c[:, 0] / 255 * 31).astype(np.uint32) & 31)
    g = (np.round(c[:, 1] / 255 * 63).astype(np.uint32) & 63)
    b = (np.round(c[:, 2] / 255 * 31).astype(np.uint32) & 31)
    return (r << 11) | (g << 5) | b


def _x565(c):
    r = ((c >> 11) & 31).astype(np.float32)
    g = ((c >> 5) & 63).astype(np.float32)
    b = (c & 31).astype(np.float32)
    return np.stack([r * 255 / 31, g * 255 / 63, b * 255 / 31], axis=1)


def encode_bc1_np(img):
    """img: HxWx3 uint8 numpy, H,W multiples of 4. Returns bytes."""
    img = np.asarray(img)
    h, w = img.shape[:2]
    assert h % 4 == 0 and w % 4 == 0, (w, h)
    P = (img.reshape(h // 4, 4, w // 4, 4, 3)
            .transpose(0, 2, 1, 3, 4)
            .reshape(-1, 16, 3).astype(np.float32))
    N = P.shape[0]
    lum = P @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    imax = lum.argmax(axis=1)
    imin = lum.argmin(axis=1)
    hi = P[np.arange(N), imax]
    lo = P[np.arange(N), imin]
    c0 = _q565(hi)
    c1 = _q565(lo)
    bad = c0 <= c1
    c1 = np.where(bad, np.where(c0 > 0, c0 - 1, 1), c1)
    bad2 = c0 <= c1
    c0 = np.where(bad2, np.minimum(c1 + 2, 0xFFFF), c0)
    c1 = np.where(bad2, np.minimum(c0 - 1, 0xFFFE), c1)
    a = _x565(c0)
    b = _x565(c1)
    pal = np.stack([a, b, (2 * a + b) / 3, (a + 2 * b) / 3], axis=1)
    d = ((P[:, :, None, :] - pal[:, None, :, :]) ** 2).sum(axis=-1)
    idx = d.argmin(axis=-1).astype(np.uint32)
    bits = np.zeros(N, dtype=np.uint32)
    for i in range(16):
        bits |= idx[:, i] << (2 * i)
    out = bytearray()
    pack = struct.Struct("<HHI").pack
    for i in range(N):
        out += pack(int(c0[i]), int(c1[i]), int(bits[i]))
    return bytes(out)


def decode_bc1_rows(data, w, h):
    rows = [[(0, 0, 0, 255)] * w for _ in range(h)]
    off = 0
    for by in range(0, h, 4):
        for bx in range(0, w, 4):
            c0, c1, bits = struct.unpack_from("<HHI", data, off)
            off += 8

            def x(c):
                return (((c >> 11) & 31) * 255 // 31, ((c >> 5) & 63) * 255 // 63, (c & 31) * 255 // 31)
            a, b = x(c0), x(c1)
            if c0 > c1:
                pal = [a, b, tuple((2 * a[i] + b[i]) // 3 for i in range(3)),
                       tuple((a[i] + 2 * b[i]) // 3 for i in range(3))]
            else:
                pal = [a, b, tuple((a[i] + b[i]) // 2 for i in range(3)), (0, 0, 0)]
            for i in range(16):
                rows[by + i // 4][bx + i % 4] = (*pal[(bits >> (2 * i)) & 3], 255)
    return rows


def mip_chain_bc1(image):
    """PIL RGB image -> (concat BC1 bytes mip0-first, levels, [dims])."""
    im = image.convert("RGB")
    lw, lh = im.size
    chunks = []
    dims = []
    while True:
        arr = np.asarray(im)
        # pad to multiple of 4 by edge clamp
        ph = (-lh) % 4
        pw = (-lw) % 4
        if pw or ph:
            arr = np.pad(arr, ((0, ph), (0, pw), (0, 0)), mode="edge")
        chunks.append(encode_bc1_np(arr))
        dims.append((lw, lh))
        if lw <= 4 or lh <= 4:
            break
        nw, nh = max(4, lw // 2), max(4, lh // 2)
        im = im.resize((nw, nh), Image.BOX)
        lw, lh = nw, nh
    return b"".join(chunks), len(chunks), dims


def write_dds(data, w, h, levels, dxgi=DXGI_BC1_UNORM_SRGB):
    """DDS file with DX10 header (BC1_UNORM_SRGB)."""
    hdr = bytearray(148)
    hdr[0:4] = b"DDS "
    # dwSize, flags, height, width, pitchOrLinearSize, depth, mipMapCount
    flags = 0x1 | 0x2 | 0x4 | 0x1000 | 0x20000 | 0x80000
    struct.pack_into("<IIIIIII", hdr, 4, 124, flags, h, w,
                     level_size(w, h, 0), 0, levels)
    # reserved1 11 u32 = 0 (already)
    # pixel format at 76: size 32, flags FOURCC, fourcc DX10
    struct.pack_into("<II", hdr, 76, 32, 0x4)
    hdr[84:88] = b"DX10"
    # caps at 108
    struct.pack_into("<I", hdr, 108, 0x1000)
    # DX10 ext at 128: dxgiFormat, resourceDimension=3 (TEXTURE2D), misc, arraySize=1, misc2
    struct.pack_into("<IIIII", hdr, 128, dxgi, 3, 0, 1, 0)
    return bytes(hdr) + data
