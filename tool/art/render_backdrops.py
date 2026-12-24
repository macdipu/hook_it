"""Renders the room behind each world's levels for the 3D scene (ADR-0022).

    blender -b --factory-startup --python tool/art/render_backdrops.py -- [workshop|forest|factory ...] [--draft]

Writes ``assets/models/backdrops/<theme>.jpg``: 15 x 30 metres, 1:2. The
layout is fixed by a seed, so a re-render gives the same picture. Contrast is
kept low in the middle, where the puzzle is.
"""

import math
import os
import random
import sys

import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "models", "backdrops")
W, H = 15.0, 30.0


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04 else x / 12.92 for x in c) + (1.0,)


def mat(name, colour, rough=0.7, metal=0.0, glow=0.0, noise=0.0, scale=(1, 1, 1)):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value = lin(colour)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if glow:
        p.inputs["Emission Color"].default_value = lin(colour)
        p.inputs["Emission Strength"].default_value = glow
    if noise:
        co = nt.nodes.new("ShaderNodeTexCoord")
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = scale
        tx = nt.nodes.new("ShaderNodeTexNoise")
        tx.inputs["Scale"].default_value = 2.0
        tx.inputs["Detail"].default_value = 6
        mx = nt.nodes.new("ShaderNodeMixRGB")
        mx.blend_type = "MULTIPLY"
        mx.inputs["Color1"].default_value = lin(colour)
        ramp = nt.nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].position = 0.35
        ramp.color_ramp.elements[1].position = 0.7
        ramp.color_ramp.elements[0].color = (1 - noise,) * 3 + (1,)
        mx.inputs["Fac"].default_value = 1
        nt.links.new(co.outputs["Object"], mp.inputs[0])
        nt.links.new(mp.outputs[0], tx.inputs[0])
        nt.links.new(tx.outputs["Fac"], ramp.inputs[0])
        nt.links.new(ramp.outputs[0], mx.inputs["Color2"])
        nt.links.new(mx.outputs[0], p.inputs["Base Color"])
    return m


def finish(o, m, bevel=0.0):
    o.data.materials.append(m)
    if bevel:
        b = o.modifiers.new("b", "BEVEL")
        b.width = bevel
        b.segments = 2
    return o


# Picture axes: x right, z up, y away from the camera.
def box(x, y, z, sx, sy, sz, m, bevel=0.03, rot=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z), rotation=(0, rot, 0))
    o = bpy.context.active_object
    o.scale = (sx, sy, sz)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, m, bevel)


def cyl(x, y, z, r, d, m, axis="z", bevel=0.02, verts=32):
    rot = {"z": (0, 0, 0), "x": (0, math.pi / 2, 0), "y": (math.pi / 2, 0, 0)}[axis]
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=d, vertices=verts, location=(x, y, z), rotation=rot)
    o = bpy.context.active_object
    for p in o.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    return finish(o, m, bevel)


def ball(x, y, z, r, m, squash=1.0, sub=3):
    bpy.ops.mesh.primitive_ico_sphere_add(radius=r, subdivisions=sub, location=(x, y, z))
    o = bpy.context.active_object
    o.scale.z = squash
    bpy.ops.object.shade_smooth()
    return finish(o, m)


def torus(x, y, z, r, t, m):
    bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=t, location=(x, y, z), rotation=(math.pi / 2, 0, 0))
    bpy.ops.object.shade_smooth()
    return finish(bpy.context.active_object, m)


def light(kind, loc, energy, colour, size=1.0, rot=(0, 0, 0)):
    d = bpy.data.lights.new("l", kind)
    d.energy = energy
    d.color = lin(colour)[:3]
    if kind == "AREA":
        d.size = size
    elif kind == "SUN":
        d.angle = 0.15
    else:
        d.shadow_soft_size = size
    o = bpy.data.objects.new("l", d)
    o.location = loc
    o.rotation_euler = rot
    bpy.context.scene.collection.objects.link(o)


def gear(x, y, z, r, teeth, m, hub, phase=0.0):
    cyl(x, y, z, r * 0.84, 0.18, m, "y")
    for i in range(teeth):
        a = phase + i / teeth * math.tau
        box(x + math.cos(a) * r * 0.9, y, z + math.sin(a) * r * 0.9, r * 0.26, 0.18, r * 0.2, m, 0.02, -a)
    for i in range(5):
        a = phase + i / 5 * math.tau
        cyl(x + math.cos(a) * r * 0.48, y - 0.1, z + math.sin(a) * r * 0.48, r * 0.17, 0.06, hub, "y")
    cyl(x, y - 0.12, z, r * 0.2, 0.2, hub, "y")


