"""Pack rendered frames into per-tier texture atlases (docs/14 §1, §5, §7).

Runs under Blender's bundled Python (it has numpy; no Pillow needed):

    PY="/c/Program Files/Blender Foundation/Blender 4.5/4.5/python/bin/python.exe"
    "$PY" tool/art/pack_atlases.py --atlas common [--out assets/images/common]

Stale frames: the packer takes every manifest in the render dir, so delete
``art/out/renders/<atlas>/`` before re-rendering if an asset was removed.

Reads ``art/out/renders/<atlas>/*.manifest.json`` + PNGs (128 px/m masters)
and writes, for every tier in docs/14 §5::

    <out>/<tier>/<atlas>.atlas.png     power-of-two RGBA, straight alpha
    <out>/<tier>/<atlas>.atlas.json    frame data (format below)

Per frame: downscale with an exact area filter in premultiplied space (tier
scales 1.0 / 0.75 / 0.5; master canvases are multiples of 4 px), trim to the
alpha bounds plus a 1 px transparent border, bleed edge colour into fully
transparent pixels (no dark fringes under bilinear filtering), then shelf-pack
with 2 px padding into the smallest power-of-two page that fits. Output is
deterministic: same inputs, byte-identical files.

JSON format (``hook_it_atlas/1``, Flame-friendly ``frames`` map)::

    {"frames": {"<name>": {"x", "y", "w", "h",          # rect in the atlas
                           "offsetX", "offsetY",       # trimmed rect in source
                           "sourceW", "sourceH",       # untrimmed canvas
                           "pivotX", "pivotY",         # physics centre, source px
                           "blend", "pass", ...}},
     "meta": {"image", "size": {"w", "h"}, "tier", "scale", "pxPerMetre", ...}}

Draw a frame at ``pivot`` with size ``sourceW/pxPerMetre`` metres and the
trimmed rect at ``offset``; clips also carry ``fps`` in ``meta.clips``.
"""

from __future__ import annotations

import argparse
import glob
import json
import math
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from hookart import assets, pngio  # noqa: E402

PADDING = 2
TRIM_BORDER = 1
BLEED_PASSES = 4
FORMAT = "hook_it_atlas/1"


def _weights(n_in: int, n_out: int) -> np.ndarray:
    """Exact box-filter (area) resampling matrix, shape (n_out, n_in)."""
    scale = n_out / n_in
    w = np.zeros((n_out, n_in), dtype=np.float64)
    for j in range(n_out):
        lo, hi = j / scale, (j + 1) / scale
        for i in range(int(math.floor(lo)), min(n_in, int(math.ceil(hi)))):
            w[j, i] = (min(hi, i + 1) - max(lo, i)) * scale
    return w


def resample(rgba: np.ndarray, scale: float) -> np.ndarray:
    if scale == 1.0:
        return rgba.copy()
    h, w = rgba.shape[:2]
    nh, nw = round(h * scale), round(w * scale)
    if abs(nh - h * scale) > 1e-9 or abs(nw - w * scale) > 1e-9:
        raise ValueError(f"canvas {w}x{h} does not scale to whole pixels at {scale}")
    f = rgba.astype(np.float64) / 255.0
    a = f[..., 3:4]
    pre = np.concatenate([f[..., :3] * a, a], axis=2)
    wy, wx = _weights(h, nh), _weights(w, nw)
    rows = (wy @ pre.reshape(h, w * 4)).reshape(nh, w, 4)  # vertical pass
    out = np.einsum("xw,ywc->yxc", wx, rows, optimize=True)  # horizontal pass
    alpha = out[..., 3:4]
    rgb = np.where(alpha > 1e-8, out[..., :3] / np.maximum(alpha, 1e-8), 0.0)
    res = np.concatenate([rgb, alpha], axis=2)
    return np.clip(np.floor(res * 255.0 + 0.5), 0, 255).astype(np.uint8)


def trim(rgba: np.ndarray) -> tuple[np.ndarray, int, int]:
    ys, xs = np.nonzero(rgba[..., 3])
    if len(xs) == 0:
        raise ValueError("frame is fully transparent")
    h, w = rgba.shape[:2]
    x0, y0 = max(0, xs.min() - TRIM_BORDER), max(0, ys.min() - TRIM_BORDER)
    x1, y1 = min(w, xs.max() + 1 + TRIM_BORDER), min(h, ys.max() + 1 + TRIM_BORDER)
    return rgba[y0:y1, x0:x1].copy(), int(x0), int(y0)


def bleed(rgba: np.ndarray) -> np.ndarray:
    """Copy colour from opaque neighbours into fully transparent pixels."""
    out = rgba.copy()
    rgb = out[..., :3].astype(np.float64)
    known = out[..., 3] > 0
    for _ in range(BLEED_PASSES):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(known.shape, dtype=np.float64)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == dy == 0:
                    continue
                k = np.roll(np.roll(known, dy, 0), dx, 1)
                c = np.roll(np.roll(rgb, dy, 0), dx, 1)
                # np.roll wraps; mask out the wrapped row/column.
                if dy == 1:
                    k[0, :] = False
                if dy == -1:
                    k[-1, :] = False
                if dx == 1:
                    k[:, 0] = False
                if dx == -1:
                    k[:, -1] = False
                acc += c * k[..., None]
                cnt += k
        fill = (~known) & (cnt > 0)
        if not fill.any():
            break
        rgb[fill] = acc[fill] / cnt[fill][:, None]
        known = known | fill
    out[..., :3] = np.clip(np.floor(rgb + 0.5), 0, 255).astype(np.uint8)
    return out


