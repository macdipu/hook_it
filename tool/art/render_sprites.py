"""Render sprite frames for one or more assets from the master scene.

    "/c/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b art/master_scene.blend \
        --python tool/art/render_sprites.py -- --config rubber_ball [--config wood_box] [--all]

``--config`` takes a config name from ``art/configs/`` or a path to a
``.yaml`` file; ``--all`` renders every config. Output is master resolution
only (128 px/m, docs/14 §2); ``pack_atlases.py`` makes the 96 and 64 px/m
tiers. Files go to ``art/out/renders/<atlas>/<name>.png`` with one
``<asset>.manifest.json`` per asset (frames, pass, canvas, pivot).

Passes (docs/14 §3, ADR-0015 §3):
  lit      full master lighting, AgX Medium High Contrast. Boxy assets get one
           lit frame per rotation angle; clips one per scene frame.
  albedo   base colour only (emission, Standard view): the layer that rotates.
  shading  lighting on a white version of the asset, written linear (Raw) and
           one stop down, so 50 % grey = neutral. Composite over albedo with
           BlendMode.hardLight: < 0.5 darkens (AO, shade), > 0.5 highlights.
  shadow   soft blob from a sun straight above onto a Cycles shadow catcher,
           centred on the ground point below the pivot; black with alpha, on a
           1.5x canvas, faint Cycles noise below alpha 12/255 removed.

Every canvas is square, a multiple of 4 px, with the asset's pivot (physics
centre, the object origin) at its centre.
"""

from __future__ import annotations

import json
import math
import os
import sys
import time

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np  # noqa: E402  (bundled with Blender)

from hookart import assets, pngio  # noqa: E402
from hookart.blender_util import script_args  # noqa: E402

TARGET_COLLECTION = {"payload": "PAYLOADS", "hookie": "HOOKIE"}
LAYER_BLEND = {"albedo": "srcOver", "shading": "hardLight", "shadow": "srcOver", "lit": "srcOver"}
RIG_LIGHTS = ("LGT_key", "LGT_fill", "LGT_rim")
SHADOW_CANVAS_FACTOR = 1.5
# Cycles leaves faint catcher noise (<= ~10/255) over the whole plane; alpha
# at or below this floor is cut and the rest remapped to keep the fade smooth.
SHADOW_ALPHA_FLOOR = 12


def clean_shadow(path: str) -> None:
    img = pngio.read(path)
    a = img[..., 3].astype(np.float64)
    a = np.clip((a - SHADOW_ALPHA_FLOOR) * 255.0 / (255 - SHADOW_ALPHA_FLOOR), 0, 255)
    img[..., 3] = np.floor(a + 0.5).astype(np.uint8)
    img[..., :3] = 0
    pngio.write(path, img)


def open_master() -> None:
    bpy.ops.wm.open_mainfile(filepath=assets.MASTER_BLEND, load_ui=False)


def append_asset(cfg: dict):
    src = os.path.join(assets.REPO, cfg["source"])
    with bpy.data.libraries.load(src, link=False) as (data_from, data_to):
        if cfg["collection"] not in data_from.collections:
            raise RuntimeError(f"{src} has no collection {cfg['collection']!r}")
        data_to.collections = [cfg["collection"]]
    col = data_to.collections[0]
    parent = bpy.data.collections.get(TARGET_COLLECTION.get(cfg["category"], "PROPS"))
    parent.children.link(col)
    # Root empty at the pivot: rotation frames spin about the depth (+Y) axis,
    # which is clockwise on screen for positive angles.
    root = bpy.data.objects.new("ASSET_root", None)
    col.objects.link(root)
    for obj in col.objects:
        if obj is not root and obj.parent is None:
            obj.parent = root
    return col, root


def asset_objects(col):
    return [o for o in col.all_objects if o.type in {"MESH", "CURVE", "SURFACE", "META", "FONT"}]


def world_corners(col):
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    pts = []
    for obj in asset_objects(col):
        ev = obj.evaluated_get(deps)
        pts += [ev.matrix_world @ Vector(c) for c in ev.bound_box]
    return pts


def canvas_px(cfg: dict, col) -> int:
    """Square canvas that holds the asset at any rotation / clip frame."""
    scene = bpy.context.scene
    frames = range(cfg["frame_range"][0], cfg["frame_range"][1] + 1) if cfg["type"] == "clip" else [scene.frame_current]
    radius = 0.0
    for f in frames:
        scene.frame_set(f)
        radius = max([radius] + [p.length for p in world_corners(col)])
    scene.frame_set(scene.frame_start)
    return assets.round_up(2 * radius * assets.PX_PER_METRE + 2 * int(cfg["margin_px"]), assets.CANVAS_MULTIPLE)


def set_canvas(px: int, target=(0.0, 0.0, 0.0)) -> None:
    scene = bpy.context.scene
    scene.render.resolution_x = scene.render.resolution_y = px
    scene.camera.data.ortho_scale = px / assets.PX_PER_METRE
    bpy.data.objects["CAM_target"].location = target


def render_to(path: str) -> None:
    scene = bpy.context.scene
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def asset_materials(col):
    mats = []
    for obj in asset_objects(col):
        for slot in obj.material_slots:
            if slot.material and slot.material not in mats:
                mats.append(slot.material)
    return mats


def _output_and_bsdf(mat):
    nt = mat.node_tree
    out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output)
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    return nt, out, bsdf


