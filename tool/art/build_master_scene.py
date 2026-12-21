"""Build art/master_scene.blend from scratch (docs/14-art-pipeline.md §2).

Run headless (Windows, Git Bash):

    "/c/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b --factory-startup \
        --python tool/art/build_master_scene.py -- [--out art/master_scene.blend]

The scene holds everything every asset shares so they look like one world:
metre units, the orthographic camera tilted 15° down, the key/fill/rim light
rig, the material library (docs/08 palette), render and colour-management
settings, the shadow-catcher stage and empty collections that assets are
appended into at render time. It contains no randomness.
"""

from __future__ import annotations

import math
import os
import sys

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from hookart import assets  # noqa: E402
from hookart.blender_util import hex_color, script_args, set_if  # noqa: E402

# Light rig (docs/14 §2). Azimuth is measured in the ground plane from screen
# right (+X) towards the camera (-Y); elevation from the ground plane up.
KEY = dict(name="LGT_key", azimuth=135.0, elevation=50.0, distance=6.0, size=2.5,
           energy=420.0, color="#FFE2C2")  # warm, top-left, in front
FILL = dict(name="LGT_fill", azimuth=30.0, elevation=20.0, distance=6.0, size=4.0,
            energy=140.0, color="#BFD6FF")  # cool, low right
RIM = dict(name="LGT_rim", azimuth=-45.0, elevation=55.0, distance=6.0,
           size=1.5, energy=520.0, color="#F2F7FF")  # bright, top-right, behind
WORLD_COLOR, WORLD_STRENGTH = "#A9B4C6", 0.3
CAMERA_DISTANCE = 20.0


def light_position(azimuth_deg: float, elevation_deg: float, distance: float) -> Vector:
    az, el = math.radians(azimuth_deg), math.radians(elevation_deg)
    return Vector((math.cos(az) * math.cos(el), -math.sin(az) * math.cos(el), math.sin(el))) * distance


def new_collection(name: str, parent=None):
    col = bpy.data.collections.new(name)
    (parent or bpy.context.scene.collection).children.link(col)
    return col


def add_area_light(col, spec: dict):
    data = bpy.data.lights.new(spec["name"], type="AREA")
    data.shape = "DISK"
    data.size = spec["size"]
    data.energy = spec["energy"]
    data.color = hex_color(spec["color"])[:3]
    obj = bpy.data.objects.new(spec["name"], data)
    obj.location = light_position(spec["azimuth"], spec["elevation"], spec["distance"])
    obj.rotation_euler = (-obj.location).to_track_quat("-Z", "Y").to_euler()
    col.objects.link(obj)
    return obj


# --------------------------------------------------------------------------
# Material library (docs/08 §3/§4 palette; Workshop = warm wood, brass, teal).
# --------------------------------------------------------------------------

def _principled(mat):
    mat.use_nodes = True
    nt = mat.node_tree
    return nt, nt.nodes["Principled BSDF"]


def make_material(name: str, color: str, roughness=0.5, metallic=0.0, alpha=1.0,
                  coat=0.0, transmission=0.0, ior=1.45, subsurface=0.0, specular=0.5):
    mat = bpy.data.materials.new(name)
    nt, bsdf = _principled(mat)
    bsdf.inputs["Base Color"].default_value = hex_color(color)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Alpha"].default_value = alpha
    bsdf.inputs["Coat Weight"].default_value = coat
    bsdf.inputs["Transmission Weight"].default_value = transmission
    bsdf.inputs["IOR"].default_value = ior
    bsdf.inputs["Subsurface Weight"].default_value = subsurface
    bsdf.inputs["Specular IOR Level"].default_value = specular
    if alpha < 1.0 or transmission > 0.0:
        set_if(mat, "surface_render_method", "BLENDED")
        set_if(mat, "use_transparency_overlap", True)
        set_if(mat, "use_raytrace_refraction", transmission > 0.0)
    mat.use_fake_user = True
    mat.diffuse_color = hex_color(color)  # viewport / solid-mode colour
    return mat


def _ramp(nt, fac_socket, stops, location):
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.location = location
    els = ramp.color_ramp.elements
    els[0].position, els[0].color = stops[0][0], hex_color(stops[0][1])
    els[1].position, els[1].color = stops[-1][0], hex_color(stops[-1][1])
    for pos, col in stops[1:-1]:
        el = els.new(pos)
        el.color = hex_color(col)
    nt.links.new(fac_socket, ramp.inputs["Fac"])
    return ramp


def _object_coords(nt):
    tc = nt.nodes.new("ShaderNodeTexCoord")
    tc.location = (-1200, 0)
    return tc.outputs["Object"]


