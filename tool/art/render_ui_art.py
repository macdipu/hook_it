"""Renders the menu key art and the object icons from the exported models.

    blender -b --factory-startup --python tool/art/render_ui_art.py -- [icons [name...]|home]

Needs ``assets/models/*.glb`` (export_glb.py) and the workshop backdrop.
Writes ``assets/images/ui/home.jpg`` and ``assets/images/ui/<model>.png``.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODELS = os.path.join(ROOT, "assets", "models")
OUT = os.path.join(ROOT, "assets", "images", "ui")
ICONS = ["iron_ball", "rubber_ball", "wood_box", "balloon", "boom_barrel", "ice_block",
         "target_basket", "target_pad", "target_pipe", "gear_cog", "hookie", "hook",
         "launcher_turret",
         "hat_party", "hat_hard", "hat_wizard", "hat_top", "hat_crown"]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.62, 0.8, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.55
    s.render.engine = "CYCLES"
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        prefs.compute_device_type = "METAL"
        prefs.get_devices()
        for d in prefs.devices:
            d.use = d.type == "METAL"
        s.cycles.device = "GPU"
    except TypeError:
        s.cycles.device = "CPU"
    s.cycles.samples = 48
    s.cycles.use_denoising = True
    s.view_settings.view_transform = "Standard"
    return s


def load(name, at=(0, 0, 0), scale=1.0, rot=(0, 0, 0), rough=0.45, metal=0.0):
    """Imports a model under an empty; Blender axes: x right, z up, -y front."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb"))
    root = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(root)
    for o in set(bpy.data.objects) - before - {root}:
        if o.parent is None:
            o.parent = root
        if o.type == "MESH":
            for m in o.data.materials:
                p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
                for key, v in (("Roughness", rough), ("Metallic", metal)):
                    for link in list(p.inputs[key].links):
                        m.node_tree.links.remove(link)
                    p.inputs[key].default_value = v
    root.location, root.scale, root.rotation_euler = at, (scale,) * 3, rot
    return root


def light(loc, energy, colour, size, target=(0, 0, 0)):
    d = bpy.data.lights.new("l", "AREA")
    d.energy, d.color, d.size = energy, colour, size
    o = bpy.data.objects.new("l", d)
    o.location = loc
    o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)


def camera(loc, target, fov):
    c = bpy.data.cameras.new("c")
    c.sensor_fit = "VERTICAL"
    c.angle = math.radians(fov)
    o = bpy.data.objects.new("c", c)
    o.location = loc
    o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
    bpy.context.scene.camera = o


def bounds():
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in bpy.data.objects if o.type == "MESH" for c in o.bound_box]
    lo = Vector(min(p[i] for p in pts) for i in range(3))
    hi = Vector(max(p[i] for p in pts) for i in range(3))
    return lo, hi


def icons(only=None):
    for name in ICONS:
        if only and name not in only:
            continue
        s = reset()
        spin = {"gear_cog": 0.35, "hookie": 0.25, "hook": 0.4}.get(name, 0.5)
        root = load(name, rot=(0, 0, spin), metal=0.35 if name in ("gear_cog", "hook") else 0.0)
        if name == "hook":
            root.rotation_euler = (0, -math.pi / 2, 0.5)
        if name.startswith("hat_"):
            # Outfits are shown on Hookie.
            root.rotation_euler = (0, 0, 0.25)
            load("hookie", rot=(0, 0, 0.25))
        if name == "launcher_turret":
            load("launcher_base", rot=(0, 0, spin))
        lo, hi = bounds()
        c = (lo + hi) / 2
        r = (hi - lo).length / 2
        d = r / math.sin(math.radians(12)) * 0.92
        eye = c + Vector((0, -math.cos(0.42), math.sin(0.42))) * d
        camera(eye, c, 24)
        light(c + Vector((-2, -2.5, 3)) * r * 2, 520 * r * r, (1, 0.93, 0.82), 2 * r, c)
        light(c + Vector((2.5, -1.5, 0.5)) * r * 2, 150 * r * r, (0.7, 0.85, 1), 3 * r, c)
        s.render.film_transparent = True
        s.render.resolution_x = s.render.resolution_y = 192
        s.render.image_settings.file_format = "PNG"
        s.render.image_settings.color_mode = "RGBA"
        s.render.filepath = os.path.join(OUT, name + ".png")
        bpy.ops.render.render(write_still=True)
        print("##ICON", name)


def rope(points, r=0.05):
    curve = bpy.data.curves.new("rope", "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = r
    sp = curve.splines.new("NURBS")
    sp.points.add(len(points) - 1)
    for p, q in zip(sp.points, points):
        p.co = (*q, 1)
    sp.use_endpoint_u = True
    m = bpy.data.materials.new("rope")
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.78, 0.5, 0.2, 1)
    o = bpy.data.objects.new("rope", curve)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)


