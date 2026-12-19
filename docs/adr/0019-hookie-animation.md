# ADR-0019: Hookie animation as rendered sprite clips, not a Rive rig

- **Status:** Accepted
- **Date:** 2026-12-20
- **Deciders:** WP Y (spike), integrator

## Context
docs/14 §4 planned "Rive with rendered parts for Hookie (most clips), plus
rendered sprite sheets for 2–3 hero moments", to be re-evaluated after a
spike. Hookie has 12 clips (docs/08 §2, about 430 frames at 24 fps, aim_track
as 16 directions). The art is 3D-rendered with a fixed key light baked in
(ADR-0015), and the whole pipeline is scripted Blender Python → pack →
validate (tool/art). Only one Hookie is on screen at a time.

The spike (`spikes/rive/`, its own pubspec; the app does not depend on Rive)
ran a Flame 1.38.2 game that draws N = 1, 10, 50 instances in 96 × 96 px
boxes as: `sprite` (the `hookie_spike` idle_blink clip, one `drawImageRect`
each), `rive` (a vector-rig sample, `Zombie_Character.riv`, 16 KB) and
`parts` (an image-parts rig with embedded PNGs, `coyote.riv`, 1.2 MB, the
closest public sample to "rig from rendered parts"). Both `.riv` files are
example assets of the MIT-licensed `rive` package.

**Versions (2026-12-20).** `flame_rive` 1.11.2 is the newest release for
Flame 1.x (needs Flame ^1.38, Flutter ≥ 3.41, `rive` ^0.14.6;
2.0.0-dev.* needs Flame 2). `rive` 0.14.11 pins `rive_native` 0.1.11, the
C++ runtime over FFI (Android, iOS, desktop, and web via WASM). Inside Flame
it draws through `Factory.flutter` (Flutter canvas); the faster Rive
Renderer draws to its own texture and is not usable from a Flame `Canvas`.

**Measurements** (p50 ms per frame; FrameTiming build / raster, and Flame
render time inside build). Indicative only: Windows numbers are a fast
desktop GPU; Android numbers are the x86_64 emulator (API 36, 4 cores,
4 GB, GPU "emulation"), whose ~14 ms raster floor is the emulator, not the
app. No real low-tier phone was available.

| Scenario | Win build | Win raster | Win Flame render | Emu build | Emu raster | Emu Flame render |
|---|---|---|---|---|---|---|
| sprite × 1 | 0.25 | 0.89 | 0.04 | 1.91 | 13.7 | 0.09 |
| sprite × 10 | 0.25 | 0.97 | 0.06 | 1.67 | 14.2 | 0.12 |
| sprite × 50 | 0.32 | 1.17 | 0.14 | 1.60 | 14.8 | 0.21 |
| rive (vector) × 1 | 0.54 | 1.53 | 0.25 | 2.44 | 14.6 | 0.62 |
| rive (vector) × 10 | 3.51 | 8.12 | 2.22 | 10.4 | 57.5 | 6.14 |
| rive (vector) × 50 | 26.3 | 45.2 | 19.3 | 54.8 | 184 | 33.8 |
| parts (images) × 1 | 0.86 | 2.02 | 0.39 | 2.60 | 14.4 | 0.62 |
| parts (images) × 10 | 3.84 | 7.02 | 2.47 | 5.86 | 12.8 | 3.61 |
| parts (images) × 50 | 17.9 | 30.2 | 13.0 | 17.2 | 16.1 | 10.5 |

Rive update (state machine advance) at × 1: 0.1–0.3 ms vs 0.01–0.03 ms for a
sprite clip. Process RSS on Windows: 98 MB (sprites) → 106 MB (vector rig)
→ 124 MB (image rig, × 1).

**Size.** The release APK carries `librive_native.so` for every ABI
regardless of `--target-platform`, stored uncompressed: arm64 7.7 MB,
armeabi-v7a 6.7 MB, x86_64 8.1 MB (+22.5 MB in a universal APK; about
2.8 MB compressed per ABI in an AAB split), plus 86 KB of Dart.
For comparison, rendered clips from the spike atlas cost about 4.6 / 8.3 /
11.9 KB of PNG per frame (low / standard / high), so all ~430 frames are about
2.0 / 3.6 / 5.1 MB on disk and about 8 MB decoded at standard (14 MB at
high), inside the 25 MB common-atlas budget (docs/14 §6).

**Tooling.** `rive_native` downloads its native libraries from
`rive-flutter-artifacts.rive.app` during every clean CMake/Gradle build. On
Windows it runs the first `dart` on `PATH` and failed with an old standalone
Dart 3.4.1 ("Failed to run setup command. Exit code: 255") until the
Flutter-bundled Dart came first. Gradle warns that `rive_native` applies the
Kotlin Gradle Plugin, which Flutter is migrating away from. `.riv` files are
exported from the Rive editor (a hosted GUI tool); they cannot be rebuilt from
source in CI, only loaded.

## Decision
Hookie is animated with **rendered sprite clips for every clip** (the
existing `type: clip` path: Blender → `render_sprites.py` → `pack_atlases.py`
→ `clips` in the atlas JSON). No Rive rig, no hybrid. `rive`/`flame_rive`
are not added to the app. aim_track stays 16 rendered directions picked by
aim angle.

## Consequences
- Positive: one scripted, CI-checkable pipeline for all art; Hookie keeps the
  real 3D shading and the fixed baked light (ADR-0015) on every turn; the
  cheapest runtime (a sprite clip costs a sixth to a tenth of a Rive artboard per
  frame in Flame render time); no native plugin, no build-time download, no
  extra 2.8 MB per ABI; web stays plain Flutter.
- Negative / costs: about 2–5 MB of clip PNGs per tier and about 8 MB
  decoded at standard; no runtime blending between clips (cuts only) and
  aim tracking quantised to 16 directions; every new pose is a re-render.
- Follow-ups: load Hookie clips into the common atlas per screen (or a
  separate `hookie` atlas) so high tier stays inside budget; docs/08 §2 last
  line should point here instead of "decided in the M1 art spike".
- Revisit if: Hookie needs continuous blending or layered reactions that
  clips can't cover, the clip set outgrows the budget, or 2D UI motion
  (menus, rewards) wants vector animation. Then re-run `spikes/rive/` on a
  real low-tier phone first.

## Alternatives considered
| Option | Why not |
|---|---|
| Rive rig from rendered parts (the previous default) | Parts are 2D renders with baked light: rotating a part rotates its highlight and shadow, which fights ADR-0015, and turns beyond a few degrees need new part renders anyway. Rigging is a manual step in the hosted Rive editor, outside the scripted pipeline and not reproducible in CI. Runtime is fine for one Hookie (+0.3–0.6 ms build, +0.6–1.1 ms raster on desktop) but adds a native plugin (~2.8 MB per ABI compressed), a build-time network download and a Windows PATH trap, for no saving that matters (clips are ~3.6 MB at standard). |
| Hybrid (Rive for most clips, sprite sheets for 2–3 hero moments) | Pays both costs: two pipelines, two runtimes, and Hookie would look different (flat parts vs full renders) between clips. |
| Rive vector rig (redrawn Hookie) | Drops the 3D-rendered look (ADR-0015); the vector sample was the most expensive case (10 instances already 8 ms raster on desktop, 57 ms on the emulator). |
| Spine rig | Paid licence; `flame_spine` not evaluated; same baked-light problem as any 2D parts rig. |
