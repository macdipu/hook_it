"""Model the payload kinds, the scene props and the Hookie spike as .blend files.

Run headless with the master scene loaded, so every model uses the shared
material library:

    "/c/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b art/master_scene.blend \
        --python tool/art/build_models.py -- [--only rubber_ball,wood_box]

Writes one file per asset (``art/payloads/<name>.blend``,
``art/props/<name>.blend`` for the launcher, anchor, gear, targets, solid
tiles, mechanisms, hazards and the water strip, ``art/fx/<name>.blend`` for the feedback effects,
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
    """Light brushed steel plate with bevelled edges and domed rivets.

    Rivets sit on dark washers near the four corners and at the middle of
    each edge (they repeat with the 9-slice edges, about once a metre), so
    the plate reads as metal even against dark backgrounds.
    """
    _solid_tile(col, "tile_metal", "MAT_steel_plate", 0.03)
    y = -SOLID_TILE_DEPTH / 2
    # No washer straddles a 0.1 m 9-slice border (kSolidTileInsets), so no
    # rivet is cut where slices repeat. The sides and bottom sit inside their
    # borders; the top border is mostly the visible top face, so the top row
    # sits just below it and repeats with the middle (a rivet row a metre).
    e, top = 0.46, 0.42
    spots = [(sx * e, z) for sx in (-1, 1) for z in (top, -e)]
    spots += [(0.0, top), (0.0, -e), (e, 0.0), (-e, 0.0)]
    for i, (x, z) in enumerate(spots):
        cylinder(col, f"tile_metal_washer_{i}", 0.03, 0.01, loc=(x, y - 0.002, z), rot=(math.pi / 2, 0, 0),
                 mat="MAT_metal_dark", vertices=24)
        r = sphere(col, f"tile_metal_rivet_{i}", 0.025, loc=(x, y - 0.007, z), mat="MAT_steel_plate",
                   segments=24, rings=12)
        r.scale = (1.0, 0.5, 1.0)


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



# --------------------------------------------------------------------------
# Mechanisms, hazards and zone strips (WP AB; docs/08 Â§3-Â§4). Sizes come
# from the component code and docs/04: lever arm thickness kLeverArmThickness
# 0.14, handle r kLeverHandleRadius 0.2, spring pad kSpringPadWidth x
# kSpringPadHeight 1 x 0.25. Bars, slabs and strips are modelled at a nominal
# size and centred on the origin; the runtime 9-slices or tiles them over
# the body's rectangle (lib/game/render/mechanism_art.dart, hazard_art.dart,
# zone_art.dart). Their extra materials are made here, like the effects, so
# master_scene.blend is not rebuilt.
# --------------------------------------------------------------------------

LEVER_ARM_LENGTH = 1.0
LEVER_ARM_THICKNESS = 0.14
LEVER_ARM_DEPTH = 0.1
LEVER_HANDLE_RADIUS = 0.2
LEVER_BASE_RADIUS = 0.22
GATE_SIZE = (0.3, 2.2, 0.3)  # width, height, depth
PLATFORM_SIZE = (2.0, 0.3, 0.6)
SEESAW_SIZE = (3.0, 0.2, 0.5)
SPRING_FRAMES = 3
SPIKE_COUNT = 4  # per 1 m tile, so tiles repeat seamlessly
WATER_WAVE_AMPLITUDE = 0.035


def _mech_material(name: str, color: str, metallic: float = 0.0, roughness: float = 0.5,
                   emission: float = 0.0, alpha: float = 1.0):
    mat = bpy.data.materials.get(name)
    if mat is not None:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = hex_color(color)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        bsdf.inputs["Emission Color"].default_value = hex_color(color)
        bsdf.inputs["Emission Strength"].default_value = emission
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
        set_if(mat, "surface_render_method", "BLENDED")
    mat.diffuse_color = hex_color(color)
    return mat


def _mech_materials():
    _mech_material("MAT_mech_red", "#C8392B", roughness=0.35)
    _mech_material("MAT_mech_yellow", "#F2B632", roughness=0.45)
    _mech_material("MAT_mech_black", "#1E1F24", roughness=0.6)
    _mech_material("MAT_mech_green", "#4CB867", roughness=0.4)
    _mech_material("MAT_mech_spike", "#C9CED6", metallic=0.9, roughness=0.25)
    _mech_material("MAT_mech_electric", "#7FD8FF", emission=1.2, roughness=0.3)
    _mech_material("MAT_water_body", "#3C8CE6", roughness=0.1, emission=0.4, alpha=0.6)
    _mech_material("MAT_water_foam", "#E8F6FF", roughness=0.3, emission=0.6, alpha=0.9)


def _hazard_stripes(col, prefix, width, height, depth, z):
    """A yellow cap with three black diagonal-looking bars across its face."""
    box(col, f"{prefix}_cap", (width, depth, height), loc=(0, 0, z), mat="MAT_mech_yellow", bevel=0.01)
    # Kept inside the cap's width so the silhouette stays the gate's width.
    for i, x in enumerate((-width / 4, 0.0, width / 4)):
        s = box(col, f"{prefix}_stripe_{i}", (width / 7, 0.01, height * 0.9), loc=(x, -depth / 2 - 0.004, z),
                mat="MAT_mech_black")
        s.rotation_euler = (0, math.radians(30), 0)


def lever_base(col):
    """Round steel bracket plate with a brass hub, face-on; fixed at the pivot."""
    _mech_materials()
    cylinder(col, "lever_base_plate", LEVER_BASE_RADIUS, 0.06, mat="MAT_steel_blue", vertices=8, bevel=0.012)
    cylinder(col, "lever_base_hub", 0.09, 0.1, loc=(0, 0, 0.04), mat="MAT_brass", bevel=0.01)
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        cylinder(col, f"lever_base_bolt_{i}", 0.025, 0.08, loc=(0.15 * math.cos(a), 0.15 * math.sin(a), 0.02),
                 mat="MAT_metal", vertices=6)
    _tilt_root(col, "lever_base_tilt")


def lever_arm(col):
    """Wooden arm with steel bands at both ends, 1 m along X (9-sliced)."""
    _mech_materials()
    L, t, d = LEVER_ARM_LENGTH, LEVER_ARM_THICKNESS, LEVER_ARM_DEPTH
    box(col, "lever_arm_bar", (L, d, t), mat="MAT_wood", bevel=0.02)
    for side, x in (("n", -L / 2 + 0.04), ("p", L / 2 - 0.04)):
        box(col, f"lever_arm_band_{side}", (0.06, d + 0.012, t + 0.012), loc=(x, 0, 0), mat="MAT_metal_dark",
            bevel=0.006)


def lever_handle(col):
    """Red knob at the tip of the arm: the hookable handle (r 0.2 m)."""
    _mech_materials()
    sphere(col, "lever_handle_knob", LEVER_HANDLE_RADIUS * 0.92, mat="MAT_mech_red")
    torus(col, "lever_handle_collar", LEVER_HANDLE_RADIUS * 0.62, 0.03, loc=(0, 0, 0),
          rot=(FACE_TILT, 0, 0), mat="MAT_brass")


def gate(col):
    """Sliding steel door panel with hazard-striped ends (9-sliced in Y)."""
    _mech_materials()
    w, h, d = GATE_SIZE
    cap = 0.18
    box(col, "gate_panel", (w * 0.9, d * 0.9, h - 2 * cap), mat="MAT_steel_blue", bevel=0.015)
    box(col, "gate_groove", (w * 0.3, 0.02, h - 2 * cap - 0.1), loc=(0, -d * 0.45 - 0.005, 0), mat="MAT_metal_dark")
    _hazard_stripes(col, "gate_top", w, cap, d, h / 2 - cap / 2)
    _hazard_stripes(col, "gate_bottom", w, cap, d, -h / 2 + cap / 2)


def platform(col):
    """Steel girder platform with brass end caps (9-sliced, middle tiled)."""
    _mech_materials()
    w, h, d = PLATFORM_SIZE
    box(col, "platform_deck", (w - 0.2, d, h), mat="MAT_steel_blue", bevel=0.02)
    box(col, "platform_trim", (w - 0.2, 0.02, h * 0.25), loc=(0, -d / 2 - 0.006, h * 0.18), mat="MAT_brass")
    for side, x in (("n", -w / 2 + 0.05), ("p", w / 2 - 0.05)):
        box(col, f"platform_cap_{side}", (0.1, d, h), loc=(x, 0, 0), mat="MAT_metal_dark", bevel=0.02)
        sphere(col, f"platform_bolt_{side}", 0.025, loc=(x, -d / 2 - 0.005, 0), mat="MAT_brass", segments=16,
               rings=8)


def button(col):
    """Pressure plate: red plate in a dark housing; frame 1 up, frame 2 down."""
    _mech_materials()
    box(col, "button_housing", (1.0, 0.5, 0.1), loc=(0, 0, -0.07), mat="MAT_metal_dark", bevel=0.02)
    plate = box(col, "button_plate", (0.8, 0.4, 0.08), mat="MAT_mech_red", bevel=0.015)
    for frame, z in ((1, 0.03), (2, -0.03)):
        plate.location = (0, 0, z)
        plate.keyframe_insert("location", index=2, frame=frame)


def seesaw_plank(col):
    """Wooden plank with steel bands, 3 m long (9-sliced, middle tiled)."""
    _mech_materials()
    w, h, d = SEESAW_SIZE
    box(col, "seesaw_plank_board", (w, d, h), mat="MAT_wood", bevel=0.02)
    for side, x in (("n", -w / 2 + 0.06), ("p", w / 2 - 0.06)):
        box(col, f"seesaw_plank_band_{side}", (0.06, d + 0.012, h + 0.012), loc=(x, 0, 0), mat="MAT_metal_dark",
            bevel=0.006)


def _prism(col, name, outline, depth, mat, plane="xz", bevel=0.0):
    """Extrudes the 2D [outline] by [depth]: drawn in the screen plane (XZ,
    extruded along Y) or, for face-on parts that are tilted later, in XY
    (extruded along Z)."""
    n = len(outline)
    if plane == "xz":
        verts = [(u, -depth / 2, v) for u, v in outline] + [(u, depth / 2, v) for u, v in outline]
    else:
        verts = [(u, v, depth / 2) for u, v in outline] + [(u, v, -depth / 2) for u, v in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    faces += [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    mesh.validate()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.data.materials.append(bpy.data.materials[mat])
    # Consistent outward normals whatever the outline's winding.
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    if bevel:
        _bevel(obj, bevel)
    return obj


def seesaw_pivot(col):
    """Steel fulcrum; its apex (the origin) is the hinge point."""
    _mech_materials()
    _prism(col, "seesaw_pivot_wedge", [(0.0, 0.0), (0.32, -0.42), (-0.32, -0.42)], 0.3, "MAT_steel_blue",
           bevel=0.015)
    box(col, "seesaw_pivot_foot", (0.76, 0.36, 0.06), loc=(0, 0, -0.42), mat="MAT_metal_dark", bevel=0.01)
    cylinder(col, "seesaw_pivot_pin", 0.05, 0.36, rot=(math.pi / 2, 0, 0), mat="MAT_brass")


def spring(col):
    """Impulse pad: green top on a coil; frames 1-3 compress the coil."""
    _mech_materials()
    box(col, "spring_base", (1.0, 0.5, 0.06), loc=(0, 0, -0.095), mat="MAT_metal_dark", bevel=0.015)
    top = box(col, "spring_top", (1.0, 0.5, 0.06), mat="MAT_mech_green", bevel=0.015)
    coils = []
    for i in range(3):
        c = torus(col, f"spring_coil_{i}", 0.12, 0.026, mat="MAT_metal")
        c.scale = (2.4, 1.0, 1.0)
        coils.append(c)
    # Rest: top at z +0.095 (pad 0.25 m tall); compressed: top 0.1 m lower.
    for frame, top_z in ((1, 0.095), (2, 0.045), (3, -0.005)):
        top.location = (0, 0, top_z)
        top.keyframe_insert("location", index=2, frame=frame)
        lo, hi = -0.065, top_z - 0.03
        for i, c in enumerate(coils):
            c.location = (0, 0, lo + (hi - lo) * (i + 0.5) / len(coils))
            c.keyframe_insert("location", index=2, frame=frame)


def spikes(col):
    """1 m strip of steel spikes on a dark rail; tiles seamlessly along X."""
    _mech_materials()
    box(col, "spikes_rail", (1.0, 0.3, 0.12), loc=(0, 0, -0.19), mat="MAT_mech_black")
    step = 1.0 / SPIKE_COUNT
    for i in range(SPIKE_COUNT):
        x = -0.5 + step * (i + 0.5)
        bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=step * 0.68, depth=0.38,
                                        location=(x, 0, 0.06), rotation=(0, 0, math.pi / 4))
        cone = bpy.context.active_object
        cone.name = cone.data.name = f"spikes_spike_{i}"
        _finish(cone, col, ["MAT_mech_spike"], smooth=False)


def saw(col):
    """Toothed steel saw blade, face-on (r 0.5 m nominal); spun at runtime."""
    _mech_materials()
    cylinder(col, "saw_disc", 0.43, 0.04, mat="MAT_mech_spike", bevel=0.006)
    teeth = 16
    for i in range(teeth):
        a = 2 * math.pi * i / teeth
        b = a + 2 * math.pi / teeth
        # A hooked tooth: rises from the rim at a, peaks just before b.
        pts = [(0.42 * math.cos(a), 0.42 * math.sin(a)),
               (0.5 * math.cos(b - 0.08), 0.5 * math.sin(b - 0.08)),
               (0.42 * math.cos(b), 0.42 * math.sin(b)),
               (0.3 * math.cos((a + b) / 2), 0.3 * math.sin((a + b) / 2))]
        _prism(col, f"saw_tooth_{i:02d}", pts, 0.035, "MAT_mech_spike", plane="xy")
    cylinder(col, "saw_hub", 0.1, 0.07, mat="MAT_mech_yellow", bevel=0.01)
    cylinder(col, "saw_axle", 0.04, 0.09, mat="MAT_metal_dark", vertices=6)
    _tilt_root(col, "saw_tilt")


def electric_node(col):
    """Emitter post of an electric barrier: dark collar and a glowing orb."""
    _mech_materials()
    sphere(col, "electric_node_orb", 0.09, mat="MAT_mech_electric", segments=32, rings=16)
    torus(col, "electric_node_collar", 0.1, 0.03, mat="MAT_metal_dark")
    _tilt_root(col, "electric_node_tilt")


def _ribbon(col, name, z_top, z_bottom, mat, segments=64):
    """Face-on ribbon over x in [-0.5, 0.5] whose edges follow z_top(x) and
    z_bottom(x); periodic functions with a 1 m period tile seamlessly."""
    verts, faces = [], []
    for i in range(segments + 1):
        x = -0.5 + i / segments
        verts += [(x, 0.0, z_bottom(x)), (x, 0.0, z_top(x))]
        if i:
            b = 2 * (i - 1)
            faces.append((b, b + 2, b + 3, b + 1))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.data.materials.append(bpy.data.materials[mat])
    return obj


def water_surface(col):
    """1 m wave crest strip (foam over translucent water), 1 m periodic.

    Face-on to the camera; the origin is the mean surface line. The runtime
    tiles it along the top of a water zone and scrolls it with time.
    """
    _mech_materials()
    a = WATER_WAVE_AMPLITUDE
    k = 2 * math.pi

    def wave(x):
        return a * math.sin(k * x) + a * 0.35 * math.sin(2 * k * x + 1.0)

    _ribbon(col, "water_surface_body", wave, lambda x: -0.16, "MAT_water_body")
    foam = _ribbon(col, "water_surface_foam", lambda x: wave(x) + 0.012, lambda x: wave(x) - 0.022,
                   "MAT_water_foam")
    foam.location = (0, -0.01, 0)


# --------------------------------------------------------------------------
# World 2 forest kit (WP AH; docs/08 §4 Forest: greens, golden light). All
# frames go to the w2_forest atlas. Materials are procedural (fixed noise, no
# seed) and made here, so art/master_scene.blend is not rebuilt. Solid tiles
# share the common tile's 1 m face and 0.3 m depth and keep their mossy or
# grassy cap inside the 0.1 m top border (kSolidTileInsets), so the cap is
# drawn once along the top of a solid and never repeats down a wall.
# --------------------------------------------------------------------------

FOREST_CAP = 0.025  # moss / grass cap thickness on a tile's front face
FALLING_PLATFORM_SIZE = (2.0, 0.3, 0.6)  # width, height, depth (nominal)
FALLING_PLANKS = 8
# Per plank (cracked frame): turn about Y (deg) and drop (m). Fixed values,
# no randomness; drops always exceed the corner lift of the turn, so the
# cracked frame stays inside the intact silhouette.
FALLING_CRACK = ((3, 0.02), (-4, 0.03), (2, 0.025), (-3, 0.04), (4, 0.035), (-2, 0.02), (3, 0.03), (-4, 0.025))
FALLING_TILT = (0.6, -0.4, 0.3, -0.7, 0.5, -0.3, 0.4, -0.5)  # intact frame: hand-laid look (deg)
BRANCH_LIMB_LENGTH = 1.0
BRANCH_LIMB_ROOT_RADIUS = 0.085
BRANCH_LIMB_TIP_RADIUS = 0.05
# Leaves of the branch tip: (x, z, length, screen angle deg, material index).
BRANCH_LEAVES = (
    (0.02, 0.10, 0.12, 35, 0), (0.10, 0.16, 0.13, 60, 1), (0.20, 0.12, 0.12, 20, 2),
    (0.26, 0.03, 0.13, -5, 0), (0.22, -0.08, 0.12, -30, 1), (0.12, -0.14, 0.13, -60, 2),
    (0.02, -0.10, 0.11, -35, 1), (0.14, 0.03, 0.12, 10, 2), (0.06, 0.02, 0.10, 80, 0),
    (0.18, -0.02, 0.11, -15, 0), (-0.04, 0.02, 0.10, 100, 2), (0.30, -0.06, 0.10, -20, 2),
    (0.28, 0.11, 0.10, 30, 1), (0.08, 0.20, 0.10, 75, 0),
)


def _node_material(name: str, roughness: float = 0.8):
    mat = bpy.data.materials.get(name)
    if mat is not None:
        return mat, None, None
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Specular IOR Level"].default_value = 0.3
    return mat, nt, bsdf


def _forest_ramp(nt, fac, stops):
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    els = ramp.color_ramp.elements
    els[0].position, els[0].color = stops[0][0], hex_color(stops[0][1])
    els[1].position, els[1].color = stops[-1][0], hex_color(stops[-1][1])
    for pos, col in stops[1:-1]:
        els.new(pos).color = hex_color(col)
    nt.links.new(fac, ramp.inputs["Fac"])
    return ramp


def _forest_bump(nt, bsdf, height, strength):
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = strength
    nt.links.new(height, bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])


def _forest_materials():
    """Bark, moss, earth, weathered planks and three leaf greens."""
    # Bark: deep furrows running along X (logs and limbs lie along X).
    mat, nt, bsdf = _node_material("MAT_forest_bark", 0.9)
    if nt is not None:
        coords = nt.nodes.new("ShaderNodeTexCoord").outputs["Object"]
        wave = nt.nodes.new("ShaderNodeTexWave")
        wave.wave_type, wave.bands_direction = "BANDS", "Z"
        wave.inputs["Scale"].default_value = 7.0
        wave.inputs["Distortion"].default_value = 4.0
        wave.inputs["Detail"].default_value = 3.0
        wave.inputs["Detail Scale"].default_value = 1.5
        nt.links.new(coords, wave.inputs["Vector"])
        ramp = _forest_ramp(nt, wave.outputs["Fac"], [(0.1, "#30221A"), (0.5, "#553A2A"), (0.95, "#74553B")])
        nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
        _forest_bump(nt, bsdf, wave.outputs["Fac"], 0.6)
        mat.diffuse_color = hex_color("#5A3F2C")
    # Moss / grass: soft speckled greens.
    mat, nt, bsdf = _node_material("MAT_forest_moss", 0.95)
    if nt is not None:
        coords = nt.nodes.new("ShaderNodeTexCoord").outputs["Object"]
        noise = nt.nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = 14.0
        noise.inputs["Detail"].default_value = 6.0
        nt.links.new(coords, noise.inputs["Vector"])
        ramp = _forest_ramp(nt, noise.outputs["Fac"], [(0.3, "#3C6B22"), (0.6, "#6FA236"), (0.85, "#A6CC52")])
        nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
        _forest_bump(nt, bsdf, noise.outputs["Fac"], 0.4)
        mat.diffuse_color = hex_color("#6FA236")
    # Earth: dark loam with pale pebbles (Voronoi cells).
    mat, nt, bsdf = _node_material("MAT_forest_earth", 0.95)
    if nt is not None:
        coords = nt.nodes.new("ShaderNodeTexCoord").outputs["Object"]
        noise = nt.nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = 6.0
        noise.inputs["Detail"].default_value = 5.0
        nt.links.new(coords, noise.inputs["Vector"])
        soil = _forest_ramp(nt, noise.outputs["Fac"], [(0.3, "#3A281D"), (0.7, "#674731")])
        vor = nt.nodes.new("ShaderNodeTexVoronoi")
        vor.inputs["Scale"].default_value = 6.0
        nt.links.new(coords, vor.inputs["Vector"])
        pebble = _forest_ramp(nt, vor.outputs["Distance"], [(0.2, "#FFFFFF"), (0.24, "#000000")])
        pebble.color_ramp.interpolation = "CONSTANT"
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        nt.links.new(pebble.outputs["Color"], mix.inputs["Factor"])
        nt.links.new(soil.outputs["Color"], mix.inputs["A"])
        mix.inputs["B"].default_value = hex_color("#8C8172")
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
        _forest_bump(nt, bsdf, noise.outputs["Fac"], 0.35)
        mat.diffuse_color = hex_color("#674731")
    # Weathered planks: grain along Y (planks lie front to back).
    mat, nt, bsdf = _node_material("MAT_forest_plank", 0.75)
    if nt is not None:
        coords = nt.nodes.new("ShaderNodeTexCoord").outputs["Object"]
        wave = nt.nodes.new("ShaderNodeTexWave")
        wave.wave_type, wave.bands_direction = "BANDS", "X"
        wave.inputs["Scale"].default_value = 5.0
        wave.inputs["Distortion"].default_value = 2.0
        wave.inputs["Detail"].default_value = 2.0
        nt.links.new(coords, wave.inputs["Vector"])
        ramp = _forest_ramp(nt, wave.outputs["Fac"], [(0.2, "#5E4732"), (0.6, "#7E6446"), (1.0, "#9C8160")])
        nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
        _forest_bump(nt, bsdf, wave.outputs["Fac"], 0.25)
        mat.diffuse_color = hex_color("#937A59")
    for i, color in enumerate(("#4E9A33", "#74B83F", "#9CCB4A")):
        mat, nt, bsdf = _node_material(f"MAT_forest_leaf_{i}", 0.55)
        if nt is not None:
            bsdf.inputs["Base Color"].default_value = hex_color(color)
            bsdf.inputs["Subsurface Weight"].default_value = 0.15
            bsdf.inputs["Emission Color"].default_value = hex_color(color)
            bsdf.inputs["Emission Strength"].default_value = 0.08
            mat.diffuse_color = hex_color(color)
    _mech_material("MAT_forest_rope", "#B08F55", roughness=0.9)
    _mech_material("MAT_forest_crack", "#1A120C", roughness=1.0)


def _forest_tile(col, name, body_mat, cap_mat, bevel):
    """1 m solid tile with a [cap_mat] cap on top (inside the top border)."""
    _forest_materials()
    s, d, c = SOLID_TILE, SOLID_TILE_DEPTH, FOREST_CAP
    box(col, f"{name}_body", (s, d, s - c), loc=(0, 0, -c / 2), mat=body_mat, bevel=bevel)
    box(col, f"{name}_cap", (s, d, c + 0.01), loc=(0, 0, s / 2 - (c + 0.01) / 2), mat=cap_mat, bevel=0.008)


def forest_tile_log(col):
    """Forest `wood`: dark furrowed bark with a moss cap."""
    _forest_tile(col, "forest_tile_log", "MAT_forest_bark", "MAT_forest_moss", 0.04)


def forest_tile_earth(col):
    """Forest `stone`: pebbly loam with a grass cap."""
    _forest_tile(col, "forest_tile_earth", "MAT_forest_earth", "MAT_forest_moss", 0.03)


def forest_falling_platform(col):
    """Cracked plank deck on a bark beam, rope-lashed ends (9-sliced, middle tiled).

    Frame 1 is intact; frame 2 is about to give way: planks turned and sunk,
    a dark split along the beam.
    """
    _forest_materials()
    w, h, d = FALLING_PLATFORM_SIZE
    box(col, "falling_platform_beam", (w - 0.04, d - 0.02, h * 0.6), loc=(0, 0, -h * 0.2), mat="MAT_forest_bark",
        bevel=0.03)
    pitch = w / FALLING_PLANKS
    for i in range(FALLING_PLANKS):
        x = -w / 2 + pitch * (i + 0.5)
        p = box(col, f"falling_platform_plank_{i}", (pitch - 0.015, d, h * 0.4), mat="MAT_forest_plank", bevel=0.012)
        turn, drop = FALLING_CRACK[i]
        for frame, angle, z in ((1, FALLING_TILT[i], h * 0.3), (2, turn, h * 0.3 - drop)):
            p.location = (x, 0, z)
            p.rotation_euler = (0, math.radians(angle), 0)
            p.keyframe_insert("location", index=2, frame=frame)
            p.keyframe_insert("rotation_euler", index=1, frame=frame)
    for side, x in (("n", -w / 2 + 0.12), ("p", w / 2 - 0.12)):
        box(col, f"falling_platform_rope_{side}", (0.05, d + 0.02, h + 0.004), loc=(x, 0, 0), mat="MAT_forest_rope",
            bevel=0.015)
    crack = box(col, "falling_platform_split", (w * 0.55, 0.01, 0.025), loc=(0.05, -d / 2 + 0.006, -h * 0.2),
                mat="MAT_forest_crack")
    for frame, sx in ((1, 0.0), (2, 1.0)):
        crack.scale = (sx, 1.0, 1.0)
        crack.keyframe_insert("scale", index=0, frame=frame)


def forest_branch_limb(col):
    """1 m bark limb along +X, thick at the root end (-X), tapering to the tip."""
    _forest_materials()
    bpy.ops.mesh.primitive_cone_add(radius1=BRANCH_LIMB_ROOT_RADIUS, radius2=BRANCH_LIMB_TIP_RADIUS,
                                    depth=BRANCH_LIMB_LENGTH, rotation=(0, math.pi / 2, 0), vertices=32)
    limb = bpy.context.active_object
    limb.name = limb.data.name = "branch_limb"
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    _finish(limb, col, ["MAT_forest_bark"])


def forest_branch_root(col):
    """Bark knot where the limb meets the trunk (the hinge), with a moss cap."""
    _forest_materials()
    knot = sphere(col, "branch_root_knot", 0.15, mat="MAT_forest_bark", segments=32, rings=16)
    knot.scale = (1.0, 0.8, 1.1)
    cap = sphere(col, "branch_root_moss", 0.11, loc=(-0.02, -0.02, 0.1), mat="MAT_forest_moss", segments=24, rings=12)
    cap.scale = (1.0, 0.8, 0.45)
    for i, (x, z, a) in enumerate(((-0.13, -0.06, 200), (0.04, -0.15, 290))):
        bpy.ops.mesh.primitive_cone_add(radius1=0.035, radius2=0.012, depth=0.09, location=(x, 0, z),
                                        rotation=(0, math.radians(90 - a), 0), vertices=12)
        stub = bpy.context.active_object
        stub.name = stub.data.name = f"branch_root_stub_{i}"
        _finish(stub, col, ["MAT_forest_bark"])


def forest_branch_tip(col):
    """Leafy cluster drawn at the limb's tip, face-on (flat in depth)."""
    _forest_materials()
    bpy.ops.mesh.primitive_cone_add(radius1=0.03, radius2=0.01, depth=0.2, location=(0.0, 0, 0),
                                    rotation=(0, math.pi / 2, 0), vertices=12)
    twig = bpy.context.active_object
    twig.name = twig.data.name = "branch_tip_twig"
    _finish(twig, col, ["MAT_forest_bark"])
    for i, (x, z, length, angle, m) in enumerate(BRANCH_LEAVES):
        leaf = sphere(col, f"branch_tip_leaf_{i:02d}", 1.0, loc=(x - 0.13, -0.02 - 0.004 * i, z),
                      mat=f"MAT_forest_leaf_{m}", segments=24, rings=12)
        leaf.scale = (length, 0.012, length * 0.45)
        leaf.rotation_euler = (0, math.radians(-angle), 0)


