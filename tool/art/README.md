# tool/art/ — art pipeline scripts

Blender scene → sprite renders → texture atlases → validation, as described in
[docs/14-art-pipeline.md](../../docs/14-art-pipeline.md) and ADR-0015. Every step
is a script, so a lighting or model change is one rebuild.

## Requirements (Windows)

- **Blender 4.5 LTS** at `C:\Program Files\Blender Foundation\Blender 4.5\`.
- **No other Python is needed.** Blender scripts run inside Blender. The packer and
  validator run under Blender's bundled Python (3.11 + numpy). They use only the
  standard library and numpy. Nothing is pip-installed (no Pillow, no PyYAML).
- Git LFS (`git lfs install`). `.blend` files and PNGs under `art/` and
  `assets/images/` are stored in LFS (see `.gitattributes`).

The commands below are for **Git Bash**, run from the repository root:

```bash
BLENDER="/c/Program Files/Blender Foundation/Blender 4.5/blender.exe"
PY="/c/Program Files/Blender Foundation/Blender 4.5/4.5/python/bin/python.exe"
```

## Rebuild everything from scratch

```bash
bash tool/art/build_all.sh        # ~2 min: scene, models, 139 renders, 6 atlases, validation
```

That runs these five steps (each one can also be run by itself):

```bash
# 1. Master scene: camera, lights, materials, render settings -> art/master_scene.blend
"$BLENDER" -b --factory-startup --python tool/art/build_master_scene.py

# 2. Models (simple stylised primitives) -> art/payloads/*.blend, art/props/*.blend, art/hookie/hookie_spike.blend
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py [-- --only wood_box,balloon]

# 3. Renders at 128 px/m -> art/out/renders/<atlas>/*.png + <asset>.manifest.json (not in git)
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --all
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config wood_box

# 4. Atlases for each tier (high 1.0 / standard 0.75 / low 0.5)
"$PY" tool/art/pack_atlases.py --atlas common          # -> assets/images/common/<tier>/common.atlas.{png,json}
"$PY" tool/art/pack_atlases.py --atlas hookie_spike    # -> art/spikes/hookie_spike_atlas/<tier>/...