def workshop(rnd):
    tones = ["6B4630", "5F3E2B", "764E35", "553726", "6A4229"]
    x = -W / 2 - 0.5
    i = 0
    while x < W / 2 + 0.5:
        w = rnd.uniform(0.7, 1.15)
        z = -H / 2
        while z < H / 2:
            h = rnd.uniform(5, 9)
            c = rnd.choice(tones)
            box(x + w / 2, rnd.uniform(0, 0.05), z + h / 2, w - 0.035, 0.2, h - 0.04,
                mat("plank" + c, c, 0.75, noise=0.45, scale=(5, 5, 0.35)), 0.025)
            z += h
        x += w
        i += 1
    beam = mat("beam", "4A2F20", 0.8, noise=0.5, scale=(0.35, 5, 5))
    for z in (12.2, 3.9, -4.3, -12.2):
        box(0, -0.25, z, W + 1, 0.4, 0.55, beam, 0.05)
        for bx in (-6.2, -2.1, 2.1, 6.2):
            cyl(bx, -0.47, z, 0.09, 0.08, mat("bolt", "3A3D42", 0.4, 0.8), "y")
    brass = mat("brass", "B08A3E", 0.35, 0.9)
    steel = mat("steel", "59626B", 0.4, 0.8)
    dark = mat("iron", "33373D", 0.5, 0.7)
    # Round windows with evening light.
    pane = mat("pane", "FFC873", 0.6, glow=2.6)
    for wx, wz, r in ((3.9, 8.0, 1.55), (-4.3, -8.3, 1.35)):
        cyl(wx, -0.1, wz, r, 0.1, pane, "y", 0, 64)
        torus(wx, -0.16, wz, r, 0.16, beam)
        box(wx, -0.2, wz, 0.1, 0.08, 2 * r, beam)
        box(wx, -0.2, wz, 2 * r, 0.08, 0.1, beam)
        light("POINT", (wx, -1.6, wz), 170, "FFB45A", 0.9)
    # Shelves with jars, books and crates.
    jar = [mat("jar%d" % k, c, 0.25) for k, c in enumerate(("7FA6A0", "C08A52", "8E5B4A", "6C8FA8", "B7A06A"))]
    for sx, sz, sw in ((-4.4, 7.2, 4.2), (4.5, -0.4, 4.0), (-4.6, 0.6, 3.6), (4.4, -8.8, 4.4)):
        box(sx, -0.5, sz, sw, 0.8, 0.14, beam)
        for bx in (-sw * 0.4, sw * 0.4):
            box(sx + bx, -0.35, sz - 0.3, 0.12, 0.5, 0.5, dark)
        cx = sx - sw / 2 + 0.35
        while cx < sx + sw / 2 - 0.3:
            k = rnd.random()
            m = rnd.choice(jar)
            if k < 0.45:
                h = rnd.uniform(0.45, 0.8)
                cyl(cx, -0.55, sz + 0.07 + h / 2, 0.2, h, m, bevel=0.05)
                cyl(cx, -0.55, sz + 0.1 + h, 0.21, 0.09, dark)
                cx += 0.55
            elif k < 0.8:
                for _ in range(rnd.randint(2, 4)):
                    h = rnd.uniform(0.6, 0.95)
                    box(cx, -0.5, sz + 0.07 + h / 2, 0.14, 0.5, h, rnd.choice(jar), 0.015)
                    cx += 0.17
                cx += 0.2
            else:
                box(cx + 0.15, -0.5, sz + 0.37, 0.6, 0.5, 0.6, mat("crate", "9A6A3C", 0.8, noise=0.4, scale=(1, 1, 6)))
                cx += 0.85
    # Tools on the wall.
    for tx, tz, a in ((-5.9, 4.6, 0.12), (-5.2, 4.5, -0.1), (5.4, 3.0, 0.1), (5.9, -5.8, 0.0), (-5.6, -3.2, 0.2)):
        box(tx, -0.2, tz, 0.13, 0.07, 1.25, rnd.choice([steel, brass]), 0.02, a)
        torus(tx + math.sin(a) * 0.65, -0.2, tz + math.cos(a) * 0.68, 0.17, 0.055, steel)
    gear(-1.5, -0.2, -6.9, 1.35, 14, brass, dark)
    gear(0.7, -0.2, -8.2, 0.95, 10, steel, dark, 0.2)
    gear(-0.4, -0.2, 9.4, 0.85, 10, steel, dark, 0.1)
    gear(5.7, -0.2, 5.4, 0.8, 9, brass, dark, 0.1)
    # Hanging lamps.
    bulb = mat("bulb", "FFE0A0", 0.5, glow=9)
    for lx, lz in ((-2.2, 11.0), (2.8, 2.6), (-3.0, -11.2)):
        cyl(lx, -1.0, lz + 1.4, 0.02, 2.4, dark)
        bpy.ops.mesh.primitive_cone_add(radius1=0.55, radius2=0.12, depth=0.42, location=(lx, -1.0, lz + 0.2))
        finish(bpy.context.active_object, mat("shade", "2F6B66", 0.4, 0.3), 0.02)
        ball(lx, -1.0, lz - 0.02, 0.17, bulb)
        light("POINT", (lx, -1.3, lz - 0.3), 110, "FFC070", 0.3)
    light("AREA", (-5, -11, 12), 1500, "FFE2C0", 10, (math.radians(55), 0, math.radians(-22)))
    light("AREA", (4, -14, -4), 520, "9DB4E0", 14, (math.radians(88), 0, math.radians(14)))
    return "2A1B14", 0.25


