"""Validate art configs, master renders and packed atlases (docs/14 §1, §5–§8).

    PY="/c/Program Files/Blender Foundation/Blender 4.5/4.5/python/bin/python.exe"
    "$PY" tool/art/validate_assets.py [--skip-renders] [--skip-atlases] [--tolerance 0.05]

Checks:
  configs   required keys, known type/layers, names match docs/14 §7, source
            .blend exists, payload_kind exists in kPayloadSpecs.
  renders   every expected frame + manifest exists; canvas square, multiple
            of 4, 128 px/m; nothing touches the canvas edge (clipped alpha);
            no empty frames; silhouette of the reference frame matches the
            collider size from payload_specs.dart within the tolerance
            (docs/14 §8: 5 %), projected through the 15° camera; pivot centred.
  atlases   json + png per tier; power-of-two; within the tier's max side;
            scale matches the tier; frames in bounds and non-overlapping;
            every expected frame present, nothing unknown; padding stays fully
            transparent; group size within the docs/14 §6 budget.

``--skip-renders`` validates a checkout where only atlases are committed
(art/out/ is not in git). Exits 1 if any check fails.
"""

from __future__ import annotations

import argparse
import json
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from hookart import assets, pngio  # noqa: E402

REQUIRED = ("name", "world", "category", "atlas", "type", "source", "collection")
KNOWN_LAYERS = {"round": set(assets.ROUND_LAYERS), "boxy": {"lit", "shadow"}, "clip": {"lit"}, "static": {"lit"}}
ALPHA_SOLID = 128  # silhouette edge = 50 % coverage


class Report:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.notes: list[str] = []

    def fail(self, msg: str) -> None:
        self.errors.append(msg)

    def ok(self, msg: str) -> None:
        self.notes.append(msg)


def check_configs(cfgs, specs, rep: Report) -> None:
    for cfg in cfgs:
        where = os.path.relpath(cfg["_path"], assets.REPO)
        missing = [k for k in REQUIRED if k not in cfg]
        if missing:
            rep.fail(f"{where}: missing keys {missing}")
            continue
        if cfg["type"] not in assets.ASSET_TYPES:
            rep.fail(f"{where}: unknown type {cfg['type']!r}")
            continue
        bad = set(cfg.get("layers", [])) - KNOWN_LAYERS[cfg["type"]]
        if bad:
            rep.fail(f"{where}: layers {sorted(bad)} not valid for type {cfg['type']}")
        if cfg["type"] == "round" and set(cfg.get("layers", [])) != set(assets.ROUND_LAYERS):
            rep.fail(f"{where}: round assets need layers {list(assets.ROUND_LAYERS)} (docs/14 §3)")
        if cfg["type"] == "boxy" and int(cfg.get("rotation_frames", 0)) not in (32, 64):
            rep.fail(f"{where}: boxy assets need 32 or 64 rotation_frames (docs/14 §3)")
        if not os.path.isfile(os.path.join(assets.REPO, cfg["source"])):
            rep.fail(f"{where}: source {cfg['source']} not found")
        kind = cfg.get("payload_kind")
        if kind and kind not in specs:
            rep.fail(f"{where}: payload_kind {kind!r} not in kPayloadSpecs")
        for fr in assets.expected_frames(cfg):
            if not assets.NAME_RE.match(fr["name"]):
                rep.fail(f"{where}: frame name {fr['name']!r} breaks docs/14 §7 naming")
    names = [fr["name"] for c in cfgs for fr in assets.expected_frames(c)]
    dupes = sorted({n for n in names if names.count(n) > 1})
    if dupes:
        rep.fail(f"duplicate frame names across configs: {dupes[:5]}")
    rep.ok(f"configs: {len(cfgs)} checked")


