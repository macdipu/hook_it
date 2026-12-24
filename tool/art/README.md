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
bash tool/art/build_all.sh        # ~3 min: scene, models, 162 renders, 9 atlases, validation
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
  `MAT_pipe_green`, `MAT_hole`, `MAT_wicker`, `MAT_pad_glow`, and
  `MAT_steel_plate` (light brushed steel, half metallic, for the metal solid
  tile only; `MAT_steel_blue` stays on the launcher and mechanisms).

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

## Mechanisms, hazards and zones (WP AB)

Modelled in `build_models.py` under `art/props/` (docs/08 §3–§4); their extra
materials (`MAT_mech_*`, `MAT_water_*`) are made in the model script, so
`art/master_scene.blend` is not rebuilt. All frames are in the common atlas.

| Config | Frame(s) | Nominal size (m) | Runtime |
|---|---|---|---|
| `mechanism_lever_base` | `common_mechanism_lever_base` | 0.44 face-on | `LeverArt`: fixed at the pivot, turned back by the arm angle |
| `mechanism_lever_arm` | `common_mechanism_lever_arm` | 1.0 × 0.17 | `LeverArt`: 9-slice (`kLeverArmInsets`) from the pivot to the tip, turns with the arm body |
| `mechanism_lever_handle` | `common_mechanism_lever_handle` | r 0.2 | `LeverArt`: at the arm body origin (the tip) |
| `mechanism_gate` | `common_mechanism_gate` | 0.3 × 2.2 (vertical) | `SliceArt`: striped caps fixed (`kGateInsets`), panel stretched; a quarter turn for horizontal gates |
| `mechanism_platform` | `common_mechanism_platform` | 2.0 × 0.45 | `SliceArt`, deck tiled |
| `mechanism_button` | `common_mechanism_button_00` (up), `_01` (pressed) | 1.0 wide | `ButtonArt`: 9-slice across the sensor width, standing on its bottom edge |
| `mechanism_seesaw_plank` / `_pivot` | `common_mechanism_seesaw_plank`, `_pivot` | 3.0 × 0.33 / apex at origin | `SeesawArt`: fulcrum upright at the pivot, plank tiled and turned with the body |
| `mechanism_spring` | `common_mechanism_spring_00`..`_02` | 1.0 × 0.25 | `SpringArt`: after a fire shows `_02` and eases back to `_00` over `kSpringBounceSeconds` |
| `hazard_spikes` | `common_hazard_spikes` | 1.0 × 0.5, seamless | `SpikesArt`: whole tiles along the box; tall boxes (wall spikes) point left |
| `hazard_saw` | `common_hazard_saw` | r 0.5 face-on | `renderSaw`: scaled to `SawDef.radius`, spun at `kSawSpinRadPerSecond` |
| `hazard_electric_node` | `common_hazard_electric_node` | 0.26 | `ElectricArt`: emitters at both ends; the arc is drawn in code |
| `zone_water_surface` | `common_zone_water_surface` | exactly 1 m wide, 1 m periodic | `WaterArt`: tiled along the zone top, scrolled by `kWaterSurfaceScrollSpeed` |

- **Seamless strips:** the spike tile and water strip are periodic over
  exactly 1 m (4 spikes per metre; waves `sin(2πx)`), with geometry ending
  at x = ±0.5, so tiles meet on whole pixels in every tier.
- **Drawn in code:** water fill and caustic lines, wind streaks
  (`windStreaks`: golden-ratio lanes, drift from time, no randomness),
  electric arcs (`electricArcPoints`, shape fixed per flicker step) and
  fire (`FireArt`). Reduced motion freezes the cosmetic clock at 0, so all
  of them, and the saw spin, hold still.
- **Fallbacks:** without the atlas frames every component keeps its flat
  placeholder, except water (code-drawn wave line), wind, electric
  (emitters as dots) and fire, which need no frames.
- **Skipped:** conveyor and pulley (World 3; still placeholders) and the
  low-gravity zone.

To rebuild only these assets:

```bash
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py -- --only lever_base,lever_arm,lever_handle,gate,platform,button,seesaw_plank,seesaw_pivot,spring,spikes,saw,electric_node,water_surface
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config mechanism_gate   # one --config per asset
"$PY" tool/art/pack_atlases.py --atlas common   # needs every common render in art/out (run --all once)
"$PY" tool/art/validate_assets.py
```

## World 2 forest kit (WP AH)

Modelled in `build_models.py` (section "World 2 forest kit") under
`art/w2_forest/`, packed into their own atlas `w2_forest`
(`assets/images/w2_forest/<tier>/`), loaded only for forest levels. The
procedural materials (`MAT_forest_bark`, `_moss`, `_earth`, `_plank`,
`_leaf_0..2`, `_rope`, `_crack`) are made in the model script, so
`art/master_scene.blend` is not rebuilt.