def forest(rnd):
    sky = bpy.data.materials.new("sky")
    sky.use_nodes = True
    nt = sky.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    e = nt.nodes.new("ShaderNodeEmission")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    co = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(co.outputs["Generated"], sep.inputs[0])
    nt.links.new(sep.outputs["Y"], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], e.inputs[0])
    nt.links.new(e.outputs[0], out.inputs[0])
    ramp.color_ramp.elements[0].color = lin("6FA889")
    ramp.color_ramp.elements[1].color = lin("CDE9C4")
    mid = ramp.color_ramp.elements.new(0.55)
    mid.color = lin("A4D3AC")
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 14, 0), rotation=(math.pi / 2, 0, 0))
    o = bpy.context.active_object
    o.scale = (W * 1.6, H * 1.3, 1)
    o.data.materials.append(sky)
    layers = [(11, "9CC7A8", "A6D0AC", 9), (7, "84B094", "8DBF98", 6), (3.2, "6B957C", "74AB80", 3), (0.6, "5A4634", "4F8F55", 2)]
    for d, (y, trunk, leaf, count) in enumerate(layers):
        tm = mat("trunk%d" % d, trunk, 0.9, noise=0.35 if d > 1 else 0.1, scale=(4, 4, 0.5))
        lms = [mat("leaf%d_%d" % (d, k), leaf, 0.8, noise=0.25, scale=(1.5 + k,) * 3) for k in range(2)]
        for i in range(count):
            if d == 3:
                x = -W / 2 + 0.2 if i == 0 else W / 2 - 0.1
            else:
                x = -W / 2 + (i + rnd.uniform(0.15, 0.85)) * W / count
            r = (0.16, 0.26, 0.42, 0.75)[d] * rnd.uniform(0.8, 1.25)
            o = cyl(x, y, 0, r, H + 6, tm, bevel=0, verts=14)
            o.rotation_euler = (0, rnd.uniform(-0.05, 0.05), 0)
            for _ in range((3, 3, 3, 3)[d]):
                z = rnd.uniform(-H / 2, H / 2)
                side = rnd.choice((-1, 1))
                ln = rnd.uniform(1.2, 2.6)
                b = cyl(x + side * ln * 0.4, y, z, r * 0.3, ln, tm, "x", 0, 8)
                b.rotation_euler = (0, math.pi / 2 - side * 0.5, 0)
                for _ in range(4):
                    ball(x + side * (ln * 0.75 + rnd.uniform(-0.5, 0.5)), y - 0.2, z + ln * 0.35 + rnd.uniform(-0.3, 0.4),
                         rnd.uniform(0.35, 0.75), rnd.choice(lms), 0.62, 2)
        # Canopy at the top, bushes at the bottom.
        for i in range(26 - d * 3):
            x = rnd.uniform(-W / 2 - 1, W / 2 + 1)
            edge = abs(x) / (W / 2)
            ball(x, y - rnd.uniform(0, 0.8), H / 2 - 1.2 + d * 0.5 - edge * 1.6 + rnd.uniform(-0.8, 1.2), rnd.uniform(0.8, 1.5), rnd.choice(lms), 0.7, 2)
            ball(x, y - rnd.uniform(0, 0.8), -H / 2 + 2.6 - d * 0.7 + edge * 1.2 + rnd.uniform(-0.8, 0.6), rnd.uniform(0.7, 1.4), rnd.choice(lms), 0.7, 2)
    cap = mat("cap", "C8553D", 0.5)
    stem = mat("stem", "E6D8B8", 0.7)
    for x, z in ((-6.1, -10.4), (-5.5, -10.9), (6.0, -10.2)):
        cyl(x, -0.6, z, 0.09, 0.5, stem)
        ball(x, -0.6, z + 0.3, 0.3, cap, 0.6)
    # Sun shafts.
    shaft = bpy.data.materials.new("shaft")
    shaft.use_nodes = True
    n = shaft.node_tree.nodes
    n.clear()
    out = n.new("ShaderNodeOutputMaterial")
    mix = n.new("ShaderNodeMixShader")
    mix.inputs[0].default_value = 0.1
    tr = n.new("ShaderNodeBsdfTransparent")
    em = n.new("ShaderNodeEmission")
    em.inputs[0].default_value = lin("FFF6CC")
    em.inputs[1].default_value = 1.4
    lk = shaft.node_tree.links
    lk.new(tr.outputs[0], mix.inputs[1])
    lk.new(em.outputs[0], mix.inputs[2])
    lk.new(mix.outputs[0], out.inputs[0])
    for x, w in ((-4.0, 1.1), (-1.2, 0.6), (2.6, 1.5), (5.4, 0.7)):
        bpy.ops.mesh.primitive_plane_add(size=1, location=(x, 5, 4), rotation=(math.pi / 2, 0.32, 0))
        o = bpy.context.active_object
        o.scale = (w, 26, 1)
        o.data.materials.append(shaft)
    light("SUN", (0, 0, 10), 3.2, "FFF0C8", rot=(math.radians(48), 0, math.radians(-28)))
    light("AREA", (0, -14, 0), 900, "BFE6D2", 16, (math.radians(90), 0, 0))
    return "9CCFAE", 0.5


