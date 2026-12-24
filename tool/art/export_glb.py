"""Exports the Blender models as GLB files for the real-time 3D scene
(ADR-0022, docs/14-art-pipeline.md §9).

    blender -b --factory-startup --python tool/art/export_glb.py -- [--only a,b] [--shard i/n]

Every model becomes ``assets/models/<name>.glb``: one mesh, one material and
one embedded texture. The procedural materials are baked, because glTF cannot
hold them. The texture is an atlas of two squares side by side:

    left   base colour x ambient occlusion (sRGB)
    right  R metallic, G roughness, B emission (linear)

Level tiles become ``assets/models/tiles/<name>.png`` in the same layout; the
game maps them on geometry it builds from the level file.
"""

import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "models")
TILES = os.path.join(OUT, "tiles")

# name -> (blend file, bake size, faces the camera with its +Z side)
MODELS = {
    "iron_ball": ("payloads/iron_ball", 256, False),
    "rubber_ball": ("payloads/rubber_ball", 256, False),
    "wood_box": ("payloads/wood_box", 256, False),
    "balloon": ("payloads/balloon", 256, False),
    "boom_barrel": ("payloads/boom_barrel", 256, False),
    "ice_block": ("payloads/ice_block", 256, False),
    "anchor_ring": ("props/anchor_ring", 256, True),
    "button": ("props/button", 128, False),
    "electric_node": ("props/electric_node", 128, True),
    "gate": ("props/gate", 256, False),
    "gear_cog": ("props/gear_cog", 256, True),
    "launcher_base": ("props/launcher_base", 256, True),
    "launcher_turret": ("props/launcher_turret", 256, None),
    "lever_arm": ("props/lever_arm", 128, False),
    "lever_base": ("props/lever_base", 128, True),
    "lever_handle": ("props/lever_handle", 128, False),
    "platform": ("props/platform", 256, False),
    "saw": ("props/saw", 256, True),
    "seesaw_pivot": ("props/seesaw_pivot", 128, False),
    "seesaw_plank": ("props/seesaw_plank", 256, False),
    "spring": ("props/spring", 256, False),
    "target_basket": ("props/target_basket", 512, False),
    "target_pad": ("props/target_pad", 256, False),
    "target_pipe": ("props/target_pipe", 256, False),
    "branch_limb": ("w2_forest/forest_branch_limb", 256, False),
    "falling_platform": ("w2_forest/forest_falling_platform", 256, False),
    "cog_body": ("w3_factory/factory_cog_body", 256, True),
    "cog_hub": ("w3_factory/factory_cog_hub", 128, True),
    "cog_tooth": ("w3_factory/factory_cog_tooth", 128, True),
    "conveyor_frame": ("w3_factory/factory_conveyor_frame", 128, False),
    "conveyor_belt": ("w3_factory/factory_conveyor_belt", 128, False),
    "conveyor_roller": ("w3_factory/factory_conveyor_roller", 128, True),
    "pulley_platform": ("w3_factory/factory_pulley_platform", 256, False),
    "pulley_wheel": ("w3_factory/factory_pulley_wheel", 256, True),
    "hookie": ("hookie/hookie_spike", 512, False),
    # Built here, no .blend file.
    "hook": (None, 128, False),
    # Hookie's outfits, in Hookie's own frame (shop, docs/09 §3).
    "hat_party": (None, 256, False),
    "hat_hard": (None, 256, False),
    "hat_wizard": (None, 256, False),
    "hat_top": (None, 256, False),
    "hat_crown": (None, 256, False),
}

TILE_MODELS = {
    "wood": "props/tile_wood",
    "metal": "props/tile_metal",
    "stone": "props/tile_stone",
    "rubber": "props/tile_rubber",
    "ice": "props/tile_ice",
    "forest_log": "w2_forest/forest_tile_log",
    "forest_earth": "w2_forest/forest_tile_earth",
    "factory_plate": "w3_factory/factory_tile_plate",
    "factory_brick": "w3_factory/factory_tile_brick",
    "factory_crate": "w3_factory/factory_tile_crate",
}

TILE_SIZE = 256
MAX_TRIS = 1800


def activate(objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]