def shelf_pack(sizes: list[tuple[int, int]], page_w: int, page_h: int):
    """Place rects in the given order on shelves; None if they don't fit."""
    x = y = PADDING
    shelf_h = 0
    places = []
    for w, h in sizes:
        if w + 2 * PADDING > page_w:
            return None
        if x + w + PADDING > page_w:
            x, y, shelf_h = PADDING, y + shelf_h + PADDING, 0
        if y + h + PADDING > page_h:
            return None
        places.append((x, y))
        x += w + PADDING
        shelf_h = max(shelf_h, h)
    return places


def pack(sizes: list[tuple[int, int]], max_side: int):
    area = sum((w + PADDING) * (h + PADDING) for w, h in sizes)
    pots = [2**k for k in range(5, int(math.log2(max_side)) + 1)]
    candidates = sorted(
        ((w, h) for w in pots for h in pots if w * h >= area and h <= w <= 2 * h),
        key=lambda s: (s[0] * s[1], s[0]),
    )
    for page_w, page_h in candidates:
        places = shelf_pack(sizes, page_w, page_h)
        if places is not None:
            return page_w, page_h, places
    raise ValueError(f"frames do not fit in a {max_side}x{max_side} atlas; split the atlas")


def load_frames(render_dir: str):
    manifests = sorted(glob.glob(os.path.join(render_dir, "*.manifest.json")))
    if not manifests:
        raise FileNotFoundError(f"no *.manifest.json in {render_dir}; run render_sprites.py first")
    frames, clips = [], {}
    for path in manifests:
        with open(path, encoding="utf-8") as f:
            man = json.load(f)
        if man["pxPerMetre"] != assets.PX_PER_METRE:
            raise ValueError(f"{path}: rendered at {man['pxPerMetre']} px/m, expected {assets.PX_PER_METRE}")
        if man["type"] == "clip":
            clips[man["asset"]] = {"fps": man["fps"], "frames": [fr["name"] for fr in man["frames"]]}
        for fr in man["frames"]:
            fr = dict(fr)
            fr["image"] = pngio.read(os.path.join(render_dir, fr["file"]))
            frames.append(fr)
    frames.sort(key=lambda fr: fr["name"])
    return frames, clips


def build_tier(atlas: str, frames, clips, tier: str, scale: float, max_side: int, out_dir: str) -> dict:
    items = []
    for fr in frames:
        img = resample(fr["image"], scale)
        cut, ox, oy = trim(img)
        items.append((fr, bleed(cut), ox, oy, img.shape[1], img.shape[0]))
    # Tallest first, then widest, then name: deterministic and shelf-friendly.
    order = sorted(range(len(items)), key=lambda i: (-items[i][1].shape[0], -items[i][1].shape[1], items[i][0]["name"]))
    sizes = [(items[i][1].shape[1], items[i][1].shape[0]) for i in order]
    page_w, page_h, places = pack(sizes, max_side)
    page = np.zeros((page_h, page_w, 4), dtype=np.uint8)
    out_frames = {}
    for i, (x, y) in zip(order, places):
        fr, cut, ox, oy, sw, sh = items[i]
        h, w = cut.shape[:2]
        page[y : y + h, x : x + w] = cut
        entry = {
            "x": x, "y": y, "w": w, "h": h,
            "offsetX": ox, "offsetY": oy,
            "sourceW": sw, "sourceH": sh,
            "pivotX": fr["pivotX"] * scale, "pivotY": fr["pivotY"] * scale,
            "pass": fr["pass"], "blend": fr["blend"],
        }
        for key in ("angle_deg", "scene_frame"):
            if key in fr:
                entry[key] = fr[key]
        out_frames[fr["name"]] = entry
    os.makedirs(out_dir, exist_ok=True)
    png_name = f"{atlas}.atlas.png"
    pngio.write(os.path.join(out_dir, png_name), page)
    meta = {
        "format": FORMAT,
        "image": png_name,
        "size": {"w": page_w, "h": page_h},
        "tier": tier,
        "scale": scale,
        "pxPerMetre": assets.PX_PER_METRE * scale,
        "padding": PADDING,
        "trimBorder": TRIM_BORDER,
        "alpha": "straight",
        "generator": "tool/art/pack_atlases.py",
    }
    if clips:
        meta["clips"] = clips
    with open(os.path.join(out_dir, f"{atlas}.atlas.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"frames": out_frames, "meta": meta}, f, indent=1, sort_keys=True)
        f.write("\n")
    used = sum(w * h for w, h in sizes) / (page_w * page_h)
    size = os.path.getsize(os.path.join(out_dir, png_name))
    print(f"[pack_atlases] {atlas}/{tier}: {len(frames)} frames -> {page_w}x{page_h} "
          f"({used:.0%} used, {size / 1024:.0f} KiB)")
    return {"tier": tier, "w": page_w, "h": page_h, "bytes": size}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--atlas", required=True, help="atlas group, e.g. common")
    ap.add_argument("--renders", help="render dir (default art/out/renders/<atlas>)")
    ap.add_argument("--out", help="output dir (default: the configs' atlas_dir, else assets/images/<atlas>)")
    ap.add_argument("--tiers", default=",".join(t[0] for t in assets.TIERS))
    args = ap.parse_args(argv)
    render_dir = args.renders or os.path.join(assets.RENDER_DIR, args.atlas)
    out_root = os.path.abspath(args.out or assets.atlas_dir(args.atlas))
    frames, clips = load_frames(render_dir)
    wanted = args.tiers.split(",")
    for tier, scale, max_side in assets.TIERS:
        if tier in wanted:
            build_tier(args.atlas, frames, clips, tier, scale, max_side, os.path.join(out_root, tier))
    return 0


if __name__ == "__main__":
    sys.exit(main())