# --------------------------------------------------------------------------
# World 3 factory kit (WP AO; docs/08 §4 Factory: steel, copper, steam). All
# frames go to the w3_factory atlas. Materials are made here, so
# art/master_scene.blend is not rebuilt. The three solid tiles share the
# common tile's 1 m face and 0.3 m depth. Their courses are laid out so that
# the part a 9-slice repeats (inside the 0.1 m kSolidTileInsets borders) is a
# whole number of bricks, planks or rivets, so no brick is cut at a repeat.
# --------------------------------------------------------------------------

_TILT = math.radians(assets.CAMERA_TILT_DEG)
# World heights on a tile's front face that project onto the 9-slice borders:
# the top border holds the visible top face plus FACTORY_CAP of the front.
FACTORY_BORDER = 0.1
FACTORY_CAP = (FACTORY_BORDER - SOLID_TILE_DEPTH * math.sin(_TILT)) / math.cos(_TILT)
FACTORY_BASE = FACTORY_BORDER / math.cos(_TILT)
FACTORY_MIDDLE = SOLID_TILE - FACTORY_CAP - FACTORY_BASE
FACTORY_BRICK_COURSES = 8  # in the middle; even, so the bond repeats
FACTORY_BRICK = 0.2  # brick pitch: 4 in the 0.8 m middle
# Brick shade per (course, column), a fixed 4 x 4 pattern (no randomness).
FACTORY_BRICK_SHADES = ((0, 1, 0, 2), (1, 0, 2, 1), (0, 2, 1, 0), (2, 0, 1, 1))