def open_model(rel):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(ROOT, "art", rel + ".blend"))
    scene = bpy.context.scene
    objs = []
    for o in list(bpy.data.objects):
        if o.type in {"MESH", "CURVE", "SURFACE", "META", "FONT"}:
            if o.name not in scene.collection.all_objects:
                scene.collection.objects.link(o)
            o.hide_set(False)
            o.hide_viewport = o.hide_render = o.hide_select = False
            objs.append(o)
    # Linked collections from the master scene can be excluded; relink.
    for layer in bpy.context.view_layer.layer_collection.children:
        layer.exclude = False
        layer.hide_viewport = False
    bpy.context.view_layer.update()
    return scene, objs


def flatten(objs, keep_pose):
    """Applies modifiers; drops the tilt parents the sprite renders use."""
    dg = bpy.context.evaluated_depsgraph_get()
    done = []
    for o in objs:
        world = o.matrix_world.copy() if keep_pose else o.matrix_basis.copy()
        mesh = bpy.data.meshes.new_from_object(
            o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg
        )
        n = bpy.data.objects.new(o.name + "_x", mesh)
        n.matrix_world = world
        bpy.context.scene.collection.objects.link(n)
        if len(mesh.polygons):
            done.append(n)
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    for o in list(bpy.data.objects):
        if o.type != "MESH":
            bpy.data.objects.remove(o, do_unlink=True)
    bpy.context.view_layer.update()
    return done


def budget(objs):
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
    if tris <= MAX_TRIS:
        return
    for o in objs:
        n = sum(len(p.vertices) - 2 for p in o.data.polygons)
        if n < 80:
            continue
        m = o.modifiers.new("lod", "DECIMATE")
        m.ratio = MAX_TRIS / tris
        activate([o])
        bpy.ops.object.modifier_apply(modifier="lod")


def principled(mat):
    if not mat or not mat.use_nodes:
        return None
    for n in mat.node_tree.nodes:
        if n.type == "BSDF_PRINCIPLED":
            return n
    return None


def scalar(node, names, default=0.0):
    for name in names:
        s = node.inputs.get(name) if node else None
        if s is not None:
            v = s.default_value
            return float(v) if not hasattr(v, "__len__") else float(max(v[:3]))
    return default


def set_target(mats, image):
    for m in mats:
        m.use_nodes = True
        nodes = m.node_tree.nodes
        n = nodes.get("BAKE") or nodes.new("ShaderNodeTexImage")
        n.name = "BAKE"
        n.image = image
        for other in nodes:
            other.select = False
        n.select = True
        nodes.active = n


def materials(objs):
    fallback = bpy.data.materials.new("fallback")
    fallback.use_nodes = True
    mats = []
    for o in objs:
        if not o.data.materials:
            o.data.materials.append(fallback)
        for i, slot in enumerate(o.data.materials):
            if slot is None:
                o.data.materials[i] = fallback
        mats += [m for m in o.data.materials]
    return list(dict.fromkeys(mats))


def bake_pixels(size, mats, kind, **kw):
    image = bpy.data.images.new("bake_" + kind, size, size, alpha=False, float_buffer=True)
    set_target(mats, image)
    bpy.ops.object.bake(type=kind, margin=6, use_clear=True, **kw)
    px = np.empty(size * size * 4, dtype=np.float32)
    image.pixels.foreach_get(px)
    return px.reshape(size, size, 4)[..., :3].copy()