def _bbox(alpha: np.ndarray, threshold: int):
    ys, xs = np.nonzero(alpha >= threshold)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def check_renders(cfgs, specs, tol: float, rep: Report) -> dict:
    canvases = {}
    for cfg in cfgs:
        base = assets.base_name(cfg)
        rdir = assets.render_dir(cfg)
        man_path = os.path.join(rdir, base + ".manifest.json")
        if not os.path.isfile(man_path):
            rep.fail(f"{base}: no render manifest ({man_path}); run render_sprites.py")
            continue
        with open(man_path, encoding="utf-8") as f:
            man = json.load(f)
        if man["pxPerMetre"] != assets.PX_PER_METRE:
            rep.fail(f"{base}: rendered at {man['pxPerMetre']} px/m, expected {assets.PX_PER_METRE}")
        listed = {fr["name"]: fr for fr in man["frames"]}
        ref_frame = None
        for fr in assets.expected_frames(cfg):
            name = fr["name"]
            path = os.path.join(rdir, name + ".png")
            if name not in listed or not os.path.isfile(path):
                rep.fail(f"{name}: missing render")
                continue
            img = pngio.read(path)
            h, w = img.shape[:2]
            canvases[name] = (w, h)
            if w != h or w % assets.CANVAS_MULTIPLE:
                rep.fail(f"{name}: canvas {w}x{h} must be square and a multiple of {assets.CANVAS_MULTIPLE}")
            a = img[..., 3]
            if not a.any():
                rep.fail(f"{name}: empty frame")
                continue
            edge = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
            if edge.any():
                rep.fail(f"{name}: alpha touches the canvas edge (clipped); raise margin_px")
            if (listed[name]["pivotX"], listed[name]["pivotY"]) != (w / 2, h / 2):
                rep.fail(f"{name}: pivot not at canvas centre")
            if ref_frame is None and fr["pass"] in ("lit", "albedo"):
                ref_frame = (name, img)
        expected = assets.expected_silhouette_m(cfg, specs)
        if expected and ref_frame:
            name, img = ref_frame
            box = _bbox(img[..., 3], ALPHA_SOLID)
            got_w = (box[2] - box[0]) / assets.PX_PER_METRE
            got_h = (box[3] - box[1]) / assets.PX_PER_METRE
            for label, got, want in (("width", got_w, expected[0]), ("height", got_h, expected[1])):
                if abs(got - want) > tol * want:
                    rep.fail(f"{name}: silhouette {label} {got:.3f} m vs expected {want:.3f} m (> {tol:.0%})")
            extra = cfg.get("silhouette_extra") or {}
            if not (extra.get("left") or extra.get("right")):
                cx = (box[0] + box[2]) / 2
                if abs(cx - img.shape[1] / 2) > 2:
                    rep.fail(f"{name}: silhouette centre {cx:.1f}px is off the pivot {img.shape[1] / 2:.1f}px")
            rep.ok(f"{name}: silhouette {got_w:.3f}x{got_h:.3f} m (expected {expected[0]:.3f}x{expected[1]:.3f})")
    return canvases


def _is_pot(n: int) -> bool:
    return n > 0 and n & (n - 1) == 0