CONVEYOR_BELT_PERIOD = 0.25  # cleat pitch; the 1 m strip holds 4
CONVEYOR_ROLLER_RADIUS = 0.2  # kConveyorRollerArtRadius
COG_ROOT_RADIUS = 0.8  # kCogBodyArtRadius
COG_TOOTH = (0.24, 0.24)  # base width, height above the root (kCogToothArtSize)
COG_TOOTH_SINK = 0.06  # how far a tooth reaches in under the rim
PULLEY_WHEEL_RADIUS = 0.3  # kPulleyWheelArtRadius
PULLEY_PLATFORM_SIZE = (2.0, 0.3, 0.6)  # width, height, depth (nominal)


def _factory_materials():
    """Copper, brass, steels, belt rubber, brick, plank and lamp finishes.

    Metals are only half metallic: the master scene has no environment to
    reflect, so a full metal would go black away from the highlights.
    """
    _mech_material("MAT_factory_copper", "#DB8D63", metallic=0.45, roughness=0.34)
    _mech_material("MAT_factory_brass", "#EDC062", metallic=0.45, roughness=0.3)
    _mech_material("MAT_factory_steel", "#8C9AA6", metallic=0.5, roughness=0.38)
    _mech_material("MAT_factory_iron", "#586672", metallic=0.4, roughness=0.5)
    _mech_material("MAT_factory_dark", "#23292F", metallic=0.2, roughness=0.6)
    # No highlights at all on parts that repeat (a highlight in every copy
    # would show the seams) or turn (it would turn with them).
    for name, color in (("belt", "#33353B"), ("panel", "#4A5762"), ("cleat", "#F0B23A")):
        mat = _mech_material(f"MAT_factory_{name}", color, roughness=1.0)
        mat.node_tree.nodes["Principled BSDF"].inputs["Specular IOR Level"].default_value = 0.0
    _mech_material("MAT_factory_mortar", "#8A756C", roughness=0.95)
    for i, color in enumerate(("#A5523C", "#8F4333", "#B9654A")):
        _mech_material(f"MAT_factory_brick_{i}", color, roughness=0.85)
    for i, color in enumerate(("#A9763F", "#93632F", "#BA8850")):
        _mech_material(f"MAT_factory_plank_{i}", color, roughness=0.75)
    _mech_material("MAT_factory_lamp_on", "#FF8A00", emission=0.45, roughness=0.4)
    _mech_material("MAT_factory_lamp_off", "#5E4A2A", roughness=0.5)
    _mech_material("MAT_factory_porcelain", "#E9E4D8", roughness=0.25)
    _mech_material("MAT_factory_spark", "#9FE6FF", emission=2.6, roughness=0.3)