def bake_all(size, mats, targets=None, **kw):
    """Colour x AO (sRGB) next to metallic/roughness/emission."""
    targets = targets or mats
    info = {}
    for m in mats:
        p = principled(m)
        glow = scalar(p, ["Emission Strength"])
        colour = p.inputs.get("Emission Color") if p else None
        lit = max(colour.default_value[:3]) if colour else 0.0
        info[m.name] = (
            scalar(p, ["Metallic"]),
            scalar(p, ["Roughness"], 0.5),
            min(1.0, glow * lit),
        )
        if not p:
            continue
        # A metal or a glass has no diffuse colour to bake.
        for name, value in (("Metallic", 0.0), ("Transmission Weight", 0.0),
                            ("Alpha", 1.0), ("Emission Strength", 0.0),
                            ("Subsurface Weight", 0.0), ("Coat Weight", 0.0)):
            s = p.inputs.get(name)
            if s is None:
                continue
            for link in list(s.links):
                m.node_tree.links.remove(link)
            s.default_value = value
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.use_denoising = False
    scene.cycles.samples = 4
    colour = bake_pixels(size, targets, "DIFFUSE", pass_filter={"COLOR"}, **kw)
    scene.cycles.samples = 48
    ao = bake_pixels(size, targets, "AO", **kw)
    # The masks go through emission so that they land in the same UVs.
    for m in mats:
        nt = m.node_tree
        out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
        e = nt.nodes.new("ShaderNodeEmission")
        e.inputs["Color"].default_value = (*info[m.name], 1.0)
        nt.links.new(e.outputs[0], out.inputs["Surface"])
    scene.cycles.samples = 1
    masks = bake_pixels(size, targets, "EMIT", **kw)
    colour = np.clip(colour, 0, 1)
    ao = 0.35 + 0.65 * np.clip(ao, 0, 1)
    glow = masks[..., 2:3]
    lit = colour * (ao + (1 - ao) * glow)
    srgb = np.where(lit <= 0.0031308, lit * 12.92, 1.055 * np.power(np.maximum(lit, 1e-6), 1 / 2.4) - 0.055)
    return np.concatenate([srgb, np.clip(masks, 0, 1)], axis=1)


def to_image(pixels, name):
    h, w, _ = pixels.shape
    image = bpy.data.images.new(name, w, h, alpha=False)
    image.colorspace_settings.name = "Non-Color"
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[..., :3] = pixels
    image.pixels.foreach_set(rgba.ravel())
    image.update()
    image.pack()
    return image


