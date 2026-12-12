# 04 — Physics Specification

All constants live in `lib/core/constants/physics_constants.dart` and `gameplay_constants.dart`. Change them only together with a replay-test run (see 10-testing-strategy.md).

## 1. Units and coordinate system

| Quantity | Unit |
|---|---|
| Length | metre (m) — 1 world unit |
| Mass | kilogram (kg), derived from density × area |
| Time | second (s); simulation time = tick × `kFixedDt` |
| Angle | radian; 0 = +x (right), positive = clockwise (y points down, as in Flame) |

- **Design viewport:** 10 m wide × 17.78 m tall (9:16 portrait). Levels may set a different `world` size, but should keep a 9:16 ratio unless the camera pans (post-MVP).
- Origin (0,0) is the **top-left** of the level. +y is down.
- Typical object size is 0.5–1.2 m. Box2D is stable for objects between 0.1 m and 10 m; avoid anything smaller than 0.1 m.

## 2. Simulation step

| Setting | Value |
|---|---|
| Ticks per second | 60 |
| `kFixedDt` | 1/60 s |
| Solver sub-steps (`kSubStepCount`) | 4 (Box2D v3 has no velocity/position iterations; ADR-0017) |
| Max steps per frame | 5 |
| Gravity | (0, 10) m/s² |
| Sleep | enabled (default thresholds) |
| Continuous collision (bullet) | on for payloads with radius < 0.4 m |

## 3. Determinism rules

1. Physics always steps with `kFixedDt`, never with frame `dt`.
2. Commands are applied at the start of a tick before stepping, and stored with their tick number.
3. Aim angles are quantised to 0.001 rad.
4. Kinematic movers are functions of tick.
5. No randomness in gameplay. Cosmetic randomness (particles) uses a separate `Random` and must never touch bodies.
6. Entities are created in a fixed order (the order in the level file). Contact events are sorted before processing.
7. Never change bodies inside contact callbacks.
8. Same build + same device architecture ⇒ the same result, guaranteed. Results across architectures (ARM vs x86 emulator) are **expected** to match but are not guaranteed. Solutions get a tolerance check (the payload still lands in the target), not a bit-exact comparison.

## 4. Collision filtering

| Category | Bit | Collides with |
|---|---|---|
| SOLID | 0x0001 | PAYLOAD, MECHANISM |
| PAYLOAD | 0x0002 | SOLID, PAYLOAD, MECHANISM, HAZARD, TARGET(sensor), COLLECTIBLE(sensor), ZONE(sensor) |
| ANCHOR | 0x0004 | — (raycast only) |
| HANDLE | 0x0008 | — (raycast only) |
| TARGET | 0x0010 | PAYLOAD (sensor) |
| HAZARD | 0x0020 | PAYLOAD |
| HAZARD_CUTTER | 0x0040 | — (rope raycast only) |
| COLLECTIBLE | 0x0080 | PAYLOAD (sensor) |
| MECHANISM | 0x0100 | SOLID, PAYLOAD, MECHANISM |
| ZONE (water, wind, fire) | 0x0200 | PAYLOAD (sensor) |

Hook raycast mask: `PAYLOAD | ANCHOR | HANDLE | SOLID` (solid blocks the shot).
Rope-cut raycast mask: `HAZARD_CUTTER`.

## 5. Material table (starting values — tune in the M2 sandbox)

| Payload | Shape | Size (m) | Density | Friction | Restitution | Gravity scale | Notes |
|---|---|---|---|---|---|---|---|
| Rubber ball | circle | r 0.35 | 1.0 | 0.6 | 0.80 | 1.0 | bullet |
| Iron ball | circle | r 0.40 | 7.5 | 0.5 | 0.10 | 1.0 | metallic; mass above reel limit |
| Wooden box | box | 0.8 × 0.8 | 0.6 | 0.8 | 0.15 | 1.0 | floats |
| Balloon | circle | r 0.40 | 0.05 | 0.2 | 0.30 | −0.35 | linear damping 1.5; pops |
| Boom barrel | box (rounded) | 0.7 × 0.9 | 1.2 | 0.6 | 0.10 | 1.0 | explosive |
| Ice block | box | 0.8 × 0.8 | 0.9 | 0.02 | 0.05 | 1.0 | melts: scale −20%/s in fire |

## 6. Hook and rope constants

| Constant | Value | Meaning |
|---|---|---|
| `kHookSpeed` | 30 m/s | Projectile travel speed |
| `kMaxRopeLength` | 12 m | Range and maximum joint length |
| `kMinRopeLength` | 0.8 m | Reel stops here |
| `kReelSpeed` | 4 m/s | Rate at which `maxLength` shrinks |
| `kMaxReelableMass` | 3.0 kg | Heavier payloads can't be lifted, only dragged |
| `kReelSlack` | 0.2 m | Allowed slack for heavy payloads |
| `kAnchorAssistRadius` | 0.45 m | Aim magnetism toward anchors |
| `kPayloadAssistRadius` | 0.25 m | Aim magnetism toward payloads |
| `kRopeVisualSegments` | 14 | Verlet points |

## 7. Win and fail constants

| Constant | Value |
|---|---|
| `kSettleTicks` | 30 (0.5 s) |
| `kSettleSpeed` | 0.5 m/s |
| `kOutOfBoundsMargin` | 2 m beyond the world rectangle |
| `kAutoResetDelay` | 1.0 s |
| `kStuckHintSeconds` | 8 s |

## 8. Interactions

| Constant | Value |
|---|---|
| `kBarrelTriggerImpulse` | 6 N·s |
| `kBlastRadius` | 3 m |
| `kBlastImpulse` | 18 N·s at the centre, linear falloff |
| Wind zone | constant force `strength × mass` in the zone direction; MVP 4–12 N/kg |
| Water | buoyancy = submerged fraction × weight × material buoyancy factor; linear drag 2.0 |
| Spring | on contact, impulse = `power` along the spring normal; cooldown 10 ticks |

## 9. Sandbox scene (milestone M1 deliverable)

A debug level `sandbox.json` with one payload of each kind, three anchors, a lever, a water zone, a wind zone and a barrel. Sliders in the debug overlay change constants live. Tuned values get copied back into this document and into the constants files.