def _rivet(col, name, x, z, y, r=0.024, mat="MAT_factory_brass"):
    dome = sphere(col, name, r, loc=(x, y, z), mat=mat, segments=24, rings=12)
    dome.scale = (1.0, 0.5, 1.0)


def _factory_cap(col, name, mat):
    """The strip along the top of a tile, inside the top 9-slice border."""
    s, d, c = SOLID_TILE, SOLID_TILE_DEPTH, FACTORY_CAP
    box(col, name, (s, d, c), loc=(0, 0, s / 2 - c / 2), mat=mat, bevel=0.006)


def factory_tile_plate(col):
    """Factory `metal`: iron plate, framed panel, brass rivets, copper cap."""
    _factory_materials()
    s, d = SOLID_TILE, SOLID_TILE_DEPTH
    y = -d / 2
    box(col, "factory_plate_body", (s, d - 0.02, s - FACTORY_CAP), loc=(0, 0.01, -FACTORY_CAP / 2),
        mat="MAT_factory_iron")
    # A raised panel in the middle, leaving a seam a metre apart.
    mid_z = -s / 2 + FACTORY_BASE + FACTORY_MIDDLE / 2
    box(col, "factory_plate_panel", (0.78, 0.03, FACTORY_MIDDLE - 0.02), loc=(0, y + 0.01, mid_z),
        mat="MAT_factory_steel", bevel=0.012)
    box(col, "factory_plate_base", (s, 0.03, FACTORY_BASE - 0.01), loc=(0, y + 0.012, -s / 2 + FACTORY_BASE / 2),
        mat="MAT_factory_iron", bevel=0.006)
    half = FACTORY_MIDDLE / 2 - 0.075
    for i, (sx, sz) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        _rivet(col, f"factory_plate_rivet_{i}", sx * 0.33, mid_z + sz * half, y - 0.008)
    for i, z in enumerate((mid_z - 0.22, mid_z + 0.22)):  # side straps
        for sx in (-1, 1):
            _rivet(col, f"factory_plate_side_{i}_{sx}", sx * 0.45, z, y + 0.01, r=0.022, mat="MAT_factory_steel")
    _factory_cap(col, "factory_plate_cap", "MAT_factory_copper")


