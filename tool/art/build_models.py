"""Model the payload kinds and the Hookie spike as .blend source files.

Run headless with the master scene loaded, so every model uses the shared
material library:

    "/c/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b art/master_scene.blend \
        --python tool/art/build_models.py -- [--only rubber_ball,wood_box]

Writes one file per asset (``art/payloads/<name>.blend``,
``art/hookie/hookie_spike.blend``). Each file holds a single collection named
after the asset, with its objects, meshes, materials and animation. Models
are simple stylised primitives in metres, centred on the physics centre
(origin) and sized from ``lib/core/constants/payload_specs.dart``; the scene
axes are X = screen right, Z = screen up, Y = depth (away from the camera).
Cosmetic randomness (ice bubbles) uses a fixed seed.
"""

from __future__ import annotations

import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from hookart import assets  # noqa: E402
from hookart.blender_util import script_args  # noqa: E402

SPECS = assets.parse_payload_specs()


def _finish(obj, col, mat_names, smooth=True):
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    col.objects.link(obj)
    for name in mat_names:
        obj.data.materials.append(bpy.data.materials[name])
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def sphere(col, name, radius, loc=(0, 0, 0), mat="MAT_metal", segments=64, rings=32):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, location=loc, segments=segments, ring_count=rings)
    obj = bpy.context.active_object
    obj.name = obj.data.name = name
    return _finish(obj, col, [mat])


def cylinder(col, name, radius, depth, loc=(0, 0, 0), rot=(0, 0, 0), mat="MAT_metal", vertices=64, bevel=0.0):
    bpy.ops.mesh.primitive_cylinder_add(radius=radius, depth=depth, location=loc, rotation=rot, vertices=vertices)
    obj = bpy.context.active_object
    obj.name = obj.data.name = name
    _finish(obj, col, [mat])
    if bevel:
        _bevel(obj, bevel)
    return obj