def simple_material(name, colour, metal, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = principled(m)
    p.inputs["Base Color"].default_value = (*colour, 1)
    p.inputs["Metallic"].default_value = metal
    p.inputs["Roughness"].default_value = rough
    return m


def build_hook():
    """The grappling hook: it points along +X, tied at the origin."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    steel = simple_material("hook_steel", (0.42, 0.47, 0.55), 0.9, 0.3)
    brass = simple_material("hook_brass", (0.83, 0.55, 0.16), 0.9, 0.35)
    objs = []

    def keep(m):
        o = bpy.context.active_object
        o.data.materials.append(m)
        bpy.ops.object.shade_smooth()
        objs.append(o)
        return o

    bpy.ops.mesh.primitive_torus_add(major_radius=0.07, minor_radius=0.025, major_segments=20, minor_segments=8, rotation=(np.pi / 2, 0, 0))
    keep(brass)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.045, depth=0.2, vertices=14, location=(0.16, 0, 0), rotation=(0, np.pi / 2, 0))
    keep(steel)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.075, segments=16, ring_count=10, location=(0.27, 0, 0))
    keep(brass)
    for k in range(3):
        a = np.pi / 2 + k * 2 * np.pi / 3
        curve = bpy.data.curves.new("prong", "CURVE")
        curve.dimensions = "3D"
        curve.bevel_depth = 0.034
        curve.bevel_resolution = 2
        sp = curve.splines.new("POLY")
        pts = [(0.27, 0.0), (0.37, 0.10), (0.36, 0.19), (0.27, 0.235), (0.17, 0.22)]
        sp.points.add(len(pts) - 1)
        for i, (x, r) in enumerate(pts):
            sp.points[i].co = (x, r * np.cos(a), r * np.sin(a), 1)
            sp.points[i].radius = 1.0 - 0.17 * i
        curve.use_fill_caps = True
        o = bpy.data.objects.new("prong", curve)
        o.data.materials.append(steel)
        bpy.context.scene.collection.objects.link(o)
        objs.append(o)
    bpy.context.view_layer.update()
    return bpy.context.scene, objs


def cut_below(obj, z):
    """Removes the part of [obj] under height [z]."""
    bpy.context.view_layer.update()
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    low = [v for v in bm.verts if (obj.matrix_world @ v.co).z < z]
    bmesh.ops.delete(bm, geom=low, context="VERTS")
    bm.to_mesh(obj.data)
    bm.free()


def build_hat(name):
    """A hat for Hookie, whose head is a 0.28 m ball round the origin."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ops = bpy.ops.mesh
    objs = []

    def keep(colour, metal=0.0, rough=0.55, smooth=True):
        o = bpy.context.active_object
        o.data.materials.append(simple_material(f"hat{len(objs)}", colour, metal, rough))
        if smooth:
            bpy.ops.object.shade_smooth()
        objs.append(o)
        return o

    def ring(z, r, thick, colour, **kw):
        ops.primitive_torus_add(major_radius=r, minor_radius=thick, major_segments=28, minor_segments=8, location=(0, 0, z))
        return keep(colour, **kw)

    def cone(z, r1, r2, h, colour, **kw):
        ops.primitive_cone_add(radius1=r1, radius2=r2, depth=h, vertices=28, location=(0, 0, z + h / 2))
        return keep(colour, **kw)

    def ball(at, r, colour, **kw):
        ops.primitive_uv_sphere_add(radius=r, segments=14, ring_count=8, location=at)
        return keep(colour, **kw)

    if name == "hat_party":
        stripes = [(0.95, 0.12, 0.3), (1.0, 0.75, 0.1)]
        for i in range(6):
            a, b = 0.17 * (1 - i / 6), 0.17 * (1 - (i + 1) / 6)
            cone(0.19 + i * 0.062, a, max(b, 0.004), 0.062, stripes[i % 2])
        ball((0, 0, 0.58), 0.05, (0.15, 0.75, 0.95))
    elif name == "hat_hard":
        ops.primitive_uv_sphere_add(radius=0.295, segments=28, ring_count=16, location=(0, 0, 0.05))
        dome = keep((1.0, 0.6, 0.03), rough=0.35)
        dome.scale = (1, 1, 0.98)
        cut_below(dome, 0.125)
        ring(0.13, 0.295, 0.026, (1.0, 0.55, 0.02), rough=0.35)
        for x in (-0.07, 0, 0.07):
            ops.primitive_torus_add(major_radius=0.29, minor_radius=0.016, major_segments=32, minor_segments=6,
                                    location=(x, 0, 0.055), rotation=(0, np.pi / 2, 0))
            cut_below(keep((1.0, 0.68, 0.1), rough=0.35), 0.13)
        ball((0, -0.27, 0.23), 0.05, (0.85, 0.95, 1.0), rough=0.15)
    elif name == "hat_wizard":
        purple = (0.17, 0.08, 0.5)
        cone(0.17, 0.36, 0.3, 0.03, purple)
        levels = [(0.19, 0.2, 0.0), (0.33, 0.13, 0.012), (0.46, 0.075, 0.035), (0.56, 0.035, 0.08), (0.6, 0.006, 0.14)]
        for (z, r, x), (z2, r2, x2) in zip(levels, levels[1:]):
            ops.primitive_cone_add(radius1=r, radius2=r2, depth=z2 - z, vertices=24, location=((x + x2) / 2, 0, (z + z2) / 2))
            o = keep(purple)
            # Lean each piece so the tip flops over.
            for v in o.data.vertices:
                v.co.x += (x2 - x) * (v.co.z / (z2 - z))
        ring(0.215, 0.195, 0.022, (1.0, 0.7, 0.12), metal=0.6, rough=0.3)
        for a, z, r in ((-1.9, 0.29, 0.17), (-1.25, 0.36, 0.125), (-1.6, 0.44, 0.09)):
            ball((r * np.cos(a), r * np.sin(a), z), 0.024, (1.0, 0.85, 0.3), metal=0.4, rough=0.3)
    elif name == "hat_top":
        black = (0.035, 0.035, 0.05)
        cone(0.185, 0.31, 0.31, 0.025, black, rough=0.35)
        cone(0.2, 0.185, 0.215, 0.33, black, rough=0.35)
        cone(0.215, 0.193, 0.2, 0.07, (0.75, 0.06, 0.1), rough=0.5)
    elif name == "hat_crown":
        gold = (1.0, 0.6, 0.08)
        cone(0.19, 0.2, 0.225, 0.1, gold, metal=0.85, rough=0.25)
        ring(0.195, 0.2, 0.02, gold, metal=0.85, rough=0.25)
        for k in range(6):
            a = k * np.pi / 3 - np.pi / 2
            x, y = 0.205 * np.cos(a), 0.205 * np.sin(a)
            ops.primitive_cone_add(radius1=0.075, radius2=0.008, depth=0.14, vertices=10, location=(x, y, 0.345))
            keep(gold, metal=0.85, rough=0.25)
            ball((x * 1.02, y * 1.02, 0.42), 0.026, (0.9, 0.08, 0.15) if k % 2 == 0 else (0.1, 0.45, 0.95), rough=0.12)
        ball((0, 0, 0.27), 0.17, (0.55, 0.03, 0.12), rough=0.9)
    bpy.context.view_layer.update()
    return bpy.context.scene, objs


def export_model(name):
    rel, size, flat = MODELS[name]
    if name.startswith("hat_"):
        scene, objs = build_hat(name)
    else:
        scene, objs = build_hook() if rel is None else open_model(rel)
    if name == "hookie":
        # Without the drooping lids the mascot looks wide awake, not cross.
        objs = [o for o in objs if "_lid_" not in o.name]
    objs = flatten(objs, keep_pose=name == "hookie")
    budget(objs)
    if name.startswith("hat_"):
        # Plain colours: joined first, so no two parts share texture space.
        activate(objs)
        bpy.ops.object.join()
        objs = [bpy.context.view_layer.objects.active]
        objs[0].data.transform(objs[0].matrix_world)
        objs[0].matrix_world = Matrix.Identity(4)
    mats = materials(objs)
    # One UV atlas over every part, baked before joining so that object
    # coordinates in the procedural materials stay right.
    for o in objs:
        while o.data.uv_layers:
            o.data.uv_layers.remove(o.data.uv_layers[0])
        o.data.uv_layers.new(name="UVMap")
    activate(objs)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.012)
    bpy.ops.object.mode_set(mode="OBJECT")
    # Pack the islands of all parts together.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(margin=0.012)
    bpy.ops.object.mode_set(mode="OBJECT")
    pixels = bake_all(size, mats)
    image = to_image(pixels, name)

    activate(objs)
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.data.transform(obj.matrix_world)
    obj.matrix_world = Matrix.Identity(4)
    if flat:
        # +Z faces the player: turn it to -Y, Blender's front.
        obj.data.transform(Matrix.Rotation(np.pi / 2, 4, "X"))
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    p = principled(mat)
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    mat.node_tree.links.new(tex.outputs["Color"], p.inputs["Base Color"])
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.material_index = 0
    obj.name = obj.data.name = name
    # The colour half of the atlas is the left square.
    uv = obj.data.uv_layers.active.data
    for loop in uv:
        loop.uv.x *= 0.5
    activate([obj])
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=os.path.join(OUT, name + ".glb"),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_animations=False,
        export_skins=False,
        export_image_format="AUTO",
        export_tangents=False,
    )
    tris = sum(len(q.vertices) - 2 for q in obj.data.polygons)
    dims = [round(d, 2) for d in obj.dimensions]
    print(f"##GLB {name} tris={tris} dims={dims}")


