# ADR-0022: Real-time 3D scene under the 2D game (flame_3d)

- **Status:** Accepted (supersedes the "no real-time 3D" part of ADR-0015)
- **Date:** 2026-12-24
- **Deciders:** project owner (asked for flame_3d and Blender assets)

## Context
ADR-0015 rejected `flame_3d` as experimental and pre-rendered the Blender models to sprites. The owner found the result flat and asked for real-time 3D. The physics is planar and deterministic, 60 levels have recorded solutions, and `flutter test` has no GPU, so whatever draws the scene must not touch the simulation and must be optional.

## Decision
**The simulation stays 2D (Forge2D). A second, read-only game draws it in 3D.**

1. `LevelSceneGame` (`lib/game3d/`, a `FlameGame3D`) sits in its own `GameWidget` under `HookItGame`. It reads component and body poses in `render`, after the 2D game has ticked, and never writes to them.
2. `HookItGame` keeps physics, input and the flat overlays (aim line, target markers, wind, water, fire, electricity, sparks, coach). While `scene3d` is on, components with a 3D model skip their sprites (`Scene3dHost`, `SceneArtRendering.hasSceneModel`).
3. **Off-axis camera** (`SceneCamera`): the play plane z = 0 always maps to the same rectangle as the 2D letterboxed camera, wherever the eye is. Touches, colliders and overlays stay exact while the eye leans towards the aim and shows depth.
4. **One material** (`shaders/scene.*`): key light, hemisphere ambient, one point light over the goal, planar shadows on the back wall. Models come from the existing `.blend` files through `tool/art/export_glb.py`, with procedural materials baked to one atlas (left half colour × AO, right half roughness/metal/emission masks). Level geometry is extruded from the level file.
5. **Fallback:** when Flutter GPU is missing, the scene fails to load, or graphics quality is Low, the sprites are drawn as before.
6. `flame_3d` is pinned to an exact version. Android sets `EnableFlutterGPU`, iOS `FLTEnableFlutterGPU`.

## Consequences
- Positive: real depth, light and shadows; replays and tests are unaffected; new models need no sprite rendering.
- Negative / costs: an experimental dependency, so upgrade it deliberately and re-check on a device. Two looks to keep working. The scene cannot be drawn in `flutter test`; the camera and lighting maths are tested, the picture is checked on a device.
- Shaders must be rebuilt with `dart run flame_3d:build_shaders` after an edit or a Flutter upgrade.
- Follow-ups: measure on a low-end phone and on iOS; decide whether Auto quality should pick sprites on weak devices.

## Alternatives considered
| Option | Why not |
|---|---|
| Rebuild the game as a `FlameGame3D` | Risks determinism, input and 60 replays for no visual gain |
| 3D physics | The puzzles are planar |
| Keep sprites only (ADR-0015) | The owner rejected the look |
