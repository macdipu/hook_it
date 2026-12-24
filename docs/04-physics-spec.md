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
| PAYLOAD | 0x0002 | SOLID, PAYLOAD, MECHANISM, HAZARD, TARGET(sensor), COLLECTIBLE(sensor), ZONE(sensor), BRANCH |
| ANCHOR | 0x0004 | — (raycast only; mask = QUERY_ONLY) |
| HANDLE | 0x0008 | — (raycast only; mask = QUERY_ONLY) |
| TARGET | 0x0010 | PAYLOAD (sensor) |
| HAZARD (spikes, saw body) | 0x0020 | PAYLOAD (sensor) |
| HAZARD_CUTTER (saw, electric) | 0x0040 | — (rope raycast only; mask = QUERY_ONLY) |
| COLLECTIBLE | 0x0080 | PAYLOAD (sensor) |
| MECHANISM | 0x0100 | SOLID, PAYLOAD, MECHANISM (button plates: PAYLOAD, sensor); a falling platform once it falls: PAYLOAD only (`kMaskFallingPlatform`); pulley platforms: PAYLOAD only (`kMaskPulleyPlatform`) |
| ZONE (water, wind, low gravity, fire) | 0x0200 | PAYLOAD (sensor) |
| BRANCH (branch limbs) | 0x0400 | PAYLOAD only (`kMaskBranch`); not in any ray mask, so the hook passes through the limb |
| QUERY_ONLY | 0x8000 | no shape carries it; used only as a mask |

Values live in `lib/core/constants/collision_categories.dart`.

Hook raycast mask (`kHookRayMask`): `PAYLOAD | ANCHOR | HANDLE | SOLID | MECHANISM`. Solids and solid mechanism parts (closed gates, platforms, seesaw planks, springs, conveyors, pulley platforms, cogs) block the shot; a gate that has slid open is out of the ray and no longer blocks. `HookSweep` skips two kinds of MECHANISM shape: sensors (button plates) and lever arms (shapes on a body whose `userData` is a HANDLE ref), so only a lever's handle is hookable. Branch limbs are in BRANCH, outside the ray mask; a branch's hookable tip is an ANCHOR shape (§8.2, ADR-0020). A falling platform is MECHANISM, so it blocks like a solid, static or falling. The held payload is hookable too, so it blocks retargeting shots (03-low-level-design.md §1.4). `AimPreview` uses the same sweep, so it shows the same blocking.
Rope-cut raycast mask (`kRopeCutRayMask`): `HAZARD_CUTTER`.

**Query filter rule (Box2D v3).** A query finds a shape only when `shape.categoryBits & query.maskBits` **and** `shape.maskBits & query.categoryBits` are both non-zero. So:
- Every gameplay query uses `categoryBits = kQueryCategoryBits` (all bits set) and one of the ray masks above.
- A shape with `maskBits == 0` is invisible to rays. Shapes that must collide with nothing but still be found by rays (anchors, handles, cutters) use `kCategoryQueryOnly` as their mask: no shape carries that bit, so they never collide, yet queries still see them.
- Rays also hit **sensor** shapes. Anchors are sensor circles; target, gear and zone sensors stay out of the ray masks.
- An electric barrier switches off by changing its filter between steps, so the rope ray stops seeing it.

## 5. Material table (starting values — tune in the M2 sandbox)

| Payload | Shape | Size (m) | Density | Friction | Restitution | Gravity scale | Notes |
|---|---|---|---|---|---|---|---|
| Rubber ball | circle | r 0.35 | 1.0 | 0.6 | 0.45 | 1.0 | bullet; bounces 0.70 on rubber solids (§5.1) |
| Iron ball | circle | r 0.40 | 7.5 | 0.5 | 0.10 | 1.0 | metallic; mass above reel limit |
| Wooden box | box | 0.8 × 0.8 | 0.6 | 0.8 | 0.15 | 1.0 | floats |
| Balloon | circle | r 0.40 | 0.05 | 0.2 | 0.30 | −0.35 | linear damping 1.5; pops |
| Boom barrel | box (rounded) | 0.7 × 0.9 | 1.2 | 0.6 | 0.10 | 1.0 | explosive |
| Ice block | box | 0.8 × 0.8 | 0.9 | 0.02 | 0.05 | 1.0 | melts: scale −20%/s in fire (post-MVP; not built) |

### 5.1 Restitution mixing

