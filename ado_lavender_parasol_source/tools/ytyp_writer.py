#!/usr/bin/env python3
"""Native .ytyp writer for ado_parasol_08 (RSC8 meta, version 3).

Emits a CMapTypes file with a single CBaseArchetypeDef (DRAWABLE) archetype,
following RedForge's `formats/meta` writer semantics: data blocks are laid
out per MetaWriter (first block of each type, 8-byte alignment for types
>= 0x20), class/enum schema records are copied from the game's own RDR2
schema definitions (RSCC D98BB561 / 82D6FC83, RSCE 76BAF7C7 / 079525DA, as
published in RedForge's data/rdr2/schemas.txt), and the 0x60-byte file root
carries PRD0 / 0x79 / root_block_id 1.
"""
import struct

import rsc8writer as RW

VERSION_META = 3

# RscDataType codes
DT_STRUCTURE_POINTER = 0x07
DT_UNSIGNED_LONG = 0x17
DT_UNSIGNED_INT = 0x15
DT_FLOAT = 0x21
DT_FLOAT_XYZ = 0x33
DT_HASH = 0x4A
DT_ARRAY = 0x52
DT_STRUCTURE = 0x05
DT_INT_ENUM = 0x62

CMAPTYPES = 0xD98BB561
CMAPTYPES_KEY = 249887037
CMAPTYPES_UNK8 = 768
CMAPTYPES_SIZE = 96
# (name, offset, data_type, ref_index, type_name) - verbatim from RSCC D98BB561
CMAPTYPES_ENTRIES = [
    (0x00000100, 0, DT_STRUCTURE_POINTER, 0, 0),
    (0xF17E7F28, 8, DT_ARRAY, 0, 0),
    (0x00000100, 0, DT_STRUCTURE_POINTER, 0, 0),
    (0x018A3B1B, 24, DT_ARRAY, 2, 0),
    (0x00000100, 0, DT_STRUCTURE_POINTER, 0, 0),
    (0x069ADF93, 40, DT_ARRAY, 4, 0),
    (0xE6E17F14, 56, DT_HASH, 0, 0),
    (0x00000100, 0, DT_HASH, 0, 0),
    (0x3C6F8844, 64, DT_ARRAY, 7, 0),
    (0x00000100, 0, DT_STRUCTURE, 0, 0x46AD6DFF),
    (0x65E9D4EB, 80, DT_ARRAY, 9, 0),
]

ARCHETYPE = 0x82D6FC83
ARCHETYPE_KEY = 1841055807
ARCHETYPE_UNK8 = 1024
ARCHETYPE_SIZE = 160
# verbatim from RSCC 82D6FC83
ARCHETYPE_ENTRIES = [
    (0xC067A638, 8, DT_UNSIGNED_LONG, 0, 0),          # loadFlags
    (0xBF74DFA7, 16, DT_FLOAT, 0, 0),                 # lodDist
    (0x67D26872, 20, DT_UNSIGNED_INT, 0, 0),          # flags
    (0x8F215E15, 24, DT_UNSIGNED_INT, 0, 0),          # avoidanceflags
    (0x6C1523E4, 28, DT_UNSIGNED_INT, 0, 0),          # specialAttribute
    (0xD9EF8236, 32, DT_FLOAT_XYZ, 0, 0),             # bbMin
    (0xE78AA618, 48, DT_FLOAT_XYZ, 0, 0),             # bbMax
    (0xD61872FF, 64, DT_FLOAT_XYZ, 0, 0),             # bsCentre
    (0x82E8C5DE, 80, DT_FLOAT, 0, 0),                 # bsRadius
    (0xAD5D5B4C, 84, DT_FLOAT, 0, 0),                 # hdTextureDist
    (0xE6E17F14, 88, DT_HASH, 0, 0),                  # name
    (0x75D215A1, 92, DT_HASH, 0, 0),                  # textureDictionary
    (0x19471791, 96, DT_HASH, 0, 0),                  # clipDictionary
    (0xFC1FB6FB, 100, DT_HASH, 0, 0),                 # drawableDictionary
    (0xD3C717FC, 104, DT_HASH, 0, 0),                 # physicsDictionary
    (0x069004B2, 108, DT_INT_ENUM, 0, 0x76BAF7C7),    # assetType
    (0x9A77C7C5, 112, DT_HASH, 0, 0),                 # assetName
    (0x00000100, 0, DT_STRUCTURE_POINTER, 0, 0),
    (0xF17E7F28, 120, DT_ARRAY, 17, 0),               # extensions
    (0x9A7B6E6D, 136, DT_UNSIGNED_LONG, 0, 0),        # guid
    (0x07D164A8, 144, DT_INT_ENUM, 0, 0x079525DA),    # iypiqkia_0x07d164a8
]