def box(col, name, size, loc=(0, 0, 0), mat="MAT_wood", bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.active_object
    obj.name = obj.data.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    _finish(obj, col, [mat])
    if bevel:
        _bevel(obj, bevel)
    return obj


def _bevel(obj, width):
    mod = obj.modifiers.new("Bevel", "BEVEL")
    mod.width = width
    mod.segments = 4
    mod.limit_method = "ANGLE"
    mod.harden_normals = True


# --------------------------------------------------------------------------
# Payloads (docs/08 §3 looks; sizes from kPayloadSpecs).
# --------------------------------------------------------------------------

def rubber_ball(col):
    r = SPECS["rubberBall"]["radius"]
    sphere(col, "rubber_ball", r, mat="MAT_rubber_ball")  # stripe is in the material


def iron_ball(col):
    sphere(col, "iron_ball", SPECS["ironBall"]["radius"], mat="MAT_iron")


def wood_box(col):
    w, h = SPECS["woodBox"]["width"], SPECS["woodBox"]["height"]
    box(col, "wood_box", (w, w, h), mat="MAT_wood", bevel=0.035)
    # Metal corner caps on the 8 corners, flush to within 1 cm of the faces.
    c = 0.12
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                loc = (sx * (w / 2 - c / 2 + 0.008), sy * (w / 2 - c / 2 + 0.008), sz * (h / 2 - c / 2 + 0.008))
                box(col, f"wood_box_cap_{'p' if sx > 0 else 'n'}{'p' if sy > 0 else 'n'}{'p' if sz > 0 else 'n'}",
                    (c, c, c), loc=loc, mat="MAT_metal", bevel=0.015)


def balloon(col):
    r = SPECS["balloon"]["radius"]
    sphere(col, "balloon", r, mat="MAT_balloon_pink")
    bpy.ops.mesh.primitive_cone_add(radius1=0.07, radius2=0.0, depth=0.09, location=(0, 0, -r - 0.025),
                                    rotation=(math.pi, 0, 0), vertices=32)
    knot = bpy.context.active_object
    knot.name = knot.data.name = "balloon_knot"
    _finish(knot, col, ["MAT_balloon_pink"])
    cylinder(col, "balloon_string", 0.008, 0.22, loc=(0, 0, -r - 0.07 - 0.11), mat="MAT_string", vertices=12)


def boom_barrel(col):
    w, h = SPECS["boomBarrel"]["width"], SPECS["boomBarrel"]["height"]
    r = w / 2
    cylinder(col, "boom_barrel", r, h, mat="MAT_barrel_orange", bevel=0.04)
    for i, z in enumerate((-h * 0.3, h * 0.3)):
        cylinder(col, f"boom_barrel_band_{i}", r + 0.004, 0.06, loc=(0, 0, z), mat="MAT_metal_dark")
    # Fuse leaning slightly right, out of the top lid.
    fuse_len = 0.16
    cylinder(col, "boom_barrel_fuse", 0.025, fuse_len, loc=(0.02, 0, h / 2 + fuse_len / 2 - 0.02),
             rot=(0, math.radians(12), 0), mat="MAT_fuse", vertices=16)


def ice_block(col):
    w, h = SPECS["iceBlock"]["width"], SPECS["iceBlock"]["height"]
    box(col, "ice_block", (w, w, h), mat="MAT_ice", bevel=0.06)
    rng = random.Random(7)  # cosmetic only, fixed seed => reproducible
    for i in range(9):
        loc = tuple(rng.uniform(-0.26, 0.26) for _ in range(3))
        sphere(col, f"ice_block_bubble_{i}", rng.uniform(0.018, 0.045), loc=loc, mat="MAT_ice_bubble",
               segments=16, rings=8)


# --------------------------------------------------------------------------
# Hookie spike (docs/14 §4): tiny idle/blink clip, frames 1–12 at 24 fps.
# --------------------------------------------------------------------------

def hookie_spike(col):
    body = sphere(col, "hookie_body", 0.3, mat="MAT_teal")
    body.scale = (1.0, 0.92, 0.9)
    parts = [body]
    sphere(col, "hookie_antenna_tip", 0.04, loc=(0, 0, 0.42), mat="MAT_brass", segments=24, rings=12)
    cylinder(col, "hookie_antenna", 0.012, 0.16, loc=(0, 0, 0.33), mat="MAT_metal_dark", vertices=12)
    for side, x in (("l", -0.11), ("r", 0.11)):
        eye_c = Vector((x, -0.22, 0.05))
        sphere(col, f"hookie_eye_{side}", 0.09, loc=eye_c, mat="MAT_eye_white", segments=32, rings=16)
        sphere(col, f"hookie_pupil_{side}", 0.045, loc=eye_c + Vector((0, -0.06, 0)), mat="MAT_eye_black",
               segments=24, rings=12)
        # Eyelid: a sphere hinged at the top of the eye; scale Z 0.08 = open, 1 = shut.
        lid = sphere(col, f"hookie_lid_{side}", 0.097, loc=(0, 0, 0), mat="MAT_teal", segments=32, rings=16)
        lid.data.transform(Matrix.Translation((0, 0, -0.097)))
        lid.location = eye_c + Vector((0, 0, 0.097))
        for frame, s in ((1, 0.08), (6, 0.08), (8, 1.0), (9, 1.0), (11, 0.08), (12, 0.08)):
            lid.scale = (1.0, 1.0, s)
            lid.keyframe_insert("scale", index=2, frame=frame)
        parts.append(lid)
    # Gentle idle bob of the whole character.
    rig = bpy.data.objects.new("hookie_root", None)
    col.objects.link(rig)
    for obj in list(col.objects):
        if obj is not rig and obj.parent is None:
            obj.parent = rig
    for frame, z in ((1, 0.0), (6, 0.02), (12, 0.0)):
        rig.location = (0, 0, z)
        rig.keyframe_insert("location", index=2, frame=frame)


MODELS = {
    "rubber_ball": ("payloads", rubber_ball),
    "iron_ball": ("payloads", iron_ball),
    "wood_box": ("payloads", wood_box),
    "balloon": ("payloads", balloon),
    "boom_barrel": ("payloads", boom_barrel),
    "ice_block": ("payloads", ice_block),
    "hookie_spike": ("hookie", hookie_spike),
}


def build_one(name: str) -> str:
    folder, fn = MODELS[name]
    col = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(col)
    fn(col)
    out = os.path.join(assets.REPO, "art", folder, f"{name}.blend")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    datablocks = {col, *col.objects}
    bpy.data.libraries.write(out, datablocks, path_remap="RELATIVE_ALL", fake_user=True, compress=True)
    print(f"[build_models] wrote {out} ({len(col.objects)} objects)")
    return out


def main() -> None:
    args = script_args()
    names = list(MODELS)
    if "--only" in args:
        names = args[args.index("--only") + 1].split(",")
    for name in names:
        build_one(name)


if __name__ == "__main__":
    main()
