"""Model the payload kinds, the scene props and the Hookie spike as .blend files.

Run headless with the master scene loaded, so every model uses the shared
material library:

    "/c/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b art/master_scene.blend \
        --python tool/art/build_models.py -- [--only rubber_ball,wood_box]

Writes one file per asset (``art/payloads/<name>.blend``,
``art/props/<name>.blend`` for the launcher, anchor, gear, targets and solid
tiles, ``art/fx/<name>.blend`` for the feedback effects,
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
from hookart.blender_util import hex_color, script_args, set_if  # noqa: E402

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


# --------------------------------------------------------------------------
# Scene props (WP N; docs/08 §3 looks). Sizes in metres: launcher base
# radius 0.4 + 0.7 m barrel (LauncherComponent), anchor sensor r = 0.15
# (AnchorComponent), gear r = kGearRadius 0.3, target nominal sizes from the
# level files. Round props that face the viewer are tilted FACE_TILT about X
# so their face is square-on to the 15°-down camera and the sprite can be
# turned at runtime without looking skewed.
# --------------------------------------------------------------------------

FACE_TILT = math.radians(90.0 - assets.CAMERA_TILT_DEG)

# Solid tiles: a 1 m x 1 m face, SOLID_TILE_DEPTH deep, drawn 9-slice at
# runtime (docs/14 §3: "solids are 9-slice where possible").
SOLID_TILE = 1.0
SOLID_TILE_DEPTH = 0.3


def torus(col, name, major, minor, loc=(0, 0, 0), rot=(0, 0, 0), mat="MAT_brass"):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, location=loc, rotation=rot,
                                     major_segments=64, minor_segments=24)
    obj = bpy.context.active_object
    obj.name = obj.data.name = name
    return _finish(obj, col, [mat])


def _tilt_root(col, name, angle=FACE_TILT):
    """Parents every top-level object of [col] to an empty turned [angle] about X."""
    rig = bpy.data.objects.new(name, None)
    col.objects.link(rig)
    for obj in list(col.objects):
        if obj is not rig and obj.parent is None:
            obj.parent = rig
    rig.rotation_euler = (angle, 0.0, 0.0)
    return rig


def _solid_tile(col, name, mat, bevel):
    s, d = SOLID_TILE, SOLID_TILE_DEPTH
    return box(col, name, (s, d, s), mat=mat, bevel=bevel)


def tile_wood(col):
    _solid_tile(col, "tile_wood", "MAT_wood", 0.03)


def tile_stone(col):
    _solid_tile(col, "tile_stone", "MAT_stone", 0.05)


def tile_ice(col):
    _solid_tile(col, "tile_ice", "MAT_ice", 0.05)


def tile_rubber(col):
    _solid_tile(col, "tile_rubber", "MAT_rubber", 0.06)


def tile_metal(col):
    _solid_tile(col, "tile_metal", "MAT_steel_blue", 0.025)
    # Rivets in the four corners (they land in the 9-slice corners).
    y = -SOLID_TILE_DEPTH / 2
    for sx in (-1, 1):
        for sz in (-1, 1):
            r = sphere(col, f"tile_metal_rivet_{'p' if sx > 0 else 'n'}{'p' if sz > 0 else 'n'}", 0.028,
                       loc=(sx * 0.44, y, sz * 0.44), mat="MAT_metal", segments=24, rings=12)
            r.scale = (1.0, 0.45, 1.0)


def launcher_base(col):
    """Steel drum with a brass gear ring; the turret sits on its centre."""
    cylinder(col, "launcher_base_drum", 0.36, 0.34, loc=(0, 0, -0.1), mat="MAT_steel_blue", bevel=0.04)
    cylinder(col, "launcher_base_ring", 0.38, 0.08, loc=(0, 0, -0.1), mat="MAT_brass", bevel=0.01)
    teeth = 16
    for i in range(teeth):
        a = 2 * math.pi * i / teeth
        t = box(col, f"launcher_base_tooth_{i:02d}", (0.06, 0.06, 0.08),
                loc=(0.39 * math.cos(a), 0.39 * math.sin(a), -0.1), mat="MAT_brass", bevel=0.008)
        t.rotation_euler = (0, 0, a)
    cylinder(col, "launcher_base_foot", 0.3, 0.06, loc=(0, 0, -0.3), mat="MAT_metal_dark", bevel=0.015)


def launcher_turret(col):
    """Brass hub at the pivot with a steel barrel along +X (aim angle 0)."""
    sphere(col, "launcher_turret_hub", 0.24, mat="MAT_brass")
    y90 = (0, math.pi / 2, 0)
    cylinder(col, "launcher_turret_barrel", 0.09, 0.62, loc=(0.41, 0, 0), rot=y90, mat="MAT_metal", bevel=0.01)
    cylinder(col, "launcher_turret_muzzle", 0.12, 0.08, loc=(0.68, 0, 0), rot=y90, mat="MAT_metal_dark",
             bevel=0.015)
    cylinder(col, "launcher_turret_collar", 0.13, 0.06, loc=(0.2, 0, 0), rot=y90, mat="MAT_brass", bevel=0.01)


def anchor_ring(col):
    """Brass ring on a bolt, face-on to the camera."""
    torus(col, "anchor_ring", 0.115, 0.035, mat="MAT_brass")
    cylinder(col, "anchor_plate", 0.085, 0.03, loc=(0, 0, -0.06), mat="MAT_metal_dark", vertices=6, bevel=0.006)
    cylinder(col, "anchor_bolt", 0.035, 0.08, loc=(0, 0, -0.02), mat="MAT_metal", vertices=6, bevel=0.005)
    _tilt_root(col, "anchor_tilt")


def gear_cog(col):
    """Shiny golden cog, face-on to the camera; spun at runtime."""
    cylinder(col, "gear_disc", 0.235, 0.08, mat="MAT_gold", bevel=0.012)
    teeth = 10
    for i in range(teeth):
        a = 2 * math.pi * i / teeth
        t = box(col, f"gear_tooth_{i:02d}", (0.075, 0.09, 0.08), loc=(0.255 * math.cos(a), 0.255 * math.sin(a), 0),
                mat="MAT_gold", bevel=0.012)
        t.rotation_euler = (0, 0, a + math.pi / 2)
    cylinder(col, "gear_hub", 0.08, 0.11, mat="MAT_brass", bevel=0.01)
    cylinder(col, "gear_axle", 0.035, 0.12, mat="MAT_metal_dark", vertices=6)
    _tilt_root(col, "gear_tilt")


def target_basket(col):
    """Open-top woven basket, 1.4 m wide, 1.0 m tall, 0.8 m deep."""
    w, h, d, t = 1.4, 1.0, 0.8, 0.06
    box(col, "basket_bottom", (w, d, 0.08), loc=(0, 0, -h / 2 + 0.04), mat="MAT_wicker", bevel=0.02)
    for side, y in (("front", -d / 2 + t / 2), ("back", d / 2 - t / 2)):
        box(col, f"basket_{side}", (w, t, h), loc=(0, y, 0), mat="MAT_wicker", bevel=0.02)
    for side, x in (("left", -w / 2 + t / 2), ("right", w / 2 - t / 2)):
        box(col, f"basket_{side}", (t, d, h), loc=(x, 0, 0), mat="MAT_wicker", bevel=0.02)
    y90 = (0, math.pi / 2, 0)
    x90 = (math.pi / 2, 0, 0)
    for side, y in (("front", -d / 2 + t / 2), ("back", d / 2 - t / 2)):
        cylinder(col, f"basket_rim_{side}", 0.045, w, loc=(0, y, h / 2), rot=y90, mat="MAT_wood", vertices=24)
    for side, x in (("left", -w / 2 + t / 2), ("right", w / 2 - t / 2)):
        cylinder(col, f"basket_rim_{side}", 0.045, d, loc=(x, 0, h / 2), rot=x90, mat="MAT_wood", vertices=24)
    for i, z in enumerate((-0.25, 0.05)):
        cylinder(col, f"basket_band_{i}", 0.022, w - 0.04, loc=(0, -d / 2 - 0.005, z), rot=y90, mat="MAT_wood",
                 vertices=16)


def target_pad(col):
    """Landing pad: dark plinth with a glowing top, 1.4 m wide, 0.2 m tall."""
    box(col, "pad_plinth", (1.4, 0.8, 0.2), mat="MAT_metal_dark", bevel=0.03)
    box(col, "pad_glow", (1.2, 0.6, 0.03), loc=(0, 0, 0.1), mat="MAT_pad_glow", bevel=0.01)
    for sx in (-1, 1):
        box(col, f"pad_stripe_{'p' if sx > 0 else 'n'}", (0.08, 0.02, 0.12), loc=(sx * 0.55, -0.41, 0),
            mat="MAT_gold", bevel=0.005)


def target_pipe(col):
    """Upright pipe mouth, 1.0 m across and 1.0 m tall, open at the top."""
    cylinder(col, "pipe_body", 0.48, 1.0, mat="MAT_pipe_green", bevel=0.02)
    cylinder(col, "pipe_hole", 0.42, 0.02, loc=(0, 0, 0.5), mat="MAT_hole")
    torus(col, "pipe_lip", 0.47, 0.04, loc=(0, 0, 0.5), mat="MAT_pipe_green")
    cylinder(col, "pipe_band", 0.5, 0.08, loc=(0, 0, -0.2), mat="MAT_metal_dark", bevel=0.01)


# --------------------------------------------------------------------------
# Feedback effects (WP T; docs/08 §6): the steam puff at the launcher muzzle
# and the sparkles of a collected gear. Both are short `type: clip` frame
# sequences in the common atlas. The effect's own timing (swell, drift, rise,
# fade) stays in code (`lib/game/fx/fx_curves.dart`); the frames only carry
# the look and how the shape changes. Their materials are made here (not in
# the master scene) so adding them does not rebuild master_scene.blend.
# --------------------------------------------------------------------------

# Steam blobs, modelled at the puff's *end* size (kSteamPuffEndRadius 0.26 m)
# along +X from the muzzle (the pivot): (x, z, radius) at the first and the
# last clip frame. Dense and round at first, looser and torn at the end; the
# runtime scales the sprite with the puff radius, so the frames do not grow.
STEAM_FRAMES = 6
STEAM_BLOBS = (
    ((0.10, 0.00, 0.20), (0.08, 0.05, 0.16)),
    ((0.22, -0.03, 0.22), (0.25, 0.10, 0.19)),
    ((0.31, 0.04, 0.18), (0.40, -0.07, 0.16)),
    ((0.20, 0.09, 0.14), (0.31, 0.21, 0.12)),
    ((0.34, -0.03, 0.12), (0.50, 0.08, 0.10)),
)

# Sparkle: a four-point star (tip radius in metres) with a soft halo, face-on
# to the camera. Frame 0 is the star upright, frame 1 turned 45° and smaller,
# so alternating the two reads as a twinkle.
SPARKLE_TIP = 0.12
SPARKLE_WAIST = 0.028


def _soft_material(name: str, color: str, emission: float, alpha: float, noise: bool):
    """Principled material whose alpha falls off towards the silhouette
    (Layer Weight facing), so a sphere reads as a soft puff or halo."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = hex_color(color)
    bsdf.inputs["Roughness"].default_value = 1.0
    bsdf.inputs["Specular IOR Level"].default_value = 0.0
    bsdf.inputs["Emission Color"].default_value = hex_color(color)
    bsdf.inputs["Emission Strength"].default_value = emission
    weight = nt.nodes.new("ShaderNodeLayerWeight")
    weight.inputs["Blend"].default_value = 0.5
    # 1 - facing: 1 face-on, 0 at the rim; squared for a softer edge.
    inv = nt.nodes.new("ShaderNodeMath")
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1.0
    nt.links.new(weight.outputs["Facing"], inv.inputs[1])
    soft = nt.nodes.new("ShaderNodeMath")
    soft.operation = "POWER"
    soft.inputs[1].default_value = 2.0
    nt.links.new(inv.outputs["Value"], soft.inputs[0])
    out = soft.outputs["Value"]
    if noise:
        # Billowy density: fixed procedural noise (deterministic, no seed).
        tex = nt.nodes.new("ShaderNodeTexNoise")
        tex.inputs["Scale"].default_value = 9.0
        tex.inputs["Detail"].default_value = 3.0
        rng = nt.nodes.new("ShaderNodeMapRange")
        rng.inputs["To Min"].default_value = 0.55
        rng.inputs["To Max"].default_value = 1.15
        nt.links.new(tex.outputs["Fac"], rng.inputs["Value"])
        mul = nt.nodes.new("ShaderNodeMath")
        mul.operation = "MULTIPLY"
        mul.use_clamp = True
        nt.links.new(out, mul.inputs[0])
        nt.links.new(rng.outputs["Result"], mul.inputs[1])
        out = mul.outputs["Value"]
    scale = nt.nodes.new("ShaderNodeMath")
    scale.operation = "MULTIPLY"
    scale.use_clamp = True
    scale.inputs[1].default_value = alpha
    nt.links.new(out, scale.inputs[0])
    nt.links.new(scale.outputs["Value"], bsdf.inputs["Alpha"])
    set_if(mat, "surface_render_method", "BLENDED")
    set_if(mat, "use_transparency_overlap", True)
    mat.diffuse_color = hex_color(color)
    return mat