ENUM_ASSET_TYPE = 0x76BAF7C7
ENUM_ASSET_TYPE_KEY = 1561968235
ENUM_ASSET_TYPE_VALUES = [
    (0x0B4F1FED, 0), (0x22097FE7, 1), (0x07C0CB71, 2), (0x5E2F6A14, 3), (0xF8051E71, 4),
]
ASSET_TYPE_DRAWABLE = 2

ENUM_ARCHETYPE_FLAGS = 0x079525DA
ENUM_ARCHETYPE_FLAGS_KEY = 3087975696
ENUM_ARCHETYPE_FLAGS_VALUES = [
    (0x9B931532, 0), (0xAD1EED63, 1), (0x19341C87, 2), (0x7CD164E4, 3),
    (0x70069A13, 4), (0x2BE5C1FB, 5), (0x65D4F74A, 6), (0x830170E5, 7),
]


def _meta_ptr(block_index, offset):
    """MetaWriter pointer: 1-based block id low bits, offset at bits 20+."""
    return ((block_index + 1) & 0xFFFF) | ((offset & 0xFFFFF) << 20)


def _class_entries_block(w, entries):
    b = RW.BlockBuf()
    for name, off, dt, ref, tn in entries:
        b.u32(name)
        b.i32(off)
        b.u8(dt)
        b.u8(0)       # unknown_9h
        b.u16(ref)
        b.u32(tn)
    return w.array(bytes(b.data))


def _enum_values_block(w, values):
    b = RW.BlockBuf()
    for name_hash, value in values:
        b.i64(value)
        b.u32(name_hash)
        b.u32(0)      # value unknown
    return w.array(bytes(b.data))


