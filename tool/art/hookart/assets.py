"""Asset configs, naming rules and pipeline constants (docs/14-art-pipeline.md).

Single source of truth for the Python side of the pipeline. Gameplay sizes
come from ``lib/core/constants/payload_specs.dart`` (parsed, never copied).
"""

from __future__ import annotations

import glob
import math
import os
import re

from . import simple_yaml

REPO = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
CONFIG_DIR = os.path.join(REPO, "art", "configs")
MASTER_BLEND = os.path.join(REPO, "art", "master_scene.blend")
RENDER_DIR = os.path.join(REPO, "art", "out", "renders")
PAYLOAD_SPECS_DART = os.path.join(REPO, "lib", "core", "constants", "payload_specs.dart")

# docs/14 §2 + ADR-0005 amendment: masters at 128 px/m, camera tilted 15° down.
PX_PER_METRE = 128
CAMERA_TILT_DEG = 15.0

# docs/14 §5: (tier, atlas scale, max atlas side).
TIERS = (
    ("high", 1.0, 4096),
    ("standard", 0.75, 2048),
    ("low", 0.5, 2048),
)

# Master canvases are multiples of this so every tier scale gives whole pixels.
CANVAS_MULTIPLE = 4

# docs/14 §6 budgets, bytes on disk per atlas group (standard tier is the
# budgeted one; we check every tier against it to stay conservative).
ATLAS_BUDGET_BYTES = {"common": 25 * 1024 * 1024, "hookie": 25 * 1024 * 1024}
DEFAULT_WORLD_BUDGET_BYTES = 40 * 1024 * 1024

# docs/14 §7: <world|common>_<category>_<name>[_<layer|state>][_<frame>]
NAME_RE = re.compile(r"^(common|w[0-9]+_[a-z]+)_[a-z]+(_[a-z][a-z0-9]*)+(_[0-9]{2,3})?$")

ASSET_TYPES = ("round", "boxy", "static", "clip")
ROUND_LAYERS = ("albedo", "shading", "shadow")


def load_config(path: str) -> dict:
    cfg = simple_yaml.load(path)
    cfg["_path"] = path
    cfg.setdefault("world", "common")
    cfg.setdefault("atlas", cfg["world"])
    cfg.setdefault("margin_px", 8)
    cfg.setdefault("silhouette_extra", {})
    return cfg


def all_configs() -> list[dict]:
    return [load_config(p) for p in sorted(glob.glob(os.path.join(CONFIG_DIR, "*.yaml")))]


def find_config(name_or_path: str) -> dict:
    if os.path.isfile(name_or_path):
        return load_config(name_or_path)
    path = os.path.join(CONFIG_DIR, f"{name_or_path}.yaml")
    if not os.path.isfile(path):
        raise FileNotFoundError(f"no config {name_or_path!r} in {CONFIG_DIR}")
    return load_config(path)


def base_name(cfg: dict) -> str:
    return f"{cfg['world']}_{cfg['category']}_{cfg['name']}"


def expected_frames(cfg: dict) -> list[dict]:
    """Every PNG a config produces: name, render pass and pass parameters."""
    base, kind = base_name(cfg), cfg["type"]
    layers = list(cfg.get("layers", []))
    frames: list[dict] = []
    if kind == "round":
        frames = [{"name": f"{base}_{layer}", "pass": layer} for layer in layers]
    elif kind == "boxy":
        n = int(cfg["rotation_frames"])
        width = max(2, len(str(n - 1)))
        for i in range(n):
            frames.append(
                {
                    "name": f"{base}_{i:0{width}d}",
                    "pass": "lit",
                    "angle_deg": 360.0 * i / n,
                }
            )
        frames += [{"name": f"{base}_{l}", "pass": l} for l in layers if l != "lit"]
    elif kind == "clip":
        first, last = cfg["frame_range"]
        width = max(2, len(str(last - first)))
        for i, f in enumerate(range(first, last + 1)):
            frames.append({"name": f"{base}_{i:0{width}d}", "pass": "lit", "scene_frame": f})
    elif kind == "static":
        frames = [{"name": base, "pass": "lit"}]
    else:
        raise ValueError(f"{cfg['_path']}: unknown type {kind!r}")
    return frames


def atlas_dir(atlas: str, cfgs: list[dict] | None = None) -> str:
    """Where an atlas group is written: ``atlas_dir`` from its configs, else
    ``assets/images/<atlas>`` (docs/14 §1)."""
    for cfg in cfgs if cfgs is not None else all_configs():
        if cfg["atlas"] == atlas and cfg.get("atlas_dir"):
            return os.path.join(REPO, cfg["atlas_dir"])
    return os.path.join(REPO, "assets", "images", atlas)


def render_dir(cfg: dict) -> str:
    return os.path.join(RENDER_DIR, cfg["atlas"])


def round_up(value: float, multiple: int) -> int:
    return int(math.ceil(value / multiple - 1e-9)) * multiple


def parse_payload_specs(path: str = PAYLOAD_SPECS_DART) -> dict:
    """Read `kPayloadSpecs` sizes (metres) out of the Dart source."""
    with open(path, encoding="utf-8") as f:
        src = f.read()
    specs = {}
    for m in re.finditer(r"PayloadKind\.(\w+):\s*PayloadSpec\((.*?)\),\s*(?=PayloadKind|\};)", src, re.S):
        body = m.group(2)
        spec = {"shape": re.search(r"shape:\s*PayloadShape\.(\w+)", body).group(1)}
        for key in ("radius", "width", "height"):
            km = re.search(rf"\b{key}:\s*([0-9.]+)", body)
            spec[key] = float(km.group(1)) if km else 0.0
        specs[m.group(1)] = spec
    return specs


def expected_silhouette_m(cfg: dict, specs: dict) -> tuple[float, float] | None:
    """Projected on-screen width/height (m) of the unrotated asset.

    Circles project to a disc of diameter 2r. A box w×h with depth d, seen by
    a camera tilted t° down, shows w wide and h·cos t + d·sin t tall (front
    face plus the visible top). ``silhouette_extra`` adds parts outside the
    collider (balloon string, barrel fuse), in projected metres.
    """
    extra = cfg.get("silhouette_extra") or {}
    if cfg.get("payload_kind"):
        spec = specs[cfg["payload_kind"]]
        if spec["shape"] == "circle":
            w = h = 2 * spec["radius"]
        else:
            t = math.radians(CAMERA_TILT_DEG)
            depth = float(cfg.get("depth", spec["width"]))
            w = spec["width"]
            h = spec["height"] * math.cos(t) + depth * math.sin(t)
    elif cfg.get("size_m"):
        w, h = cfg["size_m"]
    else:
        return None
    w += float(extra.get("left", 0)) + float(extra.get("right", 0))
    h += float(extra.get("top", 0)) + float(extra.get("bottom", 0))
    return w, h