def _glow_material(name: str, color: str, strength: float):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = hex_color(color)
    bsdf.inputs["Emission Color"].default_value = hex_color(color)
    bsdf.inputs["Emission Strength"].default_value = strength
    bsdf.inputs["Roughness"].default_value = 0.4
    mat.diffuse_color = hex_color(color)
    return mat


def fx_steam_puff(col):
    """Soft cluster of steam blobs drifting out along +X (the barrel)."""
    mat = _soft_material("MAT_fx_steam", "#EEF2F4", emission=0.35, alpha=0.9, noise=True)
    for i, ((x0, z0, r0), (x1, z1, r1)) in enumerate(STEAM_BLOBS):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=48, ring_count=24)
        obj = bpy.context.active_object
        obj.name = obj.data.name = f"steam_blob_{i}"
        _finish(obj, col, [])
        obj.data.materials.append(mat)
        for frame, (x, z, r) in ((1, (x0, z0, r0)), (STEAM_FRAMES, (x1, z1, r1))):
            obj.location = (x, 0.0, z)
            obj.scale = (r, r, r)
            obj.keyframe_insert("location", frame=frame)
            obj.keyframe_insert("scale", frame=frame)


def _star_mesh(name: str, tip: float, waist: float):
    verts = [(0.0, 0.0, 0.0)]
    for i in range(8):
        a = math.pi / 2 - i * math.pi / 4
        r = tip if i % 2 == 0 else waist
        verts.append((r * math.cos(a), r * math.sin(a), 0.0))
    faces = [(0, 1 + i, 1 + (i + 1) % 8) for i in range(8)]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    return mesh


