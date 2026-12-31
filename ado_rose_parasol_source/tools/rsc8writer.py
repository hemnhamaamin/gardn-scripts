#!/usr/bin/env python3
"""RSC8 writer ported from RedForge's `Rsc8Writer` (Simomagy/RedForge,
MIT-licensed reference studied for this build): collects blocks, lays the
virtual segment out root-first then largest-to-smallest (16-byte aligned,
segment end aligned to 0x10000 past 0x8000), the physical segment likewise,
patches pointers (`VIRTUAL_BASE 0x50000000`, `PHYSICAL_BASE 0x60000000`),
and emits a loose resource: 16-byte RSC8 header + one raw-DEFLATE stream
over virtual||physical.  Same byte layout as the proven local YTD writer.
"""
import struct
import zlib

VIRTUAL_BASE = 0x5000_0000
PHYSICAL_BASE = 0x6000_0000


def joaat(s):
    h = 0
    for c in s.encode():
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h


class BlockBuf:
    def __init__(self):
        self.data = bytearray()
        self.fixups = []  # (at, target_id, add)

    def __len__(self):
        return len(self.data)

    def _p(self, fmt, v):
        self.data += struct.pack(fmt, v)

    def u8(self, v):
        self._p("<B", v & 0xFF)

    def i8(self, v):
        self._p("<b", v)

    def u16(self, v):
        self._p("<H", v & 0xFFFF)

    def i16(self, v):
        self._p("<h", v)

    def u32(self, v):
        self._p("<I", v & 0xFFFFFFFF)

    def i32(self, v):
        self._p("<i", v)

    def u64(self, v):
        self._p("<Q", v & 0xFFFFFFFFFFFFFFFF)

    def i64(self, v):
        self._p("<q", v)

    def f32(self, v):
        self._p("<f", float(v))

    def bytes(self, b):
        self.data += b

    def zeros(self, n):
        self.data += b"\x00" * n

    def pad_to(self, n):
        if len(self.data) < n:
            self.zeros(n - len(self.data))

    def vec3(self, v):
        self.f32(v[0]); self.f32(v[1]); self.f32(v[2])

    def vec4(self, v):
        self.f32(v[0]); self.f32(v[1]); self.f32(v[2]); self.f32(v[3])

    def floats(self, vs):
        for v in vs:
            self.f32(v)

    def ptr(self, target):
        self.ptr_offset(target, 0)

    def ptr_offset(self, target, add):
        if target is not None:
            self.fixups.append((len(self.data), target, add))
        self.u64(0)

    def set_u32(self, at, v):
        struct.pack_into("<I", self.data, at, v & 0xFFFFFFFF)

    def set_u64(self, at, v):
        struct.pack_into("<Q", self.data, at, v & 0xFFFFFFFFFFFFFFFF)


class _Block:
    __slots__ = ("buf", "physical", "position")

    def __init__(self, buf, physical):
        self.buf = buf
        self.physical = physical
        self.position = 0


