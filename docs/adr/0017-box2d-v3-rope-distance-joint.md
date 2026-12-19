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

## Findings during implementation
Added 2026-12-12 from WP C (hook and rope) and WP D (level factory and world rules). The decision above stands; these are API facts the code relies on.

| Finding | Consequence in the code |
|---|---|
| **Ray and overlap queries filter both ways**: a shape is found only if `shape.categoryBits & query.maskBits` and `shape.maskBits & query.categoryBits` are both non-zero. A shape with `maskBits == 0` is invisible to rays | Queries use `kQueryCategoryBits` (all bits). Ray-only shapes (anchors, handles, rope cutters) use `kCategoryQueryOnly` (0x8000, carried by no shape) as their mask: they collide with nothing yet rays find them (docs/04 §4) |
| **Rays hit sensor shapes** | Anchors are sensor circles and are still found by the hook ray; target, gear and zone sensors are kept out of the ray masks |
| **Destroying a body frees its joints** | `RopeController.joint` checks `joint.isValid` and returns `null` once Box2D has freed it; `SimulationRules` treats a vanished joint as `CutReason.payloadDestroyed` |
| **Joint limits have no force limit**, but the distance joint's motor does (`maxMotorForce`) | Heavy payloads (> `kMaxReelableMass`) are reeled by the motor, not by the limit (WP L). Shortening `maxLength` on a taut rope used to lift any payload (the old `distance − kReelSlack` floor equalled `maxLength − step` when taut). Now, while reeling a heavy payload, `maxLength` only takes in slack and the motor pulls at `−kReelSpeed` with `maxMotorForce = kMaxReelForce` (the weight of a 3 kg payload): it drags, never lifts. Chosen over a geometric "don't shorten if it raises the payload" rule, which would also forbid dragging whenever the rope is not horizontal |
| **Sensor events need `enableSensorEvents: true` on both shapes** (the sensor and the visitor) | Every payload shape, and every target, gear, zone, hazard and button sensor, sets it |
| **`gravityScale` is stored as a 32-bit float** | Reading it back doesn't equal the Dart `double` that was set; `WorldRules` compares zone gravity scales with the last value it set, not with the body's |
| **`RevoluteJoint.angle`** is body B's angle relative to body A (minus the reference angle, default 0), and the limits use the same measure | The lever's pivot body has rotation 0 and its arm starts at `restAngle`, so the joint angle equals the arm's world angle and the limits and trigger check use level angles directly |
| **Revolute joint limits are soft** (WP L): a rope reeled on a lever handle past the trigger angle drives the limit with the whole reel; the arm overshoots by several hundredths of a radian within a few ticks and, after ~25 ticks, spins loose | The rope controller takes a reel floor: on a lever handle it never reels below `LeverComponent.minRopeLengthFrom(endA)` (the closest the arc of the tip comes to the other rope end), so the rope never pulls the arm into its limit. Chosen over stopping the reel when the lever fires (would desync the rope state machine's `reeling` flag and still let a moving anchor overdrive the arm) and over a stronger limit or motor (still soft, tuning-dependent) |
| **Rays hit mechanism parts** once MECHANISM is in `kHookRayMask` (WP L), including button sensors and lever arms | `HookSweep` treats solid mechanism parts as solids (closed gates and platforms block the hook; an open gate has moved out of the ray) and skips mechanism sensors and shapes on a lever-arm body (`userData` is the HANDLE ref) |
| **No pulley joint** | `pulley` mechanisms are static stubs; a real pulley (two prismatic joints coupled each tick) is World 3 work |
| **No setter for a shape's tangent speed** in the binding | Conveyors set `SurfaceMaterial.tangentSpeed` at creation; `start` / `stop` links need a forge2d setter or a shape rebuild |
| **Hit events report approach speed, not impulse** | Barrels ignite when `mass × approachSpeed ≥ kBarrelTriggerImpulse` |
| **Shortening the limit keeps angular momentum, and nothing damps it** (WP O, play test): a payload reeled in mid-swing reaches `kMinRopeLength` at up to ~16–19 m/s across the rope, far above the ~6.3 m/s a 0.8 m pendulum needs to loop, and orbits the launcher (11 turns in 3 s) | A taut rope at `kMinRopeLength` brakes the payload's velocity across the rope, relative to end A, with an impulse each tick (`kReeledInDamping`, 8 /s), reeling or not; a slack rope or a longer rope is never braked. Chosen over damping only while reel is held (a player who lets go at the top still sees the orbit), over scaling the tangential speed while reeling (changes every swing-and-reel move in the recorded solutions), and over body `linearDamping` (would also slow the radial fall and free flight after release) |
| **Restitution mixes by max, and the binding exposes no mixing callback** (WP V, play test): a rubber ball (0.80) bounced at 0.80 off wood and stone too, so it settled in ~7 s from a 4 m drop. Native Box2D has `b2WorldDef.restitutionCallback` / `b2World_SetRestitutionCallback`, but forge2d 0.15.3 keeps them in its private `src/ffi` bindings: the public `WorldDef` has no callback, the world id is not public, the WASM backend has no equivalent, and Box2D documents the callback as called from a worker thread (a Dart `NativeCallable.isolateLocal` can't return a value from another thread) | The game keeps max and chooses per-shape values for it (docs/04 §5.1): each value is "the least this surface bounces on anything". The rubber ball drops to 0.45 (moderate on hard surfaces, settles in ~2 s); rubber solids stay at 0.70, so they are the bouncy surfaces for every payload, a wooden box included (w1_010). Chosen over a geometric-mean or min rule (needs the callback; would also make a box nearly dead on rubber, 0.32, and the ball dead on stone) and over a pair table in a callback (same blocker). Revisit if forge2d exposes the callback |
| **Box2D's own chain shapes make the end segments one-sided ghosts** | `chain` solids are built from one two-sided segment per pair of points |

## Alternatives considered
| Option | Why not |
|---|---|
| Pin an older pure-Dart Forge2D (2.x API) | Unmaintained, slower, no real `RopeJoint` advantage over a limited distance joint |
| Rigid `DistanceJoint` recreated when taut (ADR-0008 fallback) | More code and per-tick churn for the same behaviour |
| Chain of small bodies | Jitter, cost, stretch under heavy loads (rejected in ADR-0008) |