def export_tile(name):
    scene, objs = open_model(TILE_MODELS[name])
    objs = flatten(objs, keep_pose=False)
    mats = materials(objs)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, -0.3, 0), rotation=(np.pi / 2, 0, 0))
    plane = bpy.context.active_object
    # Tiles with a cap are a little under 1 m tall.
    plane.scale = (0.985, 0.965, 1)
    target = bpy.data.materials.new("target")
    target.use_nodes = True
    plane.data.materials.append(target)
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    plane.select_set(True)
    bpy.context.view_layer.objects.active = plane
    pixels = bake_all(
        TILE_SIZE, mats, targets=[target],
        use_selected_to_active=True, cage_extrusion=0.02, max_ray_distance=0.8,
    )
    image = to_image(pixels, "tile_" + name)
    os.makedirs(TILES, exist_ok=True)
    image.filepath_raw = os.path.join(TILES, name + ".png")
    image.file_format = "PNG"
    image.save()
    print(f"##TILE {name}")


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    jobs = [("m", n) for n in MODELS] + [("t", n) for n in TILE_MODELS]
    if "--only" in argv:
        only = set(argv[argv.index("--only") + 1].split(","))
        jobs = [j for j in jobs if j[1] in only]
    if "--shard" in argv:
        i, n = map(int, argv[argv.index("--shard") + 1].split("/"))
        jobs = jobs[i::n]
    for kind, name in jobs:
        (export_model if kind == "m" else export_tile)(name)


main()