def factory_tile_brick(col):
    """Factory `stone`: red brick in a running bond under a steel cap."""
    _factory_materials()
    s, d = SOLID_TILE, SOLID_TILE_DEPTH
    box(col, "factory_brick_mortar", (s, d - 0.04, s - FACTORY_CAP), loc=(0, 0.02, -FACTORY_CAP / 2),
        mat="MAT_factory_mortar")
    pitch = FACTORY_MIDDLE / FACTORY_BRICK_COURSES
    gap = 0.014
    courses = [(-s / 2 + FACTORY_BASE + pitch * (j + 0.5), pitch, j) for j in range(FACTORY_BRICK_COURSES)]
    courses.append((-s / 2 + FACTORY_BASE / 2, FACTORY_BASE, -1))
    for z, h, j in courses:
        shift = 0.0 if j % 2 == 0 else FACTORY_BRICK / 2
        for i in range(-3, 4):
            # Clip each brick to the tile face, so tiles meet flush.
            x0 = max(-s / 2, i * FACTORY_BRICK + shift - FACTORY_BRICK / 2)
            x1 = min(s / 2, i * FACTORY_BRICK + shift + FACTORY_BRICK / 2)
            if x1 - x0 < gap * 2:
                continue
            shade = FACTORY_BRICK_SHADES[j % 4][i % 4]
            box(col, f"factory_brick_{j + 1}_{i + 3}", (x1 - x0 - gap, 0.06, h - gap),
                loc=((x0 + x1) / 2, -d / 2 + 0.03, z), mat=f"MAT_factory_brick_{shade}", bevel=0.009)
    _factory_cap(col, "factory_brick_cap", "MAT_factory_steel")