def home():
    s = reset()
    # The room, as a glowing picture out of focus.
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 5, 0.4), rotation=(math.pi / 2, 0, 0))
    wall = bpy.context.active_object
    wall.scale = (12.5, 25, 1)
    m = bpy.data.materials.new("wall")
    m.use_nodes = True
    nt = m.node_tree
    img = nt.nodes.new("ShaderNodeTexImage")
    img.image = bpy.data.images.load(os.path.join(MODELS, "backdrops", "workshop.jpg"))
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[1].default_value = 1.15
    nt.links.new(img.outputs[0], em.inputs[0])
    nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])
    wall.data.materials.append(m)
    # A workbench of planks.
    wood = bpy.data.materials.new("bench")
    wood.use_nodes = True
    n = wood.node_tree
    tx = n.nodes.new("ShaderNodeTexNoise")
    tx.inputs["Scale"].default_value = 2
    tx.inputs["Detail"].default_value = 8
    mp = n.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (0.35, 6, 6)
    co = n.nodes.new("ShaderNodeTexCoord")
    ramp = n.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.16, 0.065, 0.025, 1)
    ramp.color_ramp.elements[1].color = (0.42, 0.19, 0.075, 1)
    ramp.color_ramp.elements[0].position = 0.3
    ramp.color_ramp.elements[1].position = 0.72
    n.links.new(co.outputs["Object"], mp.inputs[0])
    n.links.new(mp.outputs[0], tx.inputs[0])
    n.links.new(tx.outputs["Fac"], ramp.inputs[0])
    n.links.new(ramp.outputs[0], n.nodes["Principled BSDF"].inputs["Base Color"])
    n.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.5
    for i in range(7):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 1.8 - i * 0.92, -1.35))
        o = bpy.context.active_object
        o.scale = (14, 0.89, 0.3)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        o.data.materials.append(wood)
        b = o.modifiers.new("b", "BEVEL")
        b.width = 0.04
        b.segments = 3

    floor = -1.2

    def stand(name, x, y, scale, rot=0.0, **kw):
        root = load(name, (x, y, 0), scale, (0, 0, rot), **kw)
        bpy.context.view_layer.update()
        low = min((o.matrix_world @ Vector(c)).z for o in root.children_recursive if o.type == "MESH" for c in o.bound_box)
        root.location.z += floor - low
        return root

    stand("hookie", -0.35, -0.7, 3.5, 0.22, rough=0.32)
    stand("wood_box", 1.75, 0.35, 1.7, 0.4)
    stand("iron_ball", 1.45, -1.7, 1.15, 0.2, rough=0.25, metal=0.6)
    stand("boom_barrel", -2.05, 0.6, 1.75, 0.3)
    g = load("gear_cog", (-1.85, -1.55, floor + 0.42), 1.35, (0.25, 0, 0.5), rough=0.25, metal=0.75)
    g.rotation_euler.x = -0.25
    # The rope with the hook, coming in from above right.
    load("hook", (1.55, -0.3, 2.35), 2.3, (0, math.pi / 2, 0.6), rough=0.25, metal=0.7)
    rope([(3.4, 0.2, 7.5), (2.6, 0, 5.6), (1.75, -0.3, 4.1), (1.55, -0.3, 3.0), (1.55, -0.3, 2.35)], 0.075)
    load("balloon", (-2.0, 1.3, 2.7), 1.5, (0.1, 0.15, 0), rough=0.2)
    light((-4.5, -6, 6.5), 1150, (1, 0.8, 0.55), 3, (0, 0, 0.3))
    light((5, -4, 2), 260, (0.5, 0.75, 1), 4, (0, 0, 0.3))
    light((0.5, 4, 5), 700, (1, 0.72, 0.4), 3, (0, 0, 0.8))
    camera((0, -14.5, 2.0), (0, 0, 0.55), 37)
    cam = s.camera.data
    cam.dof.use_dof = True
    cam.dof.focus_distance = 13.8
    cam.dof.aperture_fstop = 0.35
    s.render.resolution_x, s.render.resolution_y = 1080, 2160
    s.render.image_settings.file_format = "JPEG"
    s.render.image_settings.quality = 88
    s.render.filepath = os.path.join(OUT, "home.jpg")
    bpy.ops.render.render(write_still=True)
    print("##HOME")


os.makedirs(OUT, exist_ok=True)
what = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if not what or "icons" in what:
    icons(set(what) & set(ICONS))
if not what or "home" in what:
    home()