Box2D v3 mixes the restitution of a contact by **max**: a pair bounces like the bouncier of its two surfaces. The game keeps that rule and chooses the per-shape values for it (ADR-0017 findings). Each value means "the least this surface bounces on anything":
- **Rubber solids** (`kRubberRestitution` 0.70) are the bouncy surfaces. Every payload bounces off them at 0.70 or more, including a wooden box (the w1_010 bank shot).
- **The rubber ball** (0.45) bounces moderately off hard surfaces (wood, stone, metal, ice): it rises to about 20 % of its drop height and settles within about 2 s. On a rubber solid it bounces at 0.70 (about 50 %).
- **Hard pairs** (wood, metal, stone, ice with a non-rubber payload) keep the payload's own small value (≤ 0.15) and barely bounce.

| Pair restitution (max) | wood 0.10 | metal 0.05 | stone 0 | ice 0.02 | rubber 0.70 |
|---|---|---|---|---|---|
| Rubber ball 0.45 | 0.45 | 0.45 | 0.45 | 0.45 | 0.70 |
| Wooden box 0.15 | 0.15 | 0.15 | 0.15 | 0.15 | 0.70 |
| Iron ball 0.10 | 0.10 | 0.10 | 0.10 | 0.10 | 0.70 |
| Balloon 0.30 | 0.30 | 0.30 | 0.30 | 0.30 | 0.70 |

Impacts slower than `WorldDef.restitutionThreshold` (1 m/s, the Box2D default) never bounce. Rejected rules: geometric mean √(a·b) makes a wooden box nearly dead on rubber (0.32) and a rubber ball dead on stone (0); min makes rubber solids dead for every hard payload. Both need a world restitution callback, which forge2d 0.15.3 does not expose (ADR-0017 findings).

## 6. Hook and rope constants

| Constant | Value | Meaning |
|---|---|---|
| `kHookSpeed` | 30 m/s | Projectile travel speed |
| `kMaxRopeLength` | 12 m | Range and maximum joint length |
| `kMinRopeLength` | 0.8 m | Reel stops here |
| `kReelSpeed` | 4 m/s | Rate at which `maxLength` shrinks |
| `kMaxReelableMass` | 3.0 kg | Heavier payloads can't be lifted, only dragged. While reeling one, `maxLength` only takes in slack (never below the current distance), and the rope joint's motor reels at `kReelSpeed` with at most `kMaxReelForce` (ADR-0017) |
| `kMaxReelForce` | 30 N (`kMaxReelableMass × kGravity`) | Force limit of the reel motor on heavy payloads: it drags them over a floor but can never lift them. The motor is on only while reeling a heavy payload and above the shortest allowed length |
| `kReeledInDamping` | 8 /s | A taut rope at `kMinRopeLength` (reeling or not) brakes the payload's velocity across the rope, relative to the launcher or anchor end: an impulse each tick that leaves `exp(-kReeledInDamping × kFixedDt)` of it. Reeling keeps the payload's angular momentum, so a payload reeled in mid-swing reaches 0.8 m at up to ~16 m/s; without the brake it orbits the launcher forever. Along the rope nothing changes, so the payload settles under the launcher (ADR-0017) |
| `kReeledInTautSlack` | 0.05 m | The brake acts only while the ends are at least `kMinRopeLength − kReeledInTautSlack` apart (a slack rope never brakes) |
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
| `kBarrelTriggerImpulse` | 6 N·s, compared with `mass × approachSpeed` of a Box2D hit event (v3 reports speed, not impulse) |
| `kBlastRadius` | 3 m |
| `kBlastImpulse` | 18 N·s at the centre, linear falloff |
| Wind zone | constant force `strength × mass` in the zone direction; MVP 4–12 N/kg |
| Water | buoyancy = submerged fraction × weight × material buoyancy factor (floating 1.6, metallic 0.3, other 0.8); drag force `drag × mass × submerged fraction` against the velocity (zone `drag`, default 2.0) |
| Low gravity zone | multiplies a payload's gravity scale by the zone's `gravityScale` while its centre is inside |
| Spring | when a payload starts touching it, impulse = `power` along the pad normal; cooldown `kSpringCooldownTicks` (10) |
| Fire | destroys flammable payloads (wood box, balloon) and ignites explosive ones (barrel). Ice does **not** melt yet (post-MVP) |
| Spikes, saw | destroy any payload that enters the sensor |
| Out of bounds | a payload whose centre is more than `kOutOfBoundsMargin` outside the world is destroyed and reported; a required one fails the level |

### 8.1 Mechanisms (as built)