| Config | Frame(s) | Nominal size (m) | Runtime |
|---|---|---|---|
| `w2_forest_solid_tile_log` | `w2_forest_solid_tile_log` | 1 m face, 0.3 deep | `SolidArt` for `wood` in forest levels (`kForestSolidTiles`) |
| `w2_forest_solid_tile_earth` | `w2_forest_solid_tile_earth` | 1 m face, 0.3 deep | `SolidArt` for `stone` in forest levels |
| `w2_forest_falling_platform` | `w2_forest_mechanism_falling_platform_00` (intact), `_01` (cracked) | 2.0 × 0.3 × 0.6 | `FallingPlatformArt`: tiled 9-slice, rope ends fixed (`kFallingPlatformInsets` 0.25 m) |
| `w2_forest_branch_limb` | `w2_forest_mechanism_branch_limb` | 1.0 long, r 0.085 → 0.05 | `BranchArt`: stretched root → tip, ends fixed (`kBranchLimbEndInset` 0.1 m), bent along an arc |
| `w2_forest_branch_root` | `w2_forest_mechanism_branch_root` | ~0.3 knot | `BranchArt`: at the root, not turned |
| `w2_forest_branch_tip` | `w2_forest_mechanism_branch_tip` | ~0.5 leaf cluster | `BranchArt`: at the tip, turned with the end direction |

- **Tiles:** same 1 m face and 0.3 m depth as the common tiles, so
  `kSolidTileInsets` applies. The moss / grass cap (`FOREST_CAP` 0.025 m
  on the front face plus the visible top face) sits inside the 0.1 m top
  border, so it is drawn once along the top of a solid, never down a wall.
- **Falling platform:** 8 planks of 0.25 m, so the 0.25 m 9-slice border
  cuts at a plank gap. The cracked frame sinks and turns each plank by
  fixed amounts (`FALLING_CRACK`) and shows a split in the beam; drops
  always exceed the corner lift, so both frames share one silhouette.
- **Branch:** the limb's thick end is at -X (the root). The knot and leaf
  cluster are centred on their pivots (root and tip).
- **Background:** drawn in code (`ThemeBackground`), no frames.

To rebuild only the forest kit:

```bash
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py -- --only forest_tile_log,forest_tile_earth,forest_falling_platform,forest_branch_limb,forest_branch_root,forest_branch_tip
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config w2_forest_solid_tile_log --config w2_forest_solid_tile_earth --config w2_forest_falling_platform --config w2_forest_branch_limb --config w2_forest_branch_root --config w2_forest_branch_tip
"$PY" tool/art/pack_atlases.py --atlas w2_forest   # only needs the w2_forest renders
"$PY" tool/art/validate_assets.py                   # after build_all.sh, or --skip-renders on a clean checkout
```

## World 3 factory kit (WP AO)

Modelled in `build_models.py` (section "World 3 factory kit") under
`art/w3_factory/`, packed into the atlas `w3_factory`, loaded only for factory
levels. Materials (`MAT_factory_*`) are made in the model script, so
`art/master_scene.blend` is not rebuilt.

| Config `w3_factory_…` | Frame(s) `w3_factory_…` | Nominal size (m) | Runtime |
|---|---|---|---|
| `solid_tile_plate` / `_brick` / `_crate` | same names | 1 m face, 0.3 deep | `SolidArt` for `metal` / `stone` / `wood` (`kFactorySolidTiles`) |
| `conveyor_belt` | `mechanism_conveyor_belt` | 1.0 long, cleat every 0.25 | `ConveyorArt`: scrolled along both runs |
| `conveyor_frame` | `mechanism_conveyor_frame` | 1.0 × 0.2 | `ConveyorArt`: panel between the runs |
| `conveyor_roller` | `mechanism_conveyor_roller` | r 0.2 face-on | `ConveyorArt`: scaled to half the conveyor height, turned |
| `conveyor_chevron` | `mechanism_conveyor_chevron_00` (dark), `_01` (lit) | 0.15 × 0.18 | `ConveyorArt`: direction lamps, mirrored for negative speed |
| `cog_body`, `cog_hub` | `mechanism_cog_body`, `_cog_hub` | root r 0.8 / r 0.22 | `CogArt`: scaled to the root circle; only the body turns |
| `cog_tooth` | `mechanism_cog_tooth` | 0.24 × 0.24 above the root | `CogArt`: scaled to the pitch, drawn `teeth` times |
| `pulley_platform` | `mechanism_pulley_platform` | 2.0 × 0.3 × 0.6 | `PulleyArt`: tiled 9-slice (`kPulleyPlatformInsets`) |
| `pulley_wheel`, `pulley_mount` | `mechanism_pulley_wheel`, `_pulley_mount` | r 0.3 / axle at the pivot | `PulleyArt`: sheave turned, strap fixed over it |
| `pulley_cable` | `mechanism_pulley_cable` | 1.0 long, twist every 0.125 | `PulleyArt`: scrolled with the trays |
| `barrier_node` | `hazard_barrier_node_00` (live), `_01` (off) | ~0.4, facing +X | `FactoryBarrierArt`: at both ends, turned to face each other |

- **Tile courses:** the part a 9-slice repeats (inside the 0.1 m borders) holds
  exactly 8 brick courses × 4 bricks, or 4 planks, so nothing is cut at a repeat.
- **No highlights on repeated or turning parts:** belt, panel, cleats and the
  cog's well have no specular, so repeats show no seams and no highlight turns
  with the wheel.
- **Changing a size** (`COG_ROOT_RADIUS`, `COG_TOOTH`, `CONVEYOR_ROLLER_RADIUS`,
  `CONVEYOR_BELT_PERIOD`, `PULLEY_WHEEL_RADIUS`) needs the matching constant in
  `render_constants.dart`; `factory_art_smoke_test.dart` checks most of them.

To rebuild only the factory kit:

```bash
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py -- --only factory_tile_plate   # comma-separated names
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --config w3_factory_solid_tile_plate   # one --config per asset
"$PY" tool/art/pack_atlases.py --atlas w3_factory   # only needs the w3_factory renders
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