def factory_tile_crate(col):
    """Factory `wood`: freight planks with copper straps and an iron sill."""
    _factory_materials()
    s, d = SOLID_TILE, SOLID_TILE_DEPTH
    y = -d / 2
    box(col, "factory_crate_core", (s, d - 0.04, s - FACTORY_CAP), loc=(0, 0.02, -FACTORY_CAP / 2),
        mat="MAT_factory_dark")
    planks = 4
    pitch = FACTORY_MIDDLE / planks
    for j in range(planks):
        z = -s / 2 + FACTORY_BASE + pitch * (j + 0.5)
        box(col, f"factory_crate_plank_{j}", (s, 0.06, pitch - 0.016), loc=(0, y + 0.03, z),
            mat=f"MAT_factory_plank_{(0, 1, 2, 0)[j]}", bevel=0.01)
        for sx in (-1, 1):
            _rivet(col, f"factory_crate_nail_{j}_{sx}", sx * 0.455, z, y - 0.016, r=0.02)
    box(col, "factory_crate_sill", (s, 0.06, FACTORY_BASE - 0.012), loc=(0, y + 0.03, -s / 2 + FACTORY_BASE / 2),
        mat="MAT_factory_iron", bevel=0.01)
    for sx in (-1, 1):
        box(col, f"factory_crate_strap_{sx}", (0.082, 0.02, FACTORY_MIDDLE), mat="MAT_factory_copper",
            loc=(sx * 0.455, y - 0.004, -s / 2 + FACTORY_BASE + FACTORY_MIDDLE / 2), bevel=0.005)
    _factory_cap(col, "factory_crate_cap", "MAT_factory_iron")


def factory_conveyor_belt(col):
    """1 m of belt edge with bright cleats, periodic every 0.25 m."""
    _factory_materials()
    box(col, "conveyor_belt_band", (1.0, 0.12, 0.07), mat="MAT_factory_belt")
    n = round(1.0 / CONVEYOR_BELT_PERIOD)
    for i in range(n):
        x = -0.5 + CONVEYOR_BELT_PERIOD * (i + 0.5)
        box(col, f"conveyor_belt_cleat_{i}", (0.075, 0.124, 0.072), loc=(x, -0.001, 0), mat="MAT_factory_cleat",
            bevel=0.006)


def factory_conveyor_frame(col):
    """1 m side panel between the belt runs (tiled), iron with copper rails."""
    _factory_materials()
    box(col, "conveyor_frame_panel", (1.0, 0.1, 0.2), mat="MAT_factory_panel")
    for i, z in enumerate((-0.088, 0.088)):
        box(col, f"conveyor_frame_rail_{i}", (1.0, 0.03, 0.024), loc=(0, -0.05, z), mat="MAT_factory_copper")


