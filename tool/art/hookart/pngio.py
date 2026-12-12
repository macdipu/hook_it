"""Minimal, deterministic PNG reader/writer (zlib + numpy, no Pillow).

Reads 8-bit, non-interlaced greyscale / grey+alpha / RGB / RGBA PNGs (what
Blender writes) and always returns an ``(h, w, 4)`` uint8 RGBA array with
straight (non-premultiplied) alpha. Writes 8-bit RGBA with filter type 0 and a
fixed zlib level, so identical pixels give byte-identical files.
"""

from __future__ import annotations

import struct
import zlib

import numpy as np

_SIG = b"\x89PNG\r\n\x1a\n"
_CHANNELS = {0: 1, 2: 3, 4: 2, 6: 4}


def _unfilter(raw: bytes, w: int, h: int, bpp: int) -> np.ndarray:
    stride = w * bpp
    out = np.zeros((h, stride), dtype=np.uint8)
    prev = np.zeros(stride, dtype=np.uint8)
    pos = 0
    for y in range(h):
        ftype = raw[pos]
        line = np.frombuffer(raw, dtype=np.uint8, count=stride, offset=pos + 1)
        pos += stride + 1
        if ftype == 0:
            cur = line.copy()
        elif ftype == 2:
            cur = (line.astype(np.uint16) + prev).astype(np.uint8)
        elif ftype == 1:
            # Sub: running sum per channel, mod 256.
            cur = np.cumsum(line.reshape(w, bpp), axis=0, dtype=np.uint64)
            cur = (cur % 256).astype(np.uint8).reshape(stride)
        else:
            cur = bytearray(line.tobytes())
            up = prev.tobytes()
            if ftype == 3:
                for i in range(stride):
                    left = cur[i - bpp] if i >= bpp else 0
                    cur[i] = (cur[i] + ((left + up[i]) >> 1)) & 0xFF
            elif ftype == 4:
                for i in range(stride):
                    if i >= bpp:
                        a, c = cur[i - bpp], up[i - bpp]
                    else:
                        a = c = 0
                    b = up[i]
                    p = a + b - c
                    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                    pred = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                    cur[i] = (cur[i] + pred) & 0xFF
            else:
                raise ValueError(f"bad PNG filter type {ftype}")
            cur = np.frombuffer(bytes(cur), dtype=np.uint8)
        out[y] = cur
        prev = cur
    return out


def read(path: str) -> np.ndarray:
    with open(path, "rb") as f:
        data = f.read()
    if data[:8] != _SIG:
        raise ValueError(f"{path}: not a PNG")
    pos, idat, hdr = 8, [], None
    while pos < len(data):
        (length,) = struct.unpack(">I", data[pos : pos + 4])
        ctype = data[pos + 4 : pos + 8]
        body = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            hdr = struct.unpack(">IIBBBBB", body)
        elif ctype == b"IDAT":
            idat.append(body)
        elif ctype == b"IEND":
            break
    w, h, depth, ctype_, _, _, interlace = hdr
    if depth != 8 or interlace or ctype_ not in _CHANNELS:
        raise ValueError(f"{path}: only 8-bit non-interlaced grey/RGB(A) supported")
    ch = _CHANNELS[ctype_]
    px = _unfilter(zlib.decompress(b"".join(idat)), w, h, ch).reshape(h, w, ch)
    if ch == 4:
        return px
    rgba = np.empty((h, w, 4), dtype=np.uint8)
    if ch == 3:
        rgba[..., :3], rgba[..., 3] = px, 255
    elif ch == 2:
        rgba[..., :3], rgba[..., 3] = px[..., :1], px[..., 1]
    else:
        rgba[..., :3], rgba[..., 3] = px, 255
    return rgba


def _chunk(ctype: bytes, body: bytes) -> bytes:
    crc = zlib.crc32(ctype + body) & 0xFFFFFFFF
    return struct.pack(">I", len(body)) + ctype + body + struct.pack(">I", crc)


def write(path: str, rgba: np.ndarray) -> None:
    rgba = np.ascontiguousarray(rgba, dtype=np.uint8)
    h, w, ch = rgba.shape
    assert ch == 4, "write() expects RGBA"
    raw = np.zeros((h, w * 4 + 1), dtype=np.uint8)
    raw[:, 1:] = rgba.reshape(h, w * 4)
    body = zlib.compress(raw.tobytes(), 9)
    png = (
        _SIG
        + _chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
        + _chunk(b"IDAT", body)
        + _chunk(b"IEND", b"")
    )
    with open(path, "wb") as f:
        f.write(png)