All mechanism behaviour runs inside fixed ticks (`preStep` and `postStep` of `WorldRules`). Angles in level files are degrees, 0 = +x, positive = clockwise.

| Mechanism | Physics | Behaviour |
|---|---|---|
| Lever | Dynamic arm on a revolute joint around `position`, limited to the range between `restAngle` and `triggerAngle`; `gravityScale` 0 | The arm's **body origin is the handle tip** (`handleLength` from the pivot), so a rope (attached at body origins) pulls at the tip. A weak motor at zero speed (`kLeverHoldTorque`) holds it until the rope pulls. Its links fire **once**, when the joint angle is within `kLeverTriggerTolerance` (0.05 rad) of, or past, `triggerAngle`. **Reel floor:** reeling a rope on the handle never shortens it below `LeverComponent.minRopeLengthFrom(endA)`, the distance from the other rope end to the closest point of the arc the tip can reach. So the arm stops at its limit and stays there while reel is held; reeling past it would drive the soft Box2D limit with the whole reel and the arm would spin loose (ADR-0017). The handle is a small circle in HANDLE (ray only); the arm is MECHANISM but the hook ignores it |
| Gate | Kinematic box | Moves between closed (`position`) and open (`position + openOffset`) at `speed` m/s, landing exactly on the goal. `open` / `close` / `toggle` change the goal |
| Platform | Kinematic box | Follows its `movement` path (below). A `triggered` platform only counts ticks while started: `start` runs it, `stop` pauses it, `toggle` flips |
| Movement (anchors, saws, platforms) | Kinematic | **Constant speed** along the polyline, a pure function of the tick. `period` (s) is one full cycle: `pingpong` goes first → last → first; `loop` goes through every point and back to the first along a closing segment. `phase` is a **fraction of the period** (0.5 = half a cycle in). Modes are `loop` and `pingpong` only; there is no `once` |
| Seesaw | Dynamic plank on a revolute joint at the world point `pivot` | — |
| Spring | Static pad `kSpringPadWidth × kSpringPadHeight`, rotated by `angle` | Impulse along the pad normal (up at angle 0), then cooldown |
| Button | Static sensor rectangle (MECHANISM) | Pressed while the total mass of payloads on it is ≥ `massThreshold`. Pressing fires its links; **releasing fires the opposite actions** (`open` ↔ `close`, `start` ↔ `stop`, `toggle` again), so a gate stays open only while the plate is held down |
| Conveyor, pulley, cog | — | World 3: see §8.3 |