class Rsc8Writer:
    def __init__(self):
        self.blocks = []  # None or _Block
        self.strings = {}
        self.block_map = None

    def reserve(self):
        self.blocks.append(None)
        return len(self.blocks) - 1

    def set(self, bid, buf, physical=False):
        self.blocks[bid] = _Block(buf, physical)

    def add(self, buf, physical=False):
        bid = self.reserve()
        self.set(bid, buf, physical)
        return bid

    def add_bytes(self, data, physical=False):
        b = BlockBuf()
        b.bytes(bytes(data))
        return self.add(b, physical)

    def string(self, s):
        if s in self.strings:
            return self.strings[s]
        b = BlockBuf()
        b.bytes(s.encode())
        b.u8(0)
        bid = self.add(b)
        self.strings[s] = bid
        return bid

    def opt_string(self, s):
        return self.string(s) if s is not None else None

    def array(self, data, physical=False):
        """Block of raw bytes; None stays None (null pointer)."""
        if data is None:
            return None
        return self.add_bytes(data, physical)

    def pointer_array(self, targets, physical=False):
        b = BlockBuf()
        for t in targets:
            b.ptr(t)
        return self.add(b, physical)

    def write_ptr_arr(self, b, items, capacity=0, unknown=0):
        """ArrHeader into `b`: pointer array block with max(count,capacity)
        slots, count, capacity, unknown."""
        count = len(items) if items is not None else 0
        slots = max(count, capacity)
        ptrs = None
        if items is not None and slots > 0:
            ids = list(items) + [None] * (slots - len(items))
            ptrs = self.pointer_array(ids)
        b.ptr(ptrs)
        b.u16(count)
        b.u16(capacity)
        b.u32(unknown)

    def write_arr(self, b, data, count=0, capacity=0, unknown=0):
        """ArrHeader for plain data: pointer even when empty (data=b\"\")."""
        bid = self.array(data)
        b.ptr(bid)
        b.u16(count)
        b.u16(capacity)
        b.u32(unknown)

    def write_block_map(self):
        b = BlockBuf()
        b.u64(0)
        b.u8(0)  # virtual pages (patched at build)
        b.u8(0)  # physical pages
        b.u16(0)
        b.u32(0)
        b.pad_to(48)
        bid = self.add(b)
        self.block_map = bid
        return bid

    def _layout(self, physical):
        ids = [i for i, bl in enumerate(self.blocks)
               if bl is not None and bl.physical == physical]
        if not ids:
            return 0, 0
        pos = 0
        if not physical:
            root = ids.pop(0)
            bl = self.blocks[root]
            bl.position = 0
            pos = len(bl.buf.data)
        ids.sort(key=lambda i: -len(self.blocks[i].buf.data))
        for i in ids:
            pos += (16 - pos % 16) % 16
            bl = self.blocks[i]
            bl.position = pos
            pos += len(bl.buf.data)
        align = 0x10000 if pos > 0x8000 else 16
        pos += (align - pos % align) % align
        return pos, 1

    def build(self, version):
        vlen, vpages = self._layout(False)
        plen, ppages = self._layout(True)
        if self.block_map is not None:
            bm = self.blocks[self.block_map]
            if bm is not None and len(bm.buf.data) >= 10:
                bm.buf.data[8] = vpages & 0xFF
                bm.buf.data[9] = ppages & 0xFF

        def addr(bl):
            return (PHYSICAL_BASE if bl.physical else VIRTUAL_BASE) + bl.position

        addresses = [addr(bl) if bl is not None else 0 for bl in self.blocks]
        data = bytearray(vlen + plen)
        for bl in self.blocks:
            if bl is None:
                continue
            for at, target, add in bl.buf.fixups:
                tgt = addresses[target]
                v = 0 if tgt == 0 else tgt + add
                struct.pack_into("<Q", bl.buf.data, at, v & 0xFFFFFFFFFFFFFFFF)
            start = bl.position + (vlen if bl.physical else 0)
            data[start:start + len(bl.buf.data)] = bl.buf.data
        vflags = (vlen & 0xFFFFFFF0) | ((version >> 4) & 0xF)
        pflags = (plen & 0xFFFFFFF0) | (version & 0xF)
        out = bytearray()
        out += b"RSC8"
        out.append(version & 0xFF)
        out.append(0)  # compressor-1: deflate
        out += b"\x00\x00"
        out += struct.pack("<I", vflags)
        out += struct.pack("<I", pflags)
        comp = zlib.compressobj(6, zlib.DEFLATED, -15)
        out += comp.compress(bytes(data)) + comp.flush()
        return bytes(out)


def _elem_size(data):
    return 1


def flags_for(version, vlen, plen):
    return ((vlen & 0xFFFFFFF0) | ((version >> 4) & 0xF),
            (plen & 0xFFFFFFF0) | (version & 0xF))


def read_loose(blob):
    """Inflate a loose RSC8 file; returns (version, vlen, plen, segments)."""
    if blob[:4] != b"RSC8":
        raise ValueError("not RSC8")
    info, vflags, pflags = struct.unpack_from("<III", blob, 4)
    compressor = ((info >> 8) & 0x1F) + 1
    if compressor != 1:
        raise ValueError(f"compressor {compressor} not deflate")
    vlen = vflags & 0xFFFFFFF0
    plen = pflags & 0xFFFFFFF0
    version = ((vflags & 0xF) << 4) | (pflags & 0xF)
    d = zlib.decompressobj(-15)
    seg = d.decompress(blob[16:]) + d.flush()
    if len(seg) < vlen + plen:
        raise ValueError("segments short")
    return version, vlen, plen, seg[:vlen + plen]