def factory(rnd):
    tones = ["3E4854", "465260", "39424D", "4A5663"]
    rivet = mat("rivet", "6B7683", 0.35, 0.8)
    for ix in range(-4, 5):
        for iz in range(-6, 7):
            c = rnd.choice(tones)
            x, z = ix * 2.4 + (iz % 2) * 0.0, iz * 2.6
            box(x, 0, z, 2.34, 0.2, 2.54, mat("panel" + c, c, 0.55, 0.55, noise=0.4, scale=(1.2,) * 3), 0.03)
            for dx in (-1.03, 1.03):
                for dz in (-1.12, 1.12):
                    ball(x + dx, -0.12, z + dz, 0.05, rivet, sub=1)
    copper = mat("copper", "A8623C", 0.35, 0.85, noise=0.3, scale=(2, 2, 2))
    brass = mat("brass", "A98A45", 0.35, 0.85)
    dark = mat("dark", "23282F", 0.5, 0.7)
    steel = mat("steel", "707C88", 0.35, 0.8)

    def pipe(points, r, m, y=-0.45):
        for (x0, z0), (x1, z1) in zip(points, points[1:]):
            d = math.hypot(x1 - x0, z1 - z0)
            axis = "x" if abs(x1 - x0) > abs(z1 - z0) else "z"
            cyl((x0 + x1) / 2, y, (z0 + z1) / 2, r, d, m, axis, 0)
            n = max(1, int(d / 3))
            for k in range(1, n + 1):
                t = k / (n + 1)
                cyl(x0 + (x1 - x0) * t, y, z0 + (z1 - z0) * t, r * 1.28, 0.16, dark, axis)
        for x, z in points:
            ball(x, y, z, r * 1.22, m)

    pipe([(-6.3, 16), (-6.3, 5.0), (-3.2, 5.0), (-3.2, -1.5), (-6.4, -1.5), (-6.4, -16)], 0.32, copper)
    pipe([(6.4, 16), (6.4, 9.5), (4.4, 9.5), (4.4, 2.0), (6.5, 2.0), (6.5, -16)], 0.36, steel)
    pipe([(-8, 10.6), (1.6, 10.6), (1.6, 16)], 0.2, brass, -0.35)
    pipe([(8, -9.6), (-1.2, -9.6), (-1.2, -16)], 0.24, copper, -0.35)
    pipe([(5.4, 16), (5.4, 11.2), (8, 11.2)], 0.16, brass, -0.35)
    gear(-1.0, -0.25, 7.5, 1.7, 16, mat("oldbrass", "7D6A3E", 0.45, 0.8), dark)
    gear(1.45, -0.25, 6.0, 1.1, 11, steel, dark, 0.15)
    gear(2.4, -0.25, -5.6, 1.5, 14, mat("oldcopper", "7E4C33", 0.45, 0.8), dark)
    gear(0.0, -0.25, -6.4, 1.0, 10, brass, dark, 0.2)
    gear(-4.9, -0.25, -6.0, 1.2, 12, steel, dark, 0.1)
    fire = mat("furnace", "FF8A33", 0.5, glow=5)
    for x, z in ((-5.0, 1.8), (5.2, -2.6), (-4.4, -11.4)):
        box(x, -0.15, z, 1.9, 0.25, 1.25, dark, 0.08)
        for k in range(5):
            box(x - 0.66 + k * 0.33, -0.3, z, 0.17, 0.05, 0.85, fire, 0.02)
        light("POINT", (x, -1.3, z), 130, "FF7A2A", 0.6)
    face = mat("face", "E9E2CC", 0.5, glow=0.25)
    for x, z in ((3.2, 11.8), (-1.7, 1.5), (3.6, -11.6), (-4.7, 8.2)):
        cyl(x, -0.3, z, 0.52, 0.2, brass, "y")
        cyl(x, -0.42, z, 0.42, 0.04, face, "y")
        box(x + 0.1, -0.46, z + 0.1, 0.04, 0.02, 0.4, mat("needle", "C0392B"), 0, 0.7)
    lamp = mat("lamp", "9FE3FF", 0.5, glow=7)
    for x, z in ((0.4, 13.0), (-2.4, -3.2)):
        box(x, -0.4, z, 2.2, 0.2, 0.16, lamp, 0.04)
        box(x, -0.32, z + 0.14, 2.5, 0.35, 0.12, dark)
        light("POINT", (x, -1.4, z - 0.4), 90, "8FD4FF", 0.6)
    light("AREA", (-5, -11, 12), 1700, "FFE6CC", 10, (math.radians(55), 0, math.radians(-22)))
    light("AREA", (4, -14, -4), 700, "9DB8E8", 14, (math.radians(88), 0, math.radians(14)))
    return "1C2128", 0.3