Hazards and targets:
- **Electric barrier:** a segment in HAZARD_CUTTER. Without `period` it is always live. With `period` (s) it is live for the first `onTicks` ticks of every period; `onTicks` defaults to **half the period** in ticks.
- **Target:** a static sensor rectangle. A payload counts only if the target **accepts** it (id or `tag:<tag>`; an empty `accepts` accepts all) and its **centre of mass** is inside the rectangle.
- **Chain solids** are built from one **two-sided** segment per pair of points, so every listed segment is solid (Box2D's own chain shapes make the end segments one-sided ghosts).

### 8.2 World 2 mechanisms (as built, ADR-0020)

| Mechanism | Physics | Behaviour |
|---|---|---|
| Falling platform | Static box `size`, centred on `position`, rotated by `angle`; MECHANISM | A payload's first `ContactBegan` with it (contact log, `postStep`) records the touch tick `T`. In the `postStep` of tick `T + round(fallDelay × 60)` it turns **dynamic** (`kMechanismDensity`) and its mask becomes PAYLOAD only, so it drops through solids and leaves the level; a payload riding it falls with it and lands on whatever is below. `fallDelay` 0 falls in the touch tick. When its centre is more than `kOutOfBoundsMargin` outside the world it is destroyed; it is not a payload, so that is not a fail. The hook ray treats it as a solid, static or falling. A reset builds a fresh world, so it is static again |
| Branch | Static root body at `position`, turned to the rest `angle`; dynamic limb (`kBranchDensity` × `length` × `kBranchThickness`, so a 2 m limb is 3.2 kg) on a revolute joint with a spring (`stiffness` Hz, `damping` ratio) toward the rest angle; limb `gravityScale` 0 | The limb's **body origin is the tip**, so a rope hangs from the tip and the hook's anchor magnet aims at it. The tip is a ray-only ANCHOR circle (`kBranchTipRadius`) with ref `anchor:<branchId>`, so the rope rules treat it as an anchor: retargeting a held payload to it gives `anchored`; a fire from idle clinks. The limb is BRANCH (payloads land on it and bend it; the hook passes through). Box2D's joint spring acts on the limb alone, so the bend scales with the load: a steady 20 N at the tip of a default 2 m branch bends it about 0.2 rad; heavier payloads bend it more. **Break:** with `breakForce`, after each step `WorldRules` reads the joint's constraint force; above `breakForce` it destroys the joint (in `postStep`, never in a callback), sets the limb's `gravityScale` to 1 and clears the tip's mask (no longer hookable). A rope hanging from it is cut (`onRopeCut`, sound `snap`, visual `RopeCut`). Transients raise the hinge force: a sudden load overshoots to about 1.6× its static force at damping 0.5, and a swing adds the centripetal pull, so set `breakForce` with margin. A broken limb whose centre leaves the world is destroyed (not a fail) |

`postStep` order (WorldRules): … springs, buttons and falling-platform touches → blasts → destruction → levers and buttons → **falling platforms fall, branches break** → out of bounds (payloads, then falling platforms and broken limbs) → targets. `WorldTickReport.fallingPlatforms` and `.brokenBranches` list the ids of the tick, in file order; `SimulationRules` (and the sandbox rules) cut a rope hanging from a broken branch right after `WorldRules.postStep`, before the hazard rope-cut check.

### 8.3 World 3 mechanisms (as built, ADR-0021)

| Mechanism | Physics | Behaviour |
|---|---|---|
| Pulley | Two dynamic boxes (`kPulleyPlatformDensity`, `gravityScale` 0, fixed rotation) on vertical prismatic joints, coupled by a hidden shapeless rocker (`kPulleyRockerMass`) | B's displacement = −`ratio` × A's; A stops at ±`travel` from its start (B at ±`ratio` × `travel`). The side with the larger weight (× `ratio` for B) sinks. Differences below `kPulleyHoldForce` (0.5 N) don't move it. The faster platform is braked to `kPulleyMaxSpeed` (1.5 m/s). Platforms touch **payloads only**: they pass through solids, so keep the travel clear. No links |
| Conveyor | Static box; its surface carries payloads at `speed` m/s, positive toward **+x** on the top face (Box2D `tangentSpeed` = −`speed`, because y is down) | `running` (default `true`) is the start state; `start` / `stop` / `toggle` change it (`open` / `close` are ignored). A change rebuilds the shape in the next `preStep` and wakes payloads on it. A stopped belt is a plain box |
| Cog | Kinematic: hub circle (75 % of `radius`) + one trapezoid per tooth, tips at `radius`; tooth 0 starts at +x | Angle = `speed` × running ticks / 60, positive = clockwise; loads never slow it. `start` / `stop` / `toggle` as for the conveyor; a stopped cog holds its angle and later carries on. Pushes payloads with unlimited force; harmless; blocks the hook |

Measured (1.6 × 0.25 m platforms, `ratio` 1, `travel` 2, payloads placed at rest):

| A / B | Ticks to sink 0.5 / 1 / 1.5 / 2 m |
|---|---|
| Iron ball / wooden box | 30 / 50 / 70 / 90 (1.5 m/s from about tick 15) |
| Iron ball / barrel | 32 / 52 / 72 / 92 |
| Wooden box / empty | 63 / 89 / 109 / 129 |
| Barrel / wooden box | 70 / 99 / 122 / 142 |
| Ice block / wooden box | 103 / 146 / 180 / 208 |
| Rubber ball / wooden box, balloon / empty | never moves (balanced) |

A payload riding up hops about 0.1 m when the pulley reaches its end. On a belt, **boxes, barrels and ice reach the belt speed** (a box after about 0.3 s at 2 m/s; ice after 1.8 s), but **balls started from rest roll at one third of it** (0.66 m/s on a 2 m/s belt). An 8-tooth, 1 m cog carries a payload dropped on its top over the side in about 1.6–2.4 s at 45°/s; from 180°/s it throws them, with landing points that vary a lot. Gaps of a 4-tooth cog can catch a payload and send it the other way.

## 9. Sandbox scene (milestone M1 deliverable)

A debug level `sandbox.json` with one payload of each kind, three anchors, a lever, a water zone, a wind zone, a barrel, a falling platform above the basket and a branch on the right wall (`breakForce` 50 N, so a heavy payload swinging from it can snap it), a pulley, a cog and a conveyor that the lever starts. Sliders in the debug overlay change constants live. Tuned values get copied back into this document and into the constants files.