def factory_conveyor_roller(col):
    """End roller, face-on: belt round the rim, brass wheel with 4 spokes."""
    _factory_materials()
    r = CONVEYOR_ROLLER_RADIUS
    cylinder(col, "conveyor_roller_belt", r, 0.05, mat="MAT_factory_belt")
    torus(col, "conveyor_roller_rim", r * 0.66, r * 0.13, loc=(0, 0, 0.02), mat="MAT_factory_brass")
    cylinder(col, "conveyor_roller_well", r * 0.6, 0.06, mat="MAT_factory_dark")
    for i in range(2):
        spoke = box(col, f"conveyor_roller_spoke_{i}", (r * 1.24, r * 0.2, 0.04), loc=(0, 0, 0.03),
                    mat="MAT_factory_brass", bevel=0.006)
        spoke.rotation_euler = (0, 0, i * math.pi / 2)
    cylinder(col, "conveyor_roller_hub", r * 0.24, 0.1, loc=(0, 0, 0.02), mat="MAT_factory_copper", bevel=0.008)
    _tilt_root(col, "conveyor_roller_tilt")


def factory_conveyor_chevron(col):
    """Direction lamp, a chevron along +X: frame 1 dark, frame 2 lit."""
    _factory_materials()
    arrow = [(-0.075, 0.09), (0.0, 0.09), (0.075, 0.0), (0.0, -0.09), (-0.075, -0.09), (0.0, 0.0)]
    for i, mat in enumerate(("MAT_factory_lamp_off", "MAT_factory_lamp_on")):
        lamp = _prism(col, f"conveyor_chevron_{i}", arrow, 0.03, mat, plane="xy", bevel=0.006)
        for frame in (1, 2):
            lamp.hide_render = frame != i + 1
            lamp.keyframe_insert("hide_render", frame=frame)
    _tilt_root(col, "conveyor_chevron_tilt")


def factory_cog_body(col):
    """Cog wheel without teeth, face-on; its edge is the root circle."""
    _factory_materials()
    r = COG_ROOT_RADIUS
    cylinder(col, "cog_body_plate", r - 0.01, 0.08, mat="MAT_factory_panel", vertices=96)
    # Rim: a flat copper ring (a cylinder with the well sunk into it).
    outer = [(r * math.cos(2 * math.pi * i / 96), r * math.sin(2 * math.pi * i / 96)) for i in range(96)]
    inner = [(u * 0.76, v * 0.76) for u, v in outer]
    _ring(col, "cog_body_rim", outer, inner, 0.16, "MAT_factory_copper")
    for i in range(6):
        a = i * math.pi / 3
        spoke = box(col, f"cog_body_spoke_{i}", (r * 0.62, 0.13, 0.12),
                    loc=(r * 0.47 * math.cos(a), r * 0.47 * math.sin(a), 0.01), mat="MAT_factory_copper", bevel=0.015)
        spoke.rotation_euler = (0, 0, a)
        b = a + math.pi / 6
        dome = sphere(col, f"cog_body_bolt_{i}", 0.035, loc=(r * 0.88 * math.cos(b), r * 0.88 * math.sin(b), 0.08),
                      mat="MAT_factory_brass", segments=24, rings=12)
        dome.scale = (1.0, 1.0, 0.6)
    _tilt_root(col, "cog_body_tilt")


def _ring(col, name, outer, inner, depth, mat, bevel=0.012):
    """Flat ring between two outlines of equal length, facing +Z."""
    n, h = len(outer), depth / 2
    verts = [(u, v, h) for u, v in outer] + [(u, v, h) for u, v in inner]
    verts += [(u, v, -h) for u, v in outer] + [(u, v, -h) for u, v in inner]
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces += [(i, j, n + j, n + i), (2 * n + i, 3 * n + i, 3 * n + j, 2 * n + j),
                  (i, 2 * n + i, 2 * n + j, j), (n + i, n + j, 3 * n + j, 3 * n + i)]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.data.materials.append(bpy.data.materials[mat])
    _bevel(obj, bevel)
    return obj


def factory_cog_hub(col):
    """Brass hub cap with a hex axle, drawn over the turning wheel."""
    _factory_materials()
    cylinder(col, "cog_hub_plate", 0.22, 0.1, mat="MAT_factory_brass", bevel=0.02)
    cylinder(col, "cog_hub_collar", 0.13, 0.16, mat="MAT_factory_iron", bevel=0.015)
    cylinder(col, "cog_hub_axle", 0.075, 0.22, mat="MAT_factory_steel", vertices=6, bevel=0.01)
    _tilt_root(col, "cog_hub_tilt")


def factory_cog_tooth(col):
    """One tooth pointing up; the pivot is on the root circle."""
    _factory_materials()
    w, h = COG_TOOTH
    tooth = _prism(col, "cog_tooth", [(-w / 2, -COG_TOOTH_SINK), (w / 2, -COG_TOOTH_SINK), (w / 2, 0.0),
                                      (w * 0.3, h), (-w * 0.3, h), (-w / 2, 0.0)],
                   0.14, "MAT_factory_brass", plane="xy", bevel=0.014)
    tooth.location = (0, 0, 0)
    _tilt_root(col, "cog_tooth_tilt")


def factory_pulley_platform(col):
    """Hanging tray: steel deck, copper skirt, brass end lugs (9-sliced)."""
    _factory_materials()
    w, h, d = PULLEY_PLATFORM_SIZE
    box(col, "pulley_platform_deck", (w - 0.26, d - 0.004, h * 0.34), loc=(0, 0, h * 0.33), mat="MAT_factory_steel", bevel=0.015)
    box(col, "pulley_platform_skirt", (w - 0.26, d - 0.06, h * 0.66), loc=(0, 0, -h * 0.17), mat="MAT_factory_copper",
        bevel=0.02)
    for sx in (-1, 1):
        box(col, f"pulley_platform_lug_{sx}", (0.14, d + 0.004, h), loc=(sx * (w / 2 - 0.07), 0, 0),
            mat="MAT_factory_brass", bevel=0.02)
        _rivet(col, f"pulley_platform_bolt_{sx}", sx * (w / 2 - 0.07), 0, -d / 2 - 0.006, r=0.035,
               mat="MAT_factory_iron")
    for i in range(4):  # one rivet per 0.4 m of the repeated middle (1.6 m)
        _rivet(col, f"pulley_platform_rivet_{i}", -0.6 + 0.4 * i, -h * 0.17, -d / 2 + 0.026, r=0.026)