def fx_sparkle(col):
    """Four-point star with a soft halo; frame 1 turned 45° and smaller."""
    star = bpy.data.objects.new("sparkle_star", _star_mesh("sparkle_star", SPARKLE_TIP, SPARKLE_WAIST))
    col.objects.link(star)
    star.data.materials.append(_glow_material("MAT_fx_sparkle", "#FFF1B0", 6.0))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.06, segments=32, ring_count=16)
    halo = bpy.context.active_object
    halo.name = halo.data.name = "sparkle_halo"
    _finish(halo, col, [])
    halo.data.materials.append(_soft_material("MAT_fx_sparkle_halo", "#FFD27A", emission=3.0, alpha=0.8,
                                              noise=False))
    for frame, angle, s in ((1, 0.0, 1.0), (2, math.pi / 4, 0.7)):
        star.rotation_euler = (0.0, 0.0, angle)
        star.scale = (s, s, s)
        star.keyframe_insert("rotation_euler", index=2, frame=frame)
        star.keyframe_insert("scale", frame=frame)
        halo.scale = (s, s, s)
        halo.keyframe_insert("scale", frame=frame)
    _tilt_root(col, "sparkle_tilt")


MODELS = {
    "rubber_ball": ("payloads", rubber_ball),
    "iron_ball": ("payloads", iron_ball),
    "wood_box": ("payloads", wood_box),
    "balloon": ("payloads", balloon),
    "boom_barrel": ("payloads", boom_barrel),
    "ice_block": ("payloads", ice_block),
    "hookie_spike": ("hookie", hookie_spike),
    "tile_wood": ("props", tile_wood),
    "tile_metal": ("props", tile_metal),
    "tile_stone": ("props", tile_stone),
    "tile_ice": ("props", tile_ice),
    "tile_rubber": ("props", tile_rubber),
    "launcher_base": ("props", launcher_base),
    "launcher_turret": ("props", launcher_turret),
    "anchor_ring": ("props", anchor_ring),
    "gear_cog": ("props", gear_cog),
    "target_basket": ("props", target_basket),
    "target_pad": ("props", target_pad),
    "target_pipe": ("props", target_pipe),
    "fx_steam_puff": ("fx", fx_steam_puff),
    "fx_sparkle": ("fx", fx_sparkle),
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