# 5. Validate (exit code 1 on any failure)
"$PY" tool/art/validate_assets.py [-v]
"$PY" tool/art/validate_assets.py --skip-renders       # clean checkout: atlases only (renders are not committed)
```

To use another Blender install, set `BLENDER=/path/to/blender.exe` (and, if needed,
`BLENDER_PY=...`) before you run `build_all.sh`.

## Files

| Path | What it is |
|---|---|
| `build_master_scene.py` | Builds `art/master_scene.blend`: metre units; orthographic `CAM_master` tilted 15° down on a `CAM_target` empty; key light (warm area, azimuth 135°, elevation 50°), cool fill and bright rim from the top right; `MAT_*` material library (wood, metal, rubber, glass, ice, stone + payload finishes); Eevee, transparent film, AgX Medium High Contrast; PNG RGBA 8-bit; a Cycles shadow-catcher stage; `PAYLOADS`/`PROPS`/`HOOKIE` collections |
| `build_models.py` | Models each asset in metres (payloads from `payload_specs.dart`, props from the component sizes, effects under `art/fx/`) and writes one `.blend` per asset (one collection, with the materials appended) |
| `render_sprites.py` | Appends an asset into the master scene and renders its passes (`lit`, `albedo`, `shading`, `shadow`) |
| `pack_atlases.py` | Downscales per tier, trims, bleeds edges and shelf-packs into power-of-two atlases + JSON |
| `validate_assets.py` | Checks configs, renders and atlases (see its docstring) |
| `build_all.sh` | Runs the five steps in order |
| `hookart/` | Shared modules: `assets.py` (constants, naming, configs, spec parsing), `pngio.py` (PNG read/write), `simple_yaml.py` (YAML subset), `blender_util.py` |

Asset configs live in `art/configs/<asset>.yaml`. The keys are documented in the
existing configs. Main keys: `type` (`round` | `boxy` | `static` | `clip`), `layers`,
`rotation_frames`, `frame_range`, `payload_kind` and `silhouette_extra`.

## Scene props (launcher, anchor, gear, targets, solids)

All `type: static` (one lit frame each) in the common atlas, modelled in
`build_models.py` under `art/props/`:

| Config | Frame | Size (m) | Runtime |
|---|---|---|---|
| `launcher_base` | `common_launcher_base` | 0.84 × 0.54 | `LauncherArt`, fixed |
| `launcher_turret` | `common_launcher_turret` | hub r 0.24, barrel to +0.72 | `LauncherArt`, turned to the aim angle |
| `anchor_ring` | `common_anchor_ring` | 0.30 (sensor r 0.15) | `SpriteArt` in `AnchorComponent` |
| `gear_cog` | `common_collectible_gear` | 0.60 (`kGearRadius` 0.3) | `SpriteArt`, spun at `kGearSpinRadPerSecond` |
| `target_basket` / `_pad` / `_pipe` | `common_target_<kind>` | nominal 1.4 × 1.0 / 1.4 × 0.2 / 1.0 × 1.0 | `TargetArt`, 9-slice stretched over the target rect |
| `solid_tile_<material>` | `common_solid_tile_<material>` | 1 m face, 0.3 m deep | `SolidArt`, tiled 9-slice |

- **Turret pivot:** the turret's object origin (canvas centre) is the
  launcher pivot, the hook origin; the barrel points along +X, so aim angle 0.
  At runtime the sprite is turned by the aim angle about the pivot and
  mirrored top to bottom when it points left, so its lit top stays up.
- **Face-on props:** the anchor ring and gear are tilted 75° about X so their
  face is square-on to the 15°-down camera; a single sprite can then be
  turned (gear spin) without looking skewed. No spin frames are rendered.
- **Solids: tiled 9-slice, not seamless textures.** The procedural materials
  are not periodic, so a seamless tile would need baking work for little
  gain. Instead each material is one rendered 1 m block; boxes draw it
  9-slice with fixed 0.1 m borders (`kSolidTileInsets`: bevel, visible top
  face, metal rivets) and the edges and middle *repeated* a whole number of
  times (about once a metre, stretched slightly to fit). The repeats read as
  courses of planks or blocks. Borders shrink for solids thinner than 0.2 m.
  Polygons and circles are clipped to their outline and filled with whole
  repeated tiles, then outlined; chains keep the flat placeholder. The
  drawing is recorded once per solid into a `Picture` (static bodies).
- **Targets:** 9-slice *stretched* (`kTarget*Insets`), filling exactly the
  rect they are given, so nothing spills over the accepts markers above.
- Sizes in `size_m` for the base and targets were measured from the model
  (they guard against accidental model changes); the rest are design sizes.
- New materials in the master scene: `MAT_gold`, `MAT_steel_blue`,
  `MAT_pipe_green`, `MAT_hole`, `MAT_wicker`, `MAT_pad_glow`.

To rebuild only the props after a model change:

```bash
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py -- --only launcher_turret
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config launcher_turret
"$PY" tool/art/pack_atlases.py --atlas common   # needs every common render in art/out (run --all once)
"$PY" tool/art/validate_assets.py
```

A rebuild rewrites every `.blend` with new bytes even when nothing changed;
commit only the ones you meant to change (`git checkout -- art/payloads` etc.).

## Feedback effects (steam puff, sparkle)

Two `type: clip` configs in the common atlas, modelled in `build_models.py`
under `art/fx/` (WP T, docs/08 §6). Their materials are made in the model
script, not in the master scene, so `art/master_scene.blend` is not rebuilt.

| Config | Frames | Look | Runtime |
|---|---|---|---|
| `fx_steam_puff` | `common_fx_steam_puff_00`..`_05` | 5 soft spheres (Layer Weight alpha edge × fixed noise, light emission), dense at frame 0, torn and spread by frame 5; modelled at the end size (`kSteamPuffEndRadius` 0.26 m) along +X from the muzzle (pivot) | `SteamPuffEffect`: frame = `clipFrameIndex(progress, 6)`; scaled by `radius / kSteamPuffEndRadius`, raised and faded by `puffFrame`; mirrored top to bottom when the barrel points left |
| `fx_sparkle` | `common_fx_sparkle_00`, `_01` | emissive four-point star (tip 0.12 m) with a soft halo, face-on; frame 1 turned 45° and 0.7× | `GearPopEffect`: one star at each of the 6 `gearSparkles` positions, `twinkleFrameIndex` (4 steps, neighbours out of phase), scaled by `radius / kGearSparkleRadius` |

The clip only carries the shape; timing (swell, drift, rise, fade) stays in
`lib/game/fx/fx_curves.dart`. When the atlas has no `<base>_00` frame
(`FxSpriteFrames.resolve` returns `null`), both effects draw their old
code-drawn circles. Reduced motion is unchanged: the pop skips sparkles.

To rebuild only the effects after a model or material change:

```bash
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py -- --only fx_steam_puff,fx_sparkle
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config fx_steam_puff --config fx_sparkle
"$PY" tool/art/pack_atlases.py --atlas common   # needs every common render in art/out (run --all once)
"$PY" tool/art/validate_assets.py
```

## Conventions and decisions

- **Scene axes:** X = screen right, Z = screen up, Y = depth (away from the camera).
  The pivot is the object origin, which is the physics centre. It is always at the
  centre of the square render canvas. Canvases are multiples of 4 px, so every tier
  scale gives whole pixels.
- **Rotation frames:** frame `i` of a boxy asset is the body rotated `i × 360/N`
  degrees *clockwise on screen*. This is the physics angle convention (y down).
  At runtime: `i = round(angle / (2π/N)) mod N`.
- **Layers (round payloads):** `albedo` rotates with the body (base colour only).
  `shading` does not rotate. It is the lighting on a white version of the asset,
  stored linear and one stop down, so 50 % grey = no change. Draw it over albedo
  with `BlendMode.hardLight`: below 0.5 darkens (AO, shade), above 0.5 adds
  highlights. `shadow` is a soft black blob, centred on the ground point under the
  pivot. Draw it at the surface hit point found by the downward raycast.
  `blend` in the atlas JSON carries these modes.
- **Names:** `<world|common>_<category>_<name>[_<layer|state>][_<frame>]`,
  for example `common_payload_wood_box_07` or `common_payload_rubber_ball_shadow`.
- **Atlas JSON** (`hook_it_atlas/1`): `frames.<name>` has `x, y, w, h` (rect in the
  atlas), `offsetX/offsetY` + `sourceW/sourceH` (where the trimmed rect sits in the
  untrimmed canvas), `pivotX/pivotY` (source px), `pass`, `blend`, `angle_deg` or
  `scene_frame`. `meta` has `tier`, `scale`, `pxPerMetre`, `size`, `padding`, and
  `clips` (fps + ordered frame names) for animations. The sprite's size in metres
  is `sourceW / meta.pxPerMetre`.
- **Packing:** exact area-filter downscale in premultiplied alpha. Trim to the alpha
  bounds + 1 px transparent border. Bleed colour into transparent pixels, so
  bilinear filtering gives no dark fringes. Shelf-pack with 2 px padding into the
  smallest power-of-two page. Max 4096² for high, 2048² for standard and low.
- **Determinism:** no randomness, except one fixed-seed `random.Random(7)` for the
  cosmetic ice bubbles. The packer is byte-deterministic for the same renders.
  Cycles shadow renders matched byte for byte across runs. Eevee renders matched
  when re-run the same way, but can differ by a few levels between sessions or
  GPUs. Commit only the packed atlases, not the renders.