def make_wood(name="MAT_wood"):
    """Warm planks: horizontal wave bands broken up by noise."""
    mat = make_material(name, "#A8692F", roughness=0.62, coat=0.15)
    nt, bsdf = _principled(mat)
    coords = _object_coords(nt)
    wave = nt.nodes.new("ShaderNodeTexWave")
    wave.location = (-900, 100)
    wave.wave_type, wave.bands_direction = "BANDS", "Z"
    wave.inputs["Scale"].default_value = 1.6
    wave.inputs["Distortion"].default_value = 0.6
    wave.inputs["Detail"].default_value = 0.0
    nt.links.new(coords, wave.inputs["Vector"])
    # Grain: stretched noise along X, added on top of the plank bands.
    grain_map = nt.nodes.new("ShaderNodeMapping")
    grain_map.location = (-1000, -150)
    grain_map.inputs["Scale"].default_value = (0.6, 6.0, 14.0)
    nt.links.new(coords, grain_map.inputs["Vector"])
    grain = nt.nodes.new("ShaderNodeTexNoise")
    grain.location = (-850, -150)
    grain.inputs["Scale"].default_value = 3.0
    grain.inputs["Detail"].default_value = 4.0
    nt.links.new(grain_map.outputs["Vector"], grain.inputs["Vector"])
    mix = nt.nodes.new("ShaderNodeMath")
    mix.operation, mix.use_clamp = "MULTIPLY_ADD", True
    mix.location = (-700, 0)
    mix.inputs[1].default_value = 0.8
    nt.links.new(wave.outputs["Fac"], mix.inputs[0])
    nt.links.new(grain.outputs["Fac"], mix.inputs[2])
    ramp = _ramp(nt, mix.outputs["Value"], [(0.25, "#7A4520"), (0.7, "#B5763A"), (1.0, "#D9A05C")], (-550, 100))
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def make_rubber_ball(name="MAT_rubber_ball"):
    """Glossy red rubber with a smooth diagonal stripe (object space, so it
    turns with the ball and makes rotation readable on the albedo layer)."""
    mat = make_material(name, "#D8261C", roughness=0.3, coat=0.6)
    nt, bsdf = _principled(mat)
    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.location = (-900, 100)
    nt.links.new(_object_coords(nt), dot.inputs[0])
    dot.inputs[1].default_value = (0.7071, 0.0, 0.7071)
    absn = nt.nodes.new("ShaderNodeMath")
    absn.operation = "ABSOLUTE"
    absn.location = (-750, 100)
    nt.links.new(dot.outputs["Value"], absn.inputs[0])
    ramp = _ramp(nt, absn.outputs["Value"], [(0.045, "#FFD23F"), (0.06, "#D8261C")], (-600, 100))
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def make_stone(name="MAT_stone"):
    mat = make_material(name, "#8C8A86", roughness=0.85)
    nt, bsdf = _principled(mat)
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.location = (-900, 100)
    noise.inputs["Scale"].default_value = 6.0
    noise.inputs["Detail"].default_value = 6.0
    nt.links.new(_object_coords(nt), noise.inputs["Vector"])
    ramp = _ramp(nt, noise.outputs["Fac"], [(0.3, "#6E6C69"), (0.7, "#A9A6A0")], (-600, 100))
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.location = (-300, -200)
    bump.inputs["Strength"].default_value = 0.25
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_steel_plate(name="MAT_steel_plate"):
    """Light brushed steel plate for the metal solid tile: horizontal brush
    streaks (noise stretched along X) in pale blue-grey, half metallic so it
    reads lit against dark backgrounds instead of mirroring the dark world."""
    mat = make_material(name, "#AEBBC9", roughness=0.38, metallic=0.5, coat=0.25)
    nt, bsdf = _principled(mat)
    brush_map = nt.nodes.new("ShaderNodeMapping")
    brush_map.location = (-1000, 100)
    brush_map.inputs["Scale"].default_value = (0.4, 30.0, 70.0)
    nt.links.new(_object_coords(nt), brush_map.inputs["Vector"])
    brush = nt.nodes.new("ShaderNodeTexNoise")
    brush.location = (-850, 100)
    brush.inputs["Scale"].default_value = 2.0
    brush.inputs["Detail"].default_value = 6.0
    nt.links.new(brush_map.outputs["Vector"], brush.inputs["Vector"])
    ramp = _ramp(nt, brush.outputs["Fac"], [(0.3, "#93A2B3"), (0.5, "#AEBBC9"), (0.7, "#C8D2DC")], (-600, 100))
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    rough = nt.nodes.new("ShaderNodeMapRange")
    rough.location = (-600, -100)
    rough.inputs["To Min"].default_value = 0.3
    rough.inputs["To Max"].default_value = 0.46
    nt.links.new(brush.outputs["Fac"], rough.inputs["Value"])
    nt.links.new(rough.outputs["Result"], bsdf.inputs["Roughness"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.location = (-300, -250)
    bump.inputs["Strength"].default_value = 0.06
    nt.links.new(brush.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_iron(name="MAT_iron"):
    """Dark metal with dents (Voronoi bump) and patchy roughness."""
    mat = make_material(name, "#3A3D42", roughness=0.38, metallic=1.0)
    nt, bsdf = _principled(mat)
    coords = _object_coords(nt)
    vor = nt.nodes.new("ShaderNodeTexVoronoi")
    vor.location = (-900, -200)
    vor.inputs["Scale"].default_value = 5.0
    nt.links.new(coords, vor.inputs["Vector"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.location = (-300, -250)
    bump.inputs["Strength"].default_value = 0.18
    nt.links.new(vor.outputs["Distance"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.location = (-900, 150)
    noise.inputs["Scale"].default_value = 4.0
    nt.links.new(coords, noise.inputs["Vector"])
    rough = nt.nodes.new("ShaderNodeMapRange")
    rough.location = (-600, 150)
    rough.inputs["To Min"].default_value = 0.28
    rough.inputs["To Max"].default_value = 0.55
    nt.links.new(noise.outputs["Fac"], rough.inputs["Value"])
    nt.links.new(rough.outputs["Result"], bsdf.inputs["Roughness"])
    return mat


def build_materials() -> None:
    # Core library named in docs/14 / TASKS G.
    make_wood("MAT_wood")
    make_material("MAT_metal", "#9EA3A8", roughness=0.32, metallic=1.0)
    make_material("MAT_rubber", "#2B2B2E", roughness=0.55, coat=0.2)
    make_material("MAT_glass", "#E8F4FF", roughness=0.02, alpha=0.35, transmission=1.0, ior=1.45, coat=1.0)
    make_material("MAT_ice", "#BFE6FF", roughness=0.05, alpha=0.62, ior=1.31, coat=1.0)
    make_stone("MAT_stone")
    # Palette accents and payload-specific finishes (docs/08 §3).
    make_material("MAT_brass", "#C99A45", roughness=0.28, metallic=1.0)
    make_material("MAT_metal_dark", "#2E3136", roughness=0.42, metallic=0.9)
    make_iron("MAT_iron")
    make_rubber_ball("MAT_rubber_ball")
    make_material("MAT_balloon_pink", "#FF5C9E", roughness=0.15, alpha=0.9, coat=1.0, subsurface=0.2)
    make_material("MAT_barrel_orange", "#F26A1B", roughness=0.42, coat=0.35)
    make_material("MAT_fuse", "#B49A6B", roughness=0.9)
    make_material("MAT_string", "#F2EDE4", roughness=0.8)
    make_material("MAT_ice_bubble", "#FFFFFF", roughness=0.1, alpha=0.55)
    make_material("MAT_teal", "#1FA7A0", roughness=0.35, coat=0.5)
    make_material("MAT_eye_white", "#F7F7F2", roughness=0.15, coat=1.0)
    make_material("MAT_eye_black", "#14161A", roughness=0.1, coat=1.0)
    make_material("MAT_catcher", "#FFFFFF", roughness=1.0)
    # Scene props (WP N): launcher, anchor, gear collectible, targets.
    make_material("MAT_gold", "#F2CF4E", roughness=0.18, metallic=1.0)
    make_material("MAT_steel_blue", "#8197B0", roughness=0.36, metallic=0.85, coat=0.3)
    make_steel_plate("MAT_steel_plate")  # metal solid tile only (WP AC)
    make_material("MAT_pipe_green", "#3C8D5A", roughness=0.4, coat=0.4)
    make_material("MAT_hole", "#0E0F12", roughness=0.9)
    make_wicker("MAT_wicker")
    make_glow("MAT_pad_glow", "#48C878", strength=1.5)


def make_wicker(name="MAT_wicker"):
    """Woven basket: crossed sine bands in two straw tones."""
    mat = make_material(name, "#C8955A", roughness=0.7, coat=0.1)
    nt, bsdf = _principled(mat)
    coords = _object_coords(nt)
    weave = nt.nodes.new("ShaderNodeTexChecker")
    weave.location = (-900, 100)
    weave.inputs["Scale"].default_value = 14.0
    weave.inputs["Color1"].default_value = hex_color("#D9A86A")
    weave.inputs["Color2"].default_value = hex_color("#9C6A35")
    nt.links.new(coords, weave.inputs["Vector"])
    nt.links.new(weave.outputs["Color"], bsdf.inputs["Base Color"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.location = (-300, -200)
    bump.inputs["Strength"].default_value = 0.3
    nt.links.new(weave.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_glow(name: str, color: str, strength: float):
    """A softly self-lit surface (target pad)."""
    mat = make_material(name, color, roughness=0.3, coat=0.5)
    _, bsdf = _principled(mat)
    bsdf.inputs["Emission Color"].default_value = hex_color(color)
    bsdf.inputs["Emission Strength"].default_value = strength
    return mat


def configure_render(scene) -> None:
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0
    scene.unit_settings.length_unit = "METERS"
    r = scene.render
    r.engine = "BLENDER_EEVEE_NEXT"
    r.resolution_x = r.resolution_y = 256
    r.resolution_percentage = 100
    r.film_transparent = True
    r.use_compositing = False
    r.use_sequencer = False
    r.dither_intensity = 0.0  # no noise in the 8-bit output: byte-stable renders
    img = r.image_settings
    img.file_format, img.color_mode, img.color_depth, img.compression = "PNG", "RGBA", "8", 15
    scene.eevee.taa_render_samples = 64
    set_if(scene.eevee, "use_shadows", True)
    set_if(scene.eevee, "use_raytracing", True)
    scene.cycles.samples = 64
    scene.cycles.seed = 0
    scene.cycles.device = "CPU"
    scene.cycles.use_denoising = True
    vs = scene.view_settings
    scene.display_settings.display_device = "sRGB"
    vs.view_transform = "AgX"
    vs.look = "AgX - Medium High Contrast"
    vs.exposure, vs.gamma = 0.0, 1.0
    scene.frame_start, scene.frame_end = 1, 1
    scene["hook_it_px_per_metre"] = assets.PX_PER_METRE
    scene["hook_it_camera_tilt_deg"] = assets.CAMERA_TILT_DEG


def build(out_path: str) -> None:
    bpy.ops.wm.read_homefile(use_empty=True)
    scene = bpy.context.scene
    scene.name = "Master"
    configure_render(scene)

    world = bpy.data.worlds.new("WLD_master")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = hex_color(WORLD_COLOR)
    bg.inputs["Strength"].default_value = WORLD_STRENGTH
    scene.world = world

    build_materials()
    rig = new_collection("RIG")
    stage = new_collection("STAGE")
    for name in ("PAYLOADS", "PROPS", "HOOKIE"):
        new_collection(name)

    # Camera: orthographic, tilted 15° down, parented to a target empty that
    # render_sprites.py moves to the asset's pivot. Ortho scale = canvas / ppm.
    target = bpy.data.objects.new("CAM_target", None)
    target.empty_display_type = "PLAIN_AXES"
    rig.objects.link(target)
    cam_data = bpy.data.cameras.new("CAM_master")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 256 / assets.PX_PER_METRE
    cam_data.clip_start, cam_data.clip_end = 0.1, 100.0
    cam = bpy.data.objects.new("CAM_master", cam_data)
    tilt = math.radians(assets.CAMERA_TILT_DEG)
    cam.location = Vector((0.0, -math.cos(tilt), math.sin(tilt))) * CAMERA_DISTANCE
    cam.rotation_euler = (math.radians(90.0 - assets.CAMERA_TILT_DEG), 0.0, 0.0)
    cam.parent = target
    rig.objects.link(cam)
    scene.camera = cam

    for spec in (KEY, FILL, RIM):
        add_area_light(rig, spec)

    # Shadow pass only (Cycles): a soft sun straight down onto a catcher plane.
    sun_data = bpy.data.lights.new("LGT_shadow_sun", type="SUN")
    sun_data.energy, sun_data.angle = 3.0, math.radians(30.0)
    sun = bpy.data.objects.new("LGT_shadow_sun", sun_data)
    sun.hide_render = True
    stage.objects.link(sun)
    bpy.ops.mesh.primitive_plane_add(size=200.0)  # far edge must stay out of the 15° view
    catcher = bpy.context.active_object
    catcher.name = "STAGE_shadow_catcher"
    for c in catcher.users_collection:
        c.objects.unlink(catcher)
    stage.objects.link(catcher)
    catcher.data.materials.append(bpy.data.materials["MAT_catcher"])
    catcher.is_shadow_catcher = True
    catcher.hide_render = True


    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=out_path, compress=True, relative_remap=True)
    print(f"[build_master_scene] wrote {out_path}")


def main() -> None:
    args = script_args()
    out = assets.MASTER_BLEND
    if "--out" in args:
        out = os.path.abspath(args[args.index("--out") + 1])
    build(out)


if __name__ == "__main__":
    main()