def factory_pulley_wheel(col):
    """Grooved sheave, face-on, with 5 spokes so its turning shows."""
    _factory_materials()
    r = PULLEY_WHEEL_RADIUS
    cylinder(col, "pulley_wheel_well", r * 0.9, 0.05, mat="MAT_factory_dark")
    torus(col, "pulley_wheel_groove", r * 0.93, r * 0.07, mat="MAT_factory_iron")
    torus(col, "pulley_wheel_rim", r * 0.76, r * 0.11, loc=(0, 0, 0.02), mat="MAT_factory_copper")
    for i in range(5):
        a = math.pi / 2 + i * 2 * math.pi / 5
        spoke = box(col, f"pulley_wheel_spoke_{i}", (r * 0.62, 0.05, 0.05),
                    loc=(r * 0.42 * math.cos(a), r * 0.42 * math.sin(a), 0.02), mat="MAT_factory_copper", bevel=0.01)
        spoke.rotation_euler = (0, 0, a)
    cylinder(col, "pulley_wheel_hub", r * 0.27, 0.12, mat="MAT_factory_brass", bevel=0.012)
    _tilt_root(col, "pulley_wheel_tilt")


def factory_pulley_mount(col):
    """Fixed iron strap that carries a sheave; the axle is at the origin."""
    _factory_materials()
    _prism(col, "pulley_mount_strap", [(-0.055, -0.07), (0.055, -0.07), (0.075, 0.4), (-0.075, 0.4)], 0.03,
           "MAT_factory_iron", plane="xy", bevel=0.01)
    box(col, "pulley_mount_foot", (0.36, 0.08, 0.1), loc=(0, 0.42, 0), mat="MAT_factory_steel", bevel=0.014)
    for sx in (-1, 1):
        dome = sphere(col, f"pulley_mount_bolt_{sx}", 0.024, loc=(sx * 0.12, 0.42, 0.05), mat="MAT_factory_brass",
                      segments=24, rings=12)
        dome.scale = (1.0, 1.0, 0.6)
    cylinder(col, "pulley_mount_axle", 0.045, 0.08, mat="MAT_factory_brass", vertices=6, bevel=0.008)
    _tilt_root(col, "pulley_mount_tilt")


def factory_pulley_cable(col):
    """1 m of steel cable along X; its twist repeats every 0.125 m."""
    _factory_materials()
    cylinder(col, "pulley_cable_core", 0.021, 1.0, rot=(0, math.pi / 2, 0), mat="MAT_factory_dark", vertices=24)
    n = 8
    for i in range(n):
        x = -0.5 + (i + 0.5) / n
        strand = sphere(col, f"pulley_cable_strand_{i}", 1.0, loc=(x, 0, 0), mat="MAT_factory_steel", segments=24,
                        rings=12)
        strand.scale = (0.062, 0.03, 0.019)
        strand.rotation_euler = (0, math.radians(-16), 0)


def factory_barrier_node(col):
    """Electric barrier emitter facing +X. Frame 1 live, frame 2 off.

    Live: the two prongs are open round a bright orb. Off: they are shut over
    a dark orb, so the two states differ in outline as well as in light.
    """
    _factory_materials()
    box(col, "barrier_node_foot", (0.1, 0.34, 0.12), loc=(-0.17, 0, 0), mat="MAT_factory_iron", bevel=0.015)
    for i, x in enumerate((-0.105, -0.05)):
        cylinder(col, f"barrier_node_insulator_{i}", 0.1 - 0.02 * i, 0.035, loc=(x, 0, 0), rot=(0, math.pi / 2, 0),
                 mat="MAT_factory_porcelain", bevel=0.01)
    cylinder(col, "barrier_node_neck", 0.045, 0.2, loc=(-0.05, 0, 0), rot=(0, math.pi / 2, 0),
             mat="MAT_factory_copper")
    for i, mat in enumerate(("MAT_factory_spark", "MAT_factory_dark")):
        orb = sphere(col, f"barrier_node_orb_{i}", 0.075 if i == 0 else 0.05, loc=(0.06, 0, 0.0), mat=mat,
                     segments=32, rings=16)
        for frame in (1, 2):
            orb.hide_render = frame != i + 1
            orb.keyframe_insert("hide_render", frame=frame)
    for sy in (-1, 1):
        prong = _prism(col, f"barrier_node_prong_{sy}",
                       [(0.0, -0.02), (0.13, 0.0), (0.19, -0.05), (0.2, -0.02), (0.14, 0.04), (0.0, 0.025)],
                       0.08, "MAT_factory_copper", plane="xy", bevel=0.008)
        prong.scale = (1.0, sy, 1.0)
        for frame, turn, off in ((1, 38, 0.06), (2, -4, 0.062)):
            prong.location = (-0.02, sy * off, 0.02)
            prong.rotation_euler = (0, 0, math.radians(sy * turn))
            prong.keyframe_insert("location", frame=frame)
            prong.keyframe_insert("rotation_euler", index=2, frame=frame)
    _tilt_root(col, "barrier_node_tilt")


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
    "lever_base": ("props", lever_base),
    "lever_arm": ("props", lever_arm),
    "lever_handle": ("props", lever_handle),
    "gate": ("props", gate),
    "platform": ("props", platform),
    "button": ("props", button),
    "seesaw_plank": ("props", seesaw_plank),
    "seesaw_pivot": ("props", seesaw_pivot),
    "spring": ("props", spring),
    "spikes": ("props", spikes),
    "saw": ("props", saw),
    "electric_node": ("props", electric_node),
    "water_surface": ("props", water_surface),
    "forest_tile_log": ("w2_forest", forest_tile_log),
    "forest_tile_earth": ("w2_forest", forest_tile_earth),
    "forest_falling_platform": ("w2_forest", forest_falling_platform),
    "forest_branch_limb": ("w2_forest", forest_branch_limb),
    "forest_branch_root": ("w2_forest", forest_branch_root),
    "forest_branch_tip": ("w2_forest", forest_branch_tip),
    "factory_tile_plate": ("w3_factory", factory_tile_plate),
    "factory_tile_brick": ("w3_factory", factory_tile_brick),
    "factory_tile_crate": ("w3_factory", factory_tile_crate),
    "factory_conveyor_belt": ("w3_factory", factory_conveyor_belt),
    "factory_conveyor_frame": ("w3_factory", factory_conveyor_frame),
    "factory_conveyor_roller": ("w3_factory", factory_conveyor_roller),
    "factory_conveyor_chevron": ("w3_factory", factory_conveyor_chevron),
    "factory_cog_body": ("w3_factory", factory_cog_body),
    "factory_cog_hub": ("w3_factory", factory_cog_hub),
    "factory_cog_tooth": ("w3_factory", factory_cog_tooth),
    "factory_pulley_platform": ("w3_factory", factory_pulley_platform),
    "factory_pulley_wheel": ("w3_factory", factory_pulley_wheel),
    "factory_pulley_mount": ("w3_factory", factory_pulley_mount),
    "factory_pulley_cable": ("w3_factory", factory_pulley_cable),
    "factory_barrier_node": ("w3_factory", factory_barrier_node),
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