def check_atlases(cfgs, canvases, rep: Report) -> None:
    groups = sorted({c["atlas"] for c in cfgs})
    for atlas in groups:
        expected = {fr["name"] for c in cfgs if c["atlas"] == atlas for fr in assets.expected_frames(c)}
        root = assets.atlas_dir(atlas, cfgs)
        total = 0
        for tier, scale, max_side in assets.TIERS:
            tdir = os.path.join(root, tier)
            jpath, ppath = os.path.join(tdir, f"{atlas}.atlas.json"), os.path.join(tdir, f"{atlas}.atlas.png")
            tag = f"{atlas}/{tier}"
            if not (os.path.isfile(jpath) and os.path.isfile(ppath)):
                rep.fail(f"{tag}: missing {os.path.relpath(jpath, assets.REPO)} or .png; run pack_atlases.py")
                continue
            total = max(total, os.path.getsize(ppath))
            with open(jpath, encoding="utf-8") as f:
                data = json.load(f)
            meta, frames = data["meta"], data["frames"]
            img = pngio.read(ppath)
            h, w = img.shape[:2]
            if (w, h) != (meta["size"]["w"], meta["size"]["h"]):
                rep.fail(f"{tag}: png {w}x{h} != meta size")
            if not (_is_pot(w) and _is_pot(h)):
                rep.fail(f"{tag}: {w}x{h} is not power-of-two")
            if max(w, h) > max_side:
                rep.fail(f"{tag}: {w}x{h} exceeds tier max {max_side}")
            if meta.get("scale") != scale or meta.get("tier") != tier:
                rep.fail(f"{tag}: meta tier/scale {meta.get('tier')}/{meta.get('scale')} != {tier}/{scale}")
            names = set(frames)
            for n in sorted(expected - names):
                rep.fail(f"{tag}: missing frame {n}")
            for n in sorted(names - expected):
                rep.fail(f"{tag}: unexpected frame {n} (stale render?)")
            used = np.zeros((h, w), dtype=bool)
            for n, fr in sorted(frames.items()):
                if not assets.NAME_RE.match(n):
                    rep.fail(f"{tag}: bad frame name {n}")
                x, y, fw, fh = fr["x"], fr["y"], fr["w"], fr["h"]
                if x < 0 or y < 0 or x + fw > w or y + fh > h:
                    rep.fail(f"{tag}: {n} out of bounds")
                    continue
                if used[y : y + fh, x : x + fw].any():
                    rep.fail(f"{tag}: {n} overlaps another frame")
                used[y : y + fh, x : x + fw] = True
                if n in canvases:
                    sw, sh = (round(v * scale) for v in canvases[n])
                    if (fr["sourceW"], fr["sourceH"]) != (sw, sh):
                        rep.fail(f"{tag}: {n} source {fr['sourceW']}x{fr['sourceH']} != {sw}x{sh}")
                if fr["offsetX"] + fw > fr["sourceW"] or fr["offsetY"] + fh > fr["sourceH"]:
                    rep.fail(f"{tag}: {n} trimmed rect outside its source canvas")
                if not img[y : y + fh, x : x + fw, 3].any():
                    rep.fail(f"{tag}: {n} is empty in the atlas")
            if img[..., 3][~used].any():
                rep.fail(f"{tag}: opaque pixels in padding (frames would bleed)")
            rep.ok(f"{tag}: {len(frames)} frames, {w}x{h}, {os.path.getsize(ppath) / 1024:.0f} KiB")
        budget = assets.ATLAS_BUDGET_BYTES.get(atlas, assets.DEFAULT_WORLD_BUDGET_BYTES)
        if total > budget:
            rep.fail(f"{atlas}: largest tier atlas {total} B exceeds budget {budget} B (docs/14 §6)")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Validate Hook It art assets (docs/14).")
    ap.add_argument("--skip-renders", action="store_true", help="don't check art/out/renders (not in git)")
    ap.add_argument("--skip-atlases", action="store_true")
    ap.add_argument("--tolerance", type=float, default=0.05, help="silhouette tolerance (docs/14 §8: 5%%)")
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args(argv)
    rep = Report()
    specs = assets.parse_payload_specs()
    cfgs = assets.all_configs()
    check_configs(cfgs, specs, rep)
    canvases = {} if args.skip_renders else check_renders(cfgs, specs, args.tolerance, rep)
    if not args.skip_atlases:
        check_atlases(cfgs, canvases, rep)
    for note in rep.notes:
        if args.verbose or "/" in note.split(":")[0]:
            print(f"  ok   {note}")
    for err in rep.errors:
        print(f"  FAIL {err}")
    print(f"[validate_assets] {len(rep.errors)} error(s)")
    return 1 if rep.errors else 0


if __name__ == "__main__":
    sys.exit(main())
