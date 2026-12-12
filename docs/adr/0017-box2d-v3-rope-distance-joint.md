# ADR-0017: Native Box2D v3 backend; rope as a limited distance joint

- **Status:** Accepted — resolves ADR-0008
- **Date:** 2026-12-12
- **Deciders:** Dipu

## Context
The docs were written against the old pure-Dart Forge2D (a Box2D 2.x port). The pinned `forge2d` 0.15.3 / `flame_forge2d` 0.20.0 are different: they bind the **native Box2D v3** C library through FFI (WebAssembly on the web), built by Dart native-asset hooks. Box2D v3 changes several things the docs relied on:

- There is **no `RopeJoint`** (ADR-0008's first choice).
- The solver uses **sub-steps** (`subStepCount`, default 4) instead of velocity/position iterations.
- Contact and sensor events are **polled from the world after each step** (`world.contactEvents`, `world.sensorEvents`), not delivered through callbacks during the step.
- Building needs a C toolchain (Visual Studio Build Tools on Windows, clang/gcc on Linux, the NDK on Android, Xcode on Apple).

The M1 spike (`test/spikes/adr_0008_rope_test.dart`) checked the rope on this backend.

## Decision
- Keep `forge2d` 0.15.3 and `flame_forge2d` 0.20.0, pinned exactly.
- **Rope = one `DistanceJoint`** between the two rope ends with `enableSpring: true`, `hertz: 0` (no spring force), `enableLimit: true` and the range `[0, maxLength]`. This is a pure maximum-length constraint: slack when closer, taut at `maxLength`.
- **Reeling** shortens it each tick with `setLengthRange(min: 0, max: next)` and `length = next`, and wakes the payload.
- The DistanceJoint-recreate fallback in ADR-0008 is not needed.
- **Solver:** `kSubStepCount = 4` replaces `kVelocityIterations` / `kPositionIterations`. `LevelWorld` calls `physicsWorld.step(kFixedDt, subStepCount: kSubStepCount)` once per tick.
- **Contacts:** `LevelWorld` does not use `ContactEventsDispatcher` or `ContactCallbacks`. In `postStep` it reads `physicsWorld.contactEvents` / `sensorEvents` into `ContactLog`, sorts by entity id and processes them (AGENTS.md rule 3 is satisfied by construction).
- **Balloon lift** uses the native `gravityScale` (−0.35); no force workaround.

## Spike results (M1, Windows x64, native build)
| ADR-0008 check | Result |
|---|---|
| Rope goes slack inside `maxLength` | ✅ payload falls freely |
| Max length holds (iron, density 7.5) | ✅ ≤ `maxLength` + 0.05 m after 4 s of swinging |
| Mass ratio 1:150 (balloon vs iron) | ✅ stable, no NaN, settles |
| Reeling at 4 m/s | ✅ peak speed < 2 × `kReelSpeed` |
| Release keeps tangential velocity | ✅ within 0.05 m/s |
| Same run twice | ✅ bit-identical positions |

Still to tune in the sandbox: swing energy loss (damping) and how the throw feels.

## Consequences
- ✅ Real, maintained Box2D at native speed; Box2D v3 aims for cross-platform determinism, which helps ADR-0004 (still verified by outcome-based replays, not assumed).
- ✅ Post-step event polling fits the `ContactLog` design exactly.
- ⚠️ Every machine that runs `flutter test` (including CI) needs a C toolchain.
- ⚠️ Native worlds are not garbage collected: `LevelWorld` must `physicsWorld.destroy()` when a level is torn down, and headless replays must destroy each world.
- ⚠️ The old Box2D 2.x snippets in the docs are sketches; the real API is v3 (`createShape`, `castRayClosest`, `createDistanceJoint`).

## Alternatives considered
| Option | Why not |
|---|---|
| Pin an older pure-Dart Forge2D (2.x API) | Unmaintained, slower, no real `RopeJoint` advantage over a limited distance joint |
| Rigid `DistanceJoint` recreated when taut (ADR-0008 fallback) | More code and per-tick churn for the same behaviour |
| Chain of small bodies | Jitter, cost, stretch under heavy loads (rejected in ADR-0008) |