def to_albedo(mat) -> None:
    """Replace the surface with emission of the base colour (keeps alpha)."""
    nt, out, bsdf = _output_and_bsdf(mat)
    emit = nt.nodes.new("ShaderNodeEmission")
    base = bsdf.inputs["Base Color"]
    if base.is_linked:
        nt.links.new(base.links[0].from_socket, emit.inputs["Color"])
    else:
        emit.inputs["Color"].default_value = base.default_value
    alpha = bsdf.inputs["Alpha"]
    surface = emit.outputs["Emission"]
    if alpha.is_linked or alpha.default_value < 1.0:
        mix = nt.nodes.new("ShaderNodeMixShader")
        transp = nt.nodes.new("ShaderNodeBsdfTransparent")
        if alpha.is_linked:
            nt.links.new(alpha.links[0].from_socket, mix.inputs["Fac"])
        else:
            mix.inputs["Fac"].default_value = alpha.default_value
        nt.links.new(transp.outputs["BSDF"], mix.inputs[1])
        nt.links.new(surface, mix.inputs[2])
        surface = mix.outputs["Shader"]
    nt.links.new(surface, out.inputs["Surface"])


def to_white(mat) -> None:
    nt, _, bsdf = _output_and_bsdf(mat)
    base = bsdf.inputs["Base Color"]
    for link in list(base.links):
        nt.links.remove(link)
    base.default_value = (1.0, 1.0, 1.0, 1.0)


def configure_pass(pass_name: str, col, root, cfg: dict, canvas: int) -> int:
    """Set up the scene for one pass; returns the canvas size it renders at."""
    scene = bpy.context.scene
    vs = scene.view_settings
    if pass_name == "albedo":
        vs.view_transform, vs.look = "Standard", "None"
        for m in asset_materials(col):
            to_albedo(m)
    elif pass_name == "shading":
        vs.view_transform, vs.exposure = "Raw", -1.0
        for m in asset_materials(col):
            to_white(m)
    elif pass_name == "shadow":
        scene.render.engine = "CYCLES"
        scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0
        for name in RIG_LIGHTS:
            bpy.data.objects[name].hide_render = True
        bpy.data.objects["LGT_shadow_sun"].hide_render = False
        catcher = bpy.data.objects["STAGE_shadow_catcher"]
        catcher.hide_render = False
        ground_z = min(p.z for p in world_corners(col))
        catcher.location = (0.0, 0.0, ground_z)
        for obj in asset_objects(col):
            obj.visible_camera = False
        # The soft penumbra spreads past the asset: give the blob more room.
        canvas = assets.round_up(canvas * SHADOW_CANVAS_FACTOR, assets.CANVAS_MULTIPLE)
        set_canvas(canvas, (0.0, 0.0, ground_z))
        return canvas
    elif pass_name != "lit":
        raise ValueError(f"unknown pass {pass_name!r}")
    set_canvas(canvas)
    return canvas


def render_asset(cfg: dict) -> dict:
    out_dir = assets.render_dir(cfg)
    os.makedirs(out_dir, exist_ok=True)
    frames = assets.expected_frames(cfg)
    passes = []
    for f in frames:
        if f["pass"] not in passes:
            passes.append(f["pass"])
    manifest = {
        "asset": assets.base_name(cfg),
        "config": os.path.relpath(cfg["_path"], assets.REPO).replace("\\", "/"),
        "type": cfg["type"],
        "pxPerMetre": assets.PX_PER_METRE,
        "cameraTiltDeg": assets.CAMERA_TILT_DEG,
        "frames": [],
    }
    if cfg["type"] == "clip":
        manifest["fps"] = cfg.get("fps", 24)
    t0 = time.perf_counter()
    for pass_name in passes:
        open_master()  # fresh scene per pass: material overrides never leak
        col, root = append_asset(cfg)
        canvas = canvas_px(cfg, col)
        canvas = configure_pass(pass_name, col, root, cfg, canvas)
        for f in (f for f in frames if f["pass"] == pass_name):
            root.rotation_euler = (0.0, math.radians(f.get("angle_deg", 0.0)), 0.0)
            if "scene_frame" in f:
                bpy.context.scene.frame_set(f["scene_frame"])
            path = os.path.join(out_dir, f["name"] + ".png")
            render_to(path)
            if pass_name == "shadow":
                clean_shadow(path)
            entry = {
                "name": f["name"],
                "file": f["name"] + ".png",
                "pass": pass_name,
                "blend": LAYER_BLEND[pass_name],
                "w": canvas,
                "h": canvas,
                "pivotX": canvas / 2,
                "pivotY": canvas / 2,
            }
            for key in ("angle_deg", "scene_frame"):
                if key in f:
                    entry[key] = f[key]
            manifest["frames"].append(entry)
    manifest["frames"].sort(key=lambda e: e["name"])
    with open(os.path.join(out_dir, assets.base_name(cfg) + ".manifest.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, indent=2, sort_keys=True)
        fh.write("\n")
    secs = time.perf_counter() - t0
    print(f"[render_sprites] {assets.base_name(cfg)}: {len(frames)} frames, {secs:.1f}s -> {out_dir}")
    return {"asset": assets.base_name(cfg), "frames": len(frames), "seconds": secs}


def main() -> None:
    args = script_args()
    if "--all" in args:
        cfgs = assets.all_configs()
    else:
        names = [args[i + 1] for i, a in enumerate(args) if a == "--config"]
        if not names:
            print("usage: ... -- --config <name|path> [--config ...] | --all", file=sys.stderr)
            sys.exit(2)
        cfgs = [assets.find_config(n) for n in names]
    t0 = time.perf_counter()
    results = [render_asset(c) for c in cfgs]
    total = sum(r["frames"] for r in results)
    print(f"[render_sprites] done: {len(results)} assets, {total} frames, {time.perf_counter() - t0:.1f}s")


if __name__ == "__main__":
    main()