def render(theme, draft):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    world = bpy.data.worlds.new("w")
    s.world = world
    world.use_nodes = True
    colour, strength = globals()[theme](random.Random(7))
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = lin(colour)
    bg.inputs[1].default_value = strength
    cam = bpy.data.cameras.new("c")
    co = bpy.data.objects.new("c", cam)
    s.collection.objects.link(co)
    co.location = (0, -60, 0)
    co.rotation_euler = (math.pi / 2, 0, 0)
    cam.sensor_fit = "VERTICAL"
    cam.angle = 2 * math.atan(H / 2 / 60)
    s.camera = co
    s.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    try:
        prefs.compute_device_type = "METAL"
        prefs.get_devices()
        for d in prefs.devices:
            d.use = d.type == "METAL"
        s.cycles.device = "GPU"
    except TypeError:
        s.cycles.device = "CPU"
    s.cycles.samples = 24 if draft else 64
    s.cycles.use_denoising = True
    s.render.resolution_x, s.render.resolution_y = (512, 1024) if draft else (1024, 2048)
    s.view_settings.view_transform = "AgX"
    s.view_settings.look = "AgX - Medium High Contrast"
    s.render.image_settings.file_format = "JPEG"
    s.render.image_settings.quality = 86
    s.render.filepath = os.path.join(OUT, theme + ".jpg")
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print("##BACKDROP", theme)


argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
names = [a for a in argv if not a.startswith("-")] or ["workshop", "forest", "factory"]
for name in names:
    render(name, "--draft" in argv)
