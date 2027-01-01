#!/usr/bin/env python3
"""Standalone .ytd writer for ado_parasol_08 (RSC8 version 2).

TextureDictionary root (64 B) + BlockMap; entries are 176 B Rsc8Texture
blocks (80 B base + 24 B unknown + embedded 64 B SRV + 8 B unknown),
sorted by joaat(name) with a parallel hash array. Pixel data is padded to
block_count * block_stride (8 for BC1) and stored in the physical segment,
as RedForge's TextureBase::write_fields does. Block counts use RedForge's
`block_count` formula (verified: BC1 512x512/10 mips = 22144).
"""
import struct

import rsc8writer as RW

VERSION_YTD = 2
TEX_VFT = 0x1409100B0
SRV_VFT = 0x140910080
FLAGS = 0x18008002
TILE_STANDARD = 13
BF_BC1_UNORM = 71
BF_BC1_SRGB = 72


def block_count(fmt, width, height, depth, mips, flags=FLAGS):
    """RedForge `block_count` for BC1 (block_stride 8, block_pixel_count 4)."""
    bw, bh, bd = width, height, depth
    if mips > 1:
        bw = max(1, bw).bit_length() - 1
        bw = 1 << (bw if (1 << bw) == width else bw + 1)
        bh = max(1, bh).bit_length() - 1
        bh = 1 << (bh if (1 << bh) == height else bh + 1)
        bd = max(1, bd).bit_length() - 1
        bd = 1 << (bd if (1 << bd) == depth else bd + 1)
    bc = 0
    for _ in range(mips):
        bx = max(1, -(-bw // 4))
        by = max(1, -(-bh // 4))
        bx += (8 - bx % 8) % 8
        by += (8 - by % 8) % 8
        bc += bx * by * bd
        bw //= 2
        bh //= 2
    if flags == 0x18228002:
        bc += 0x2000
    return bc


def _next_pow2(n):
    p = 1
    while p < n:
        p <<= 1
    return p


def _texture_entry(w, t):
    bc = block_count(t["format"], t["width"], t["height"], 1, t["mips"])
    data = bytes(t["data"])
    target = bc * 8
    if len(data) < target:
        data = data + b"\x00" * (target - len(data))
    data_id = w.array(data, physical=True)
    name_id = w.string(t["name"])
    tid = w.reserve()
    b = RW.BlockBuf()
    # --- TextureBase (80 B) ---
    b.u64(TEX_VFT)
    b.u32(bc)
    b.u32(8)            # block_stride
    b.u32(FLAGS)
    b.u32(0)            # unknown_14h
    b.u16(t["width"])
    b.u16(t["height"])
    b.u16(1)            # depth
    b.u8(1)             # dimension TEXTURE_2D
    b.u8(t["format"])   # file_format
    b.u8(TILE_STANDARD)
    b.u8(0)             # anti_alias_type
    b.u8(t["mips"])
    b.u8(0); b.u8(0); b.u8(0)  # unknown_23..25h
    b.u16(1)            # usage_count
    b.ptr(name_id)
    b.ptr_offset(tid, 0x68)  # SRV embedded at +0x68
    b.ptr(data_id)
    b.u32(0)            # unknown_40h
    b.u32(0)            # unknown_44h
    b.u64(0)            # unknown_48h
    # --- unknown 0x50/0x58/0x60 ---
    b.u64(0); b.u64(0); b.u64(0)
    # --- embedded SRV (64 B) ---
    b.u64(SRV_VFT)
    b.u64(0)            # unknown_08h
    b.u64(0x401)        # TEXTURE_2D
    b.u64(5)            # unknown_18h
    b.zeros(32)
    b.u64(0)            # unknown_a8h
    assert len(b.data) == 176, len(b.data)
    w.set(tid, b)
    return tid


def build_ytd(textures):
    """textures: list of dicts {name, width, height, format, mips, data}
    where data is tight BC1 mip-chain bytes. Returns .ytd file bytes."""
    slots = sorted(textures, key=lambda t: RW.joaat(t["name"]))
    seen = {}
    for t in slots:
        # fix pow2 helper usage inside block_count (kept simple & exact for
        # power-of-two sizes; all our textures are POT)
        h = RW.joaat(t["name"])
        if h in seen:
            raise ValueError(f"duplicate texture hash: {t['name']} vs {seen[h]}")
        seen[h] = t["name"]
        t["width"] = _next_pow2(t["width"]) if t["width"] else t["width"]
    w = RW.Rsc8Writer()
    root = w.reserve()
    w.write_block_map()
    hashes = struct.pack("<%dI" % len(slots), *[RW.joaat(t["name"]) for t in slots])
    hashes_id = w.array(hashes) if slots else None
    tex_ids = [_texture_entry(w, t) for t in slots]
    arr_id = w.pointer_array(tex_ids) if slots else None
    b = RW.BlockBuf()
    b.u64(0)  # vft
    b.ptr(w.block_map)
    b.u64(0)         # unknown_10h
    b.u64(1)         # unknown_18h (usage count)
    b.ptr(hashes_id)
    b.u16(len(slots)); b.u16(len(slots)); b.u32(0)
    b.ptr(arr_id)
    b.u16(len(slots)); b.u16(len(slots)); b.u32(0)
    assert len(b.data) == 64
    w.set(root, b)
    return w.build(VERSION_YTD)
