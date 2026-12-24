# ADR-0015: 3D-rendered look on 2D physics ("2.5D")

- **Status:** Accepted; real-time 3D is now used, see [ADR-0022](0022-realtime-3d-scene.md) (the sprites remain as its fallback)
- **Date:** 2026-12-12

## Context
The game should look like a polished commercial title, with 3D-looking objects and rich animation, not flat clip-art. The puzzles are planar, though, and Forge2D is a 2D engine. Real-time 3D in Flutter is still experimental (`flame_3d`, Flutter GPU) and would mean rewriting physics and tooling, or changing engine (Unity/Godot).

## Decision
**Gameplay stays 2D (Forge2D). Visuals are made in 3D and rendered as 2D assets**, with real-time lighting tricks on top:

1. **Modelled in Blender.** Every payload, prop, mechanism, the launcher and Hookie are 3D models with PBR or stylised toon materials.
2. **Pre-rendered to sprites** with an orthographic camera at a fixed slight top-down tilt (about 15°) and consistent key-light direction (top-left).
3. **Rotating objects keep correct lighting** through layered sprites:
   - `albedo` layer (texture/detail) rotates with the body,
   - `shading` layer (ambient occlusion, highlight, rim light) does **not** rotate,
   - `shadow` blob is drawn on the ground below, offset by the light direction.
   Boxes and barrels can instead use **pre-rendered rotation frames** (32–64 angles) when layering looks wrong.
4. **Optional normal-mapped lighting** (M9+/post-MVP): sprites with normal maps lit by a `FragmentProgram` shader, so explosions, fire and the hook spark light up nearby objects. Ships only if it stays within the frame budget on the reference device.
5. **Character animation:** Hookie rendered from Blender as sprite sheets (24 fps, about 12 clips), or rigged in **Rive/Spine** using 3D-rendered parts. Decide in the M1 art spike based on file size and blending needs.
6. **Depth and atmosphere:** 3–4 parallax background layers rendered from 3D scenes (with depth of field on far layers), foreground silhouettes, light shafts, ambient particles (dust, leaves, steam).
7. **Juice:** squash and stretch on impacts, camera shake, hit-stop (2–4 frames) on big impacts, trails, screen-space glow on targets.

## Consequences
- ✅ Looks 3D at the cost of 2D: stable physics, simple puzzles, good battery life.
- ✅ Blender scenes can be reused for store screenshots, the trailer and the app icon.
- ⚠️ Bigger art workload and asset size. Budgets: AAB ≤ 120 MB, with world packs delivered via Play Asset Delivery (`fast-follow`) once that's exceeded.
- ⚠️ Needs an export pipeline (Blender script → PNG frames → atlas packer). Automate it in M1.
- ⚠️ A fixed camera tilt must be consistent across all assets, or objects won't look like they're in the same world.

## Alternatives considered
| Option | Why not |
|---|---|
| Real-time 3D (`flame_3d` / Flutter GPU) | Experimental; 3D physics unnecessary for planar puzzles; large risk |
| Unity / Godot 3D | Engine switch; loses Flutter shell; rewrite of all docs and plans |
| Flat 2D vector art | Doesn't meet the "real game" visual bar |