def build_ytyp(name, texture_dictionary, bb_min, bb_max, lod_dist=60.0, hd_texture_dist=40.0):
    """Builds ado_parasol_08.ytyp bytes: one DRAWABLE archetype named `name`
    using texture dictionary `texture_dictionary` (both plain names; hashed
    here)."""
    name_hash = RW.joaat(name)
    txd_hash = RW.joaat(texture_dictionary)
    center = tuple((bb_min[i] + bb_max[i]) / 2 for i in range(3))
    radius = (sum((bb_max[i] - center[i]) ** 2 for i in range(3))) ** 0.5

    # --- data block 1: the archetype (created first by MetaWriter order:
    # write_object(root) reserves block 0 for CMapTypes, then writing the
    # archetypes array creates the archetype block, then the pointer array).
    arch = bytearray(ARCHETYPE_SIZE)
    struct.pack_into("<Q", arch, 8, 0)                    # loadFlags
    struct.pack_into("<f", arch, 16, lod_dist)            # lodDist
    struct.pack_into("<I", arch, 20, 0)                   # flags
    struct.pack_into("<I", arch, 24, 0)                   # avoidanceflags
    struct.pack_into("<I", arch, 28, 0)                   # specialAttribute
    struct.pack_into("<4f", arch, 32, *bb_min, 0.0)       # bbMin (XYZ slot)
    struct.pack_into("<4f", arch, 48, *bb_max, 0.0)       # bbMax
    struct.pack_into("<4f", arch, 64, *center, 0.0)       # bsCentre
    struct.pack_into("<f", arch, 80, radius)              # bsRadius
    struct.pack_into("<f", arch, 84, hd_texture_dist)     # hdTextureDist
    struct.pack_into("<I", arch, 88, name_hash)           # name
    struct.pack_into("<I", arch, 92, txd_hash)            # textureDictionary
    struct.pack_into("<i", arch, 108, ASSET_TYPE_DRAWABLE)  # assetType
    struct.pack_into("<I", arch, 112, name_hash)          # assetName
    # @120 extensions MetaArray: zero; @136 guid: 0; @144 enum: 0

    arch_ptr = _meta_ptr(1, 0)
    ptr_array = struct.pack("<Q", arch_ptr)
    # --- data block 0: CMapTypes root struct
    root_data = bytearray(CMAPTYPES_SIZE)
    struct.pack_into("<QHHI", root_data, 24, _meta_ptr(2, 0), 1, 1, 0)  # archetypes
    struct.pack_into("<I", root_data, 56, name_hash)                     # name

    data_blocks = [
        (CMAPTYPES, bytes(root_data)),
        (ARCHETYPE, bytes(arch)),
        (DT_STRUCTURE_POINTER, ptr_array),
    ]

    w = RW.Rsc8Writer()
    root = w.reserve()
    w.write_block_map()
    # classes (discovery order: CMapTypes, then CBaseArchetypeDef)
    cmap_entries_id = _class_entries_block(w, CMAPTYPES_ENTRIES)
    arch_entries_id = _class_entries_block(w, ARCHETYPE_ENTRIES)
    cb = RW.BlockBuf()
    for cname, key, unk8, size, entries, eid in (
            (CMAPTYPES, CMAPTYPES_KEY, CMAPTYPES_UNK8, CMAPTYPES_SIZE, CMAPTYPES_ENTRIES, cmap_entries_id),
            (ARCHETYPE, ARCHETYPE_KEY, ARCHETYPE_UNK8, ARCHETYPE_SIZE, ARCHETYPE_ENTRIES, arch_entries_id)):
        cb.u32(cname)
        cb.u32(key)
        cb.u32(unk8)
        cb.u32(0)            # unknown_ch
        cb.ptr(eid)
        cb.u32(size)
        cb.u16(0)            # unknown_1ch
        cb.u16(len(entries))
    classes_id = w.add(cb)
    # enums (discovery order: assetType enum, then the @144 enum)
    at_vals_id = _enum_values_block(w, ENUM_ASSET_TYPE_VALUES)
    fl_vals_id = _enum_values_block(w, ENUM_ARCHETYPE_FLAGS_VALUES)
    eb = RW.BlockBuf()
    for ename, ekey, vals, vid in (
            (ENUM_ASSET_TYPE, ENUM_ASSET_TYPE_KEY, ENUM_ASSET_TYPE_VALUES, at_vals_id),
            (ENUM_ARCHETYPE_FLAGS, ENUM_ARCHETYPE_FLAGS_KEY, ENUM_ARCHETYPE_FLAGS_VALUES, fl_vals_id)):
        eb.u32(ename)
        eb.u32(ekey)
        eb.ptr(vid)
        eb.u32(len(vals))
        eb.u32(0)            # unknown_14h
    enums_id = w.add(eb)
    # data blocks
    bb = RW.BlockBuf()
    for dtype, data in data_blocks:
        did = w.array(data)
        bb.u32(dtype)
        bb.u32(len(data))
        bb.ptr(did)
    blocks_id = w.add(bb)
    # unk1 (12 zero bytes: two u32 unknowns + u32 length 0)
    unk1_id = w.array(b"\x00" * 12)

    b = RW.BlockBuf()
    b.u64(0)                 # vft
    b.ptr(w.block_map)
    b.u32(0x50524430)        # "PRD0"
    b.u16(0x0079)            # unknown_14h
    b.u8(0)                  # unknown_16h
    b.u8(0)                  # unknown_17h
    b.u64(0)                 # unknown_18h
    b.u32(1)                 # root_block_id (forced: first data block)
    b.u32(0)                 # unknown_24h
    b.ptr(classes_id)
    b.ptr(enums_id)
    b.ptr(blocks_id)
    b.ptr(unk1_id)
    b.u16(2)                 # classes count
    b.u16(2)                 # enums count
    b.u16(len(data_blocks))  # blocks count
    b.u16(0)                 # unknown_4eh
    b.u64(0)                 # unk_data2 ptr (none)
    b.u64(0)                 # unknown_58h
    assert len(b.data) == 0x60, len(b.data)
    w.set(root, b)
    return w.build(VERSION_META)
