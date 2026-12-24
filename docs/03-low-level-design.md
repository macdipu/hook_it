# 03 — Low-Level Design

**Status:** Draft v1.0 · Read [02-high-level-design.md](02-high-level-design.md) first.

Code snippets are Dart sketches showing intent. Names and signatures are the contract; bodies are illustrative.

---

## 1. Simulation core (`lib/simulation/`)

Pure Dart. No Flame or Flutter imports, so it can be unit-tested with `dart test`.

### 1.1 Tick clock

```dart
const int kTicksPerSecond = 60;
const double kFixedDt = 1 / kTicksPerSecond;
const int kMaxStepsPerFrame = 5; // spiral-of-death guard

class TickClock {
  int tick = 0;
  double _accumulator = 0;

  /// Returns how many fixed steps to run this frame.
  int advance(double frameDt) {
    _accumulator += frameDt.clamp(0, 0.25);
    var steps = 0;
    while (_accumulator >= kFixedDt && steps < kMaxStepsPerFrame) {
      _accumulator -= kFixedDt;
      steps++;
    }
    if (steps == kMaxStepsPerFrame) _accumulator = 0; // drop backlog
    return steps;
  }

  double get alpha => _accumulator / kFixedDt; // for render interpolation
}
```

### 1.2 Commands

```dart
sealed class GameCommand {
  const GameCommand(this.tick);
  final int tick;
}
final class AimCommand extends GameCommand { const AimCommand(super.tick, this.angleRad); final double angleRad; }
final class FireCommand extends GameCommand { const FireCommand(super.tick, this.angleRad); final double angleRad; }
final class ReleaseCommand extends GameCommand { const ReleaseCommand(super.tick); }
final class ReelStartCommand extends GameCommand { const ReelStartCommand(super.tick); }
final class ReelStopCommand extends GameCommand { const ReelStopCommand(super.tick); }
```

- `AimCommand` is **not** recorded (it's cosmetic). Only state-changing commands go into the log.
- Angles are quantised to 0.001 rad before recording and applying, so replays match exactly.

### 1.3 Command log

```dart
final class CommandLog {
  CommandLog([Iterable<GameCommand> commands = const []]);
  void record(GameCommand c);                  // skips AimCommand; throws if c.tick < last tick
  List<GameCommand> get commands;              // in tick order
  List<GameCommand> forTick(int tick);
  int get moveCount;                           // one per FireCommand (ADR-0011)
  void clear();
  List<Map<String, Object?>> toJson();         // → the `commands` array only
  factory CommandLog.fromJson(Object? json);   // ← the `commands` array; re-quantises angles
}

final class Solution {                         // the whole solution file (05-level-format-spec.md §6)
  final String levelId, recordedWith;
  final SolutionExpectation expectation;       // expect: { result: won|failed, maxTick, moves }
  final List<GameCommand> commands;
  factory Solution.fromJson(Object? json);     // checks schemaVersion == kSolutionSchemaVersion (1)
  factory Solution.fromLog(CommandLog log, {required String levelId, required String recordedWith,
                           required SolutionExpectation expectation});
  CommandLog toLog();
  Map<String, Object?> toJson();
}
```

`CommandLog` is only the list of commands; it reads and writes the `commands` array. `Solution` wraps it with the file header (`schemaVersion`, `levelId`, `recordedWith`, `expect`). Both live in `lib/simulation/command_log.dart`. `SolutionResult.failed` exists for negative tests (05-level-format-spec.md §6).

### 1.4 Rope state machine

```
                     Fire→payload
        ┌──────────────────────────────────┐
        │                                  ▼
   ┌─────────┐  Fire(any)  ┌─────────┐  hit payload  ┌───────────┐
   │  Idle   │────────────►│ Firing  │──────────────►│ Tethered  │
   └─────────┘             └─────────┘               └───────────┘
        ▲   ▲   miss/range ─┘   │ hit handle              │   │ Fire→anchor (Retargeting)
        │   │                   ▼                         │   ▼
        │   │             ┌───────────┐                   │ ┌───────────┐  hit anchor  ┌──────────┐
        │   │             │ Mechanism │                   │ │Retargeting│─────────────►│ Anchored │
        │   │             └───────────┘                   │ └───────────┘              └──────────┘
        │   │                   │ Release / cut           │      │ miss → stay Tethered      │
        │   └───────────────────┴─────────────────────────┴──────┴─────── Release / cut ─────┘
        └── payload destroyed (rope auto-cut)
```

The diagram is simplified: firing from anchored or mechanism also goes to retargeting, and a miss returns to the phase it came from. The table below is authoritative.

```dart
enum RopePhase { idle, firing, retargeting, tethered, anchored, mechanism }

@immutable
final class RopeState {
  final RopePhase phase;
  final EntityRef? endA;     // launcher or anchor
  final EntityRef? endB;     // payload or mechanism handle
  final bool reeling;
  bool get isAttached;       // tethered | anchored | mechanism | retargeting
}

abstract interface class RopeRules {           // implemented by RopeStateMachine
  RopeState get state;
  RopeTransition onCommand(GameCommand cmd);   // AimCommand is ignored
  RopeTransition onHookHit(HitInfo hit);       // hit.kind: payload | anchor | handle | solid
  RopeTransition onHookMissed();               // max range, no hit
  RopeTransition onRopeCut(CutReason reason);  // hazard | payloadDestroyed | electricBarrier
  void reset();
}
```

The rope length is not part of the state: `CreateJoint` uses the current distance between the two end bodies, and `RopeController` owns the joint (§2.5).

`RopeTransition` is a small value object (`from`, `to`, and a list of `RopeEffect`s: `SpawnHook(angle)`, `DespawnHook`, `CreateJoint(endA, endB)`, `DestroyJoint`, `CountMove`, `PlaySfx(key)`). Effects run in list order; `RopeEffectRunner` applies them (§2.5). An event that does not apply to the current phase returns `RopeTransition.none` (no state change, no effects), and the game does not record the command. Keeping transitions pure means the full transition table can be unit-tested.

**Transition table (authoritative; `lib/simulation/rope_state_machine.dart`)**

| From | Event | Guard | To | Effects |
|---|---|---|---|---|
| idle | Fire | — | firing | CountMove, SpawnHook(angle) |
| firing | hit payload | — | tethered | DespawnHook, CreateJoint(launcher, payload) |
| firing | hit handle | — | mechanism | DespawnHook, CreateJoint(launcher, handle) |
| firing | hit anchor | — | idle | DespawnHook, sfx "clink" (nothing to carry) |
| firing | hit solid / max range | — | idle | DespawnHook, sfx "miss" |
| tethered / anchored / mechanism | Fire | — | retargeting | CountMove, SpawnHook(angle); remembers the phase to return to on a miss |
| retargeting | hit anchor | returning to tethered or anchored, and anchor ≠ current end A | anchored | DespawnHook, DestroyJoint, CreateJoint(anchor, held payload); reeling = false |
| retargeting | hit payload | payload ≠ held end B | tethered | DespawnHook, DestroyJoint (drops the held one), CreateJoint(launcher, new payload); reeling = false |
| retargeting | hit held payload / current anchor / any anchor from mechanism / handle / solid / max range | — | previous phase | DespawnHook (the move still counts; reeling unchanged) |
| firing / retargeting | Fire | — | same | ignored (one hook in flight at a time) |
| tethered / anchored / mechanism | Release | — | idle | DestroyJoint |
| retargeting | Release | — | idle | DespawnHook, DestroyJoint |
| tethered / anchored / mechanism | cut | — | idle | DestroyJoint, sfx "snap" |
| retargeting | cut | — | idle | DespawnHook, DestroyJoint, sfx "snap" |
| idle / firing | Release / cut / ReelStart / ReelStop | — | same | ignored |
| tethered / anchored / mechanism / retargeting | ReelStart / ReelStop | value changes | same | reeling = true / false |
| idle / tethered / anchored / mechanism | hook hit / max range | — | same | ignored (no hook in flight) |

Notes:
- **Every hook hit despawns the hook** before any joint effect.
- **Moves:** every accepted Fire emits `CountMove` then `SpawnHook`, hit or miss (ADR-0011).
- **Reeling** stops on a **successful retarget** (to an anchor or to a new payload): the retarget builds a new rope, so the player must press Reel again. A retarget **miss** keeps the old rope and keeps reeling. Release and cut reset reeling to `false` (decided 2026-12-12).
- **The held payload blocks shots.** The hook ray mask includes payloads, so a retargeting hook that meets the payload it is holding stops there and counts as a miss. This is an intended puzzle mechanic (07-level-design-guide.md §8).
- An anchor hit while retargeting from **mechanism** is a miss: a lever handle is never moved to an anchor.

While **retargeting**, the old rope stays attached and the hook in flight is a separate projectile. If it misses (or hits a handle or the payload already held), nothing changes except the move count. If it hits a different payload, the current one is released and the new one is tethered to the launcher.

### 1.5 Win evaluator

```dart
final class WinEvaluator implements WinRules {
  WinEvaluator(
    List<DeliveryRequirement> requirements,    // (payloadId | tag) → targetId
    {required Set<EntityId> requiredPayloads,  // losing one fails the attempt
     Map<EntityId, Set<String>> payloadTags = const {},
     this.settleTicks = kSettleTicks,          // 30 = 0.5 s
     this.settleSpeed = kSettleSpeed});        // 0.5 m/s

  /// Called once per tick in postStep with WorldRules.lastReport.
  WinStatus update(int tick, {required Iterable<PayloadInTarget> inTargets,   // (payloadId, targetId, speed)
                   Set<EntityId> destroyed = const {}, Set<EntityId> outOfBounds = const {}});
  WinStatus get status;
  void reset();
}

sealed class WinStatus {}
final class InProgress extends WinStatus {}
final class Won extends WinStatus { final int tick; }
final class Failed extends WinStatus { final FailReason reason; final EntityId payloadId; } // requiredPayloadDestroyed, outOfBounds
```

A payload counts as inside a target only if its centre is inside the target rectangle, the target accepts it, **and** its speed is below `settleSpeed`, for `settleTicks` ticks in a row. Leaving, speeding up or missing from one tick's report restarts that payload/target timer. The level is won on the first tick when every requirement is satisfied at once, each by a **different** payload. Fail checks run first: a lost required payload fails at once (destroyed before out-of-bounds, lowest id first). Once won or failed, the status sticks until `reset()`. With no requirements a level can never be won.

### 1.6 Star calculator

```dart
int calculateStars({required bool won, required int gearsCollected, required int gearsTotal,
                    required int moves, required int maxMoves}) {
  if (!won) return 0;
  var s = 1;
  if (gearsCollected == gearsTotal) s++;
  if (moves <= maxMoves) s++;
  return s;
}
```

---

## 2. Game runtime (`lib/game/`)

### 2.1 HookItGame

```dart
class HookItGame extends Forge2DGame<LevelWorld> {   // Forge2D handles collisions; no HasCollisionDetection
  HookItGame({required this.level, this.onEvent})
      : super(world: LevelWorld(), metersToPixels: 1,
              camera: CameraComponent.withFixedResolution(
                  width: level.world.width, height: level.world.height));

  final LevelDefinition level;
  final GameEventListener? onEvent;  // every GameEvent of every attempt → GameController
  late LevelEntities entities;       // per attempt
  late SimulationRules rules;        // per attempt
  late AimPreview aimPreview;
  late InputRouter input;

  int get tick;                      // world.clock.tick
  bool enqueue(GameCommand c);       // → rules.enqueue; false if the tick has passed
  void showAimHint(double angleRad); // aim line for kHintDisplaySeconds
  Future<void> resetLevel();         // fresh LevelWorld, rebuilt from the definition (§2.11)
  Future<void> destroy();            // stop for good; frees every native world
}
```

`onLoad` calls `_build(world)`: `LevelFactory().build(level, world)` → `LevelEntities`, then `SimulationRules(entities, world, onEvent)`, set as `world.rules`, then the visual components (`RopeRenderer`, `AimPreview`, `HookProjectile`, `InputRouter`). After a `Failed` status the game resets itself `kAutoResetDelay` (1 s) of ticks later. There is no replay mode inside `HookItGame`: headless replays use `replay()` (10-testing-strategy.md §2) and hints use the solution file directly (§5.2).

Note: with `withFixedResolution` set in world units, **1 world unit = 1 metre**, and the viewport letterboxes on non-9:16 screens. If the chosen Flame version scales sprites or text badly at that resolution, switch to a pixel resolution plus `camera.viewfinder.zoom = pixelsPerMetre`. Record the switch in ADR-0005.

### 2.2 LevelWorld (fixed step)

```dart
class LevelWorld extends Forge2DWorld {
  final TickClock clock = TickClock();
  TickRules rules;                  // SimulationRules in the game; NoTickRules in the sandbox
  int? debugTicksPerFrame;          // debug only: whole ticks per frame (0 = paused)

  @override
  void update(double dt) {
    final steps = debugTicksPerFrame ?? clock.advance(dt);
    for (var i = 0; i < steps; i++) stepOneTick();
    // Do NOT call super.update(dt): it would step physics again with a variable dt.
  }

  void stepOneTick() {              // the frame loop and headless replays share this
    final t = clock.tick;
    rules..applyCommands(t)          // 1. commands for this tick
         ..preStep(t);               // 2. movers, zones, reel, hook travel
    physicsWorld.step(kFixedDt, subStepCount: kSubStepCount);   // 3. physics (Box2D v3)
    rules.postStep(t);               // 4. contacts → hazards, gears, rope cut, win
    clock.tick++;
  }

  void destroyPhysics();            // frees the native Box2D world
}

abstract interface class TickRules {
  void applyCommands(int tick); void preStep(int tick); void postStep(int tick);
}
```

`SimulationRules` (`lib/game/simulation_rules.dart`) is the `TickRules` of one attempt. It owns the `CommandQueue`, the `RopeStateMachine`, `WorldRules`, the `WinEvaluator`, the `HookSweep`, the `RopeController`, the `HookProjectile`, a `RopeEffectRunner` and the attempt's `CommandLog`:

1. `applyCommands` drains the queue for the tick and feeds each command to the rope rules. Only accepted commands (a transition that is not `none`) are recorded, so `log.moveCount == moves`. After a win or fail, commands are drained and dropped.
2. `preStep` runs `worldRules.preStep` (movers, gates, electric barriers, zone forces), then `rope.tickReel()`, then advances the hook and feeds hits and misses to the rope rules.
3. `postStep` runs `worldRules.postStep` **first** (contacts, hazards, gears, barrels, out of bounds, targets), emits `GearCollected` / `PayloadLost`, cuts the rope if an end body was destroyed (`CutReason.payloadDestroyed`) or `rope.findCutter()` finds a cutter (electric → `electricBarrier`, otherwise `hazard`), then feeds `worldRules.lastReport` to the `WinEvaluator` and emits `LevelWon` / `LevelFailed`. Last, it flushes `visualEvents` (below).

`WorldRules` (`lib/game/world_rules.dart`) holds no commands and no rope logic; it is composed before the rope rules inside `SimulationRules`.

On the pinned `flame_forge2d` 0.20.0, `Forge2DWorld.update` only steps physics with the frame `dt` and dispatches contact callbacks; child components are updated separately by Flame's `updateTree`. So `LevelWorld.update` replaces it completely and never calls `super.update`. Contact events are read from `physicsWorld.contactEvents` in `postStep` instead (ADR-0017).

**Scripted movers** (saws, moving walls, platforms) are kinematic bodies. Their position is a function of `tick` (`pos = path.at(tick * kFixedDt)`), and velocity is set so contacts are correct. They never use `dt` directly. A cog is the same idea for rotation: its angle is a function of its running ticks. Pulley platforms are dynamic, coupled by joints (ADR-0021); a conveyor whose `running` changed rebuilds its shape in `MechanismComponent.preStep`.

### 2.3 Component catalogue

| Component | Body | Fixtures / filter | userData |
|---|---|---|---|
| `LauncherComponent` | static | none (rope end only) | `EntityRef(launcher, 'launcher')` |
| `HookProjectile` | none (sweep ray casts, §2.4) | — | — |
| `RopeController` + `RopeRenderer` | none (owns one `DistanceJoint`, §2.5) | — | — |
| `PayloadComponent` | dynamic | circle/box, cat=PAYLOAD | `EntityRef(payload, id)` |
| `AnchorComponent` | static (kinematic with `movement`) | small circle sensor, cat=ANCHOR, mask=QUERY_ONLY | `EntityRef(anchor, id)` |
| `TargetComponent` | static | sensor rectangle, cat=TARGET | `EntityRef(target, id)` |
| `HazardComponent` | static/kinematic | sensor (spikes, saw body) cat=HAZARD; fire cat=ZONE; saw/electric cutter cat=HAZARD_CUTTER | `EntityRef(hazard, id)` |
| `MechanismComponent` subclasses (lever, gate, platform, pulley, seesaw, spring, button, conveyor, fallingPlatform, branch, cog) | per kind (04-physics-spec.md §8.1–8.3) | parts cat=MECHANISM (branch limb cat=BRANCH); lever handle cat=HANDLE | `EntityRef(mechanism, id)`; lever arm/handle `EntityRef(handle, id)` |
| `GearComponent` | static | sensor circle cat=COLLECTIBLE | `EntityRef(gear, id)` |
| `ZoneComponent` | static | sensor rectangle cat=ZONE | `EntityRef(zone, id)` |
| `SolidComponent` | static | box / circle / poly / chain (two-sided segments), cat=SOLID | `EntityRef(solid, id)` |

`LevelFactory` (`lib/game/level_factory.dart`; it needs Forge2D, which `lib/levels/` must not import) creates every body **synchronously, in level-file order**, before the components mount (`PrebuiltBody`), so headless replays work without a mounted game. `build(level, world, {addComponents = true})` returns a `LevelEntities`: maps by id for every entity kind plus `launcherRef`, `deliveries`, `requiredPayloadIds`, `payloadTags` and `bodyOf(EntityRef)`. The launcher's id is always `'launcher'` (`LevelEntities.launcherId`).

Collision categories and masks are listed in [04-physics-spec.md](04-physics-spec.md) §4.

### 2.4 Hook projectile (sweep raycast)

The hook is **not** a physics body. `HookProjectile.preStep` calls `HookSweep.step(from, direction, travelled)` once per tick, which returns `HookFlying`, `HookHit(HitInfo)` or `HookMissed`. Each tick sweeps one segment of `kHookSpeed * kFixedDt` (shortened to the remaining range) and resolves it with ray casts using mask `kHookRayMask` (`PAYLOAD | ANCHOR | HANDLE | SOLID | MECHANISM`). Solid mechanism parts (closed gates, platforms, seesaw planks) block like solids; mechanism sensors (button plates) and lever arms are skipped, so only a lever's handle is hookable. An open gate has moved aside and blocks nothing. The first candidate in the segment wins:

1. **Centre ray:** every shape it hits. Nothing past the first solid on the centre ray counts.
2. **Payload magnet:** two extra rays offset by `kPayloadAssistRadius` (0.25 m) to each side of the centre ray. A payload one of them hits counts, unless a solid on that same side ray comes first. The magnet is therefore measured from the payload's **surface**, not its centre.
3. **Anchor magnet:** any anchor whose **centre** comes within `kAnchorAssistRadius` (0.45 m) of the segment.

Candidates sort by **distance along the ray, then solid first, then entity id**, so a solid wins a tie and blocks the shot, and the order never depends on query order. `AimPreview` calls `HookSweep.trace`, which repeats the same steps, so the aim line shows exactly what the hook will hit in an unchanged world.

- `kHookSpeed` = 30 m/s, so the hook crosses the screen in about 0.5 s. That's fast enough to feel instant and slow enough to see.
- Magnets make aiming forgiving and are applied the same way every time, so they stay deterministic.
- When the hook hits a payload, the rope attaches at the **payload's body origin** (its centre of mass), not the surface point. This avoids unwanted spin and keeps swings readable.
- The held payload is hookable too, so a retargeting shot that meets it is a miss (§1.4).

### 2.5 Rope controller and joint

```dart
class RopeController implements RopeEnds {
  RopeController(World world);
  bool reeling = false;                    // set by RopeEffectRunner from RopeState.reeling
  DistanceJoint? get joint;                // null once Box2D has freed it (joint.isValid == false)
  bool get isAttached;

  DistanceJoint attach(Body a, Body b);    // detach() first; maxLength = current distance,
                                           // clamped to [kMinRopeLength, kMaxRopeLength]
  void detach();                           // destroys the joint; clears reeling
  void tickReel();                         // preStep: maxLength -= kReelSpeed * kFixedDt, ≥ kMinRopeLength;
                                           // mass > kMaxReelableMass: maxLength only takes in slack; the joint motor (kMaxReelForce) drags, never lifts
  EntityRef? findCutter();                 // postStep: ray A→B against kRopeCutRayMask
}
```

The pinned backend (native Box2D v3) has no `RopeJoint`. The rope is one `DistanceJoint` built by `ropeJointDef` with `enableSpring: true`, `hertz: 0`, `enableLimit: true` and range `[0, maxLength]`, attached at both body origins; `setRopeMaxLength` calls `setLengthRange(min: 0, max: next)` and sets `length = next` (ADR-0017). Reeling never lets rope out and wakes both bodies. For a payload heavier than `kMaxReelableMass` the length limit only takes in slack (never below the current distance); the joint's motor reels instead (`motorSpeed = -kReelSpeed`, `maxMotorForce = kMaxReelForce`), so it drags the payload over a floor but never lifts it. The motor runs only while reeling and above the shortest allowed length (04-physics-spec.md §6, ADR-0017).

`RopeEffectRunner` (`lib/game/components/hook/rope_effect_runner.dart`) applies a `RopeTransition`'s effects in order: `SpawnHook` → `hook.launch(launcherPivot, angle)`, `DespawnHook` → `hook.despawn()`, `CreateJoint` → `rope.attach(bodyOf(endA), bodyOf(endB))` (skipped if either body is gone), `DestroyJoint` → `rope.detach()`; `CountMove` and `PlaySfx` go to `onOtherEffect`. Afterwards it sets `rope.reeling = rope.isAttached && transition.to.reeling`.

**Rope cut checks (post-step):** each tick, `SimulationRules` first checks whether the joint still exists: destroying a body frees its joints, so a destroyed end body cuts the rope (`CutReason.payloadDestroyed`). Then `findCutter()` ray casts the straight line between the rope ends against `HAZARD_CUTTER` (saws, live electric barriers). On a hit it calls `onRopeCut` with `electricBarrier` or `hazard`.

### 2.6 Rope rendering (visual only)

`RopeRenderer` runs a 12–16 point Verlet chain between the two rope ends:

- Endpoints are pinned to the body positions (interpolated with `clock.alpha`).
- Constraint length = `joint.maxLength / segments`, so the chain sags when slack and is straight when taut.
- 3 constraint iterations per frame. It has **no effect on physics** and can use variable `dt`.
- Drawn as a stroked `Path` with a skin texture (cosmetic).

### 2.7 Payload materials

```dart
enum PayloadKind { rubberBall, ironBall, woodBox, balloon, boomBarrel, iceBlock }

class PayloadSpec {
  final Shape shape; final double density, friction, restitution;
  final double gravityScale;     // balloon = -0.35
  final bool floats, metallic, flammable, fragileToSpikes, explosive;
}
const payloadSpecs = <PayloadKind, PayloadSpec>{ … }; // values in 04-physics-spec.md §5
```

Balloon lift: use the body's native `gravityScale` (−0.35, confirmed in Box2D v3).

Water buoyancy: for bodies overlapping a `WaterZone`, apply an upward force proportional to the submerged fraction (approximated from AABB overlap), plus linear drag. Wood: buoyancy 1.6× weight; iron: 0.3×.

### 2.8 Boom barrel

When a barrel is hit hard or touches fire:

- **Hit hard:** Box2D v3 reports a hit event with an approach speed. The barrel ignites when `mass × approachSpeed ≥ kBarrelTriggerImpulse` (an estimate of the impact impulse; contacts report no impulse directly).
- **Fire:** a fire hazard ignites explosive payloads and destroys flammable ones.

1. Mark it for destruction (never destroy bodies inside a contact callback).
2. In `postStep`, query the AABB of radius `kBlastRadius`. Apply impulse `kBlastImpulse * (1 - d/r)` along the direction from the barrel to each body centre.
3. Spawn particles, shake the camera, play the sound.

### 2.9 Contact handling

Box2D v3 reports contacts after the step. `WorldRules.postStep` copies `physicsWorld.contactEvents` (begin, end, hit with approach speed) and `sensorEvents` into `ContactLog`; components don't use `ContactCallbacks` (ADR-0017). It then processes the log in a fixed order: hazards → gears → barrel triggers → springs and buttons → blasts → destruction → levers and buttons fire links → out of bounds → target overlaps, and publishes the result as `lastReport` (`WorldTickReport`). `SimulationRules` then runs the rope-cut check and the win evaluation (§2.2). Never change the world inside callbacks.

- **Out of bounds:** a payload whose centre is more than `kOutOfBoundsMargin` outside the world rectangle is destroyed and reported in `outOfBounds`.
- **Targets** are checked from geometry, not sensor events: a payload counts when the target accepts it and its centre of mass is inside the rectangle.
- **Zones** apply their forces in `preStep` from geometry (overlap fraction or centre inside), so they never depend on when Box2D reports sensor events.

Iteration order must be deterministic: `ContactLog.drain()` sorts events by event type, then by the ordered entity pair, before processing.

### 2.10 Input router

```dart
class InputRouter extends PositionComponent with DragCallbacks, TapCallbacks {
  InputRouter({required enqueue, required currentTick, required isAttached, required launcherPivot,
               required minAngle, required maxAngle, canAim, onAim, …});
  void onDragStart(e)  { if (aimPointer != null || !canAim()) return; aimPointer = e.pointerId; aimAt(e.canvasPosition); }
  void onDragUpdate(e) { if (e.pointerId != aimPointer) return; finger += e.canvasDelta; movedPx = max(movedPx, |finger - start|); aimAt(finger); }
  void onDragEnd(e)    { if (e.pointerId != aimPointer) return; aimPointer = null;
                         if (movedPx >= kTapMaxMovePx && !cancelled) enqueue(FireCommand(currentTick() + 1, angle)); }
  void onDragCancel(e) { if (e.pointerId == aimPointer) aimPointer = null; super.onDragCancel(e); } // never fires
  void onTapUp(e)      { if (isTap && isAttached()) enqueue(ReleaseCommand(currentTick() + 1)); }
}
```

- Dragging aims, even while the rope is attached (that's how you retarget). `HookItGame` passes `canAim` = attempt in progress and no hook in flight (not `firing` or `retargeting`).
- A drag fires only if the finger moved at least `kTapMaxMovePx` (12 logical px) from where it went down; a press that barely moved never fires. Lifting within `kAimCancelRadius` (1 m) of the launcher cancels.
- **Only the first finger aims.** The router remembers the pointer of the drag that started aiming. Other fingers' drags are ignored, and only that pointer's lift can fire, so one drag enqueues at most one `FireCommand`.
- **A cancelled drag never fires** (the system took the pointer, e.g. the notification shade). Flame's `DragCallbacks.onDragCancel` forwards to `onDragEnd`, so the router forgets the aiming pointer *before* calling `super`, and hides the aim line. (Before this fix a cancel plus a new touch counted two moves for one swipe.)
- A **tap** (moved under `kTapMaxMovePx` and held under `kTapMaxDurationMs` = 250 ms) releases while the rope is attached (`retargeting` counts as attached).
- `aimAt` converts the finger to world metres through the camera, clamps the angle to the launcher arc, quantises it and reports it with `onAim(angle, clamped:)`; `HookItGame` updates `AimPreview`, the launcher turret and emits `AimChanged`.
- The reel button is a Flutter widget in the HUD: `GameplayBloc` calls `controller.reel(on: true/false)`.
- Commands are always scheduled for `tick + 1`, never the current tick, so live play and replay follow the same path.
- Headless replays (`replay()`, 10-testing-strategy.md §2) don't create an `InputRouter`; they queue the solution's commands directly.

### 2.11 Reset

`HookItGame.resetLevel()` builds a **fresh world** instead of clearing the old one:
1. Retire the old `LevelWorld`: its rules become `NoTickRules` and it stops ticking.
2. Create a new `LevelWorld` (new native Box2D world, `clock.tick = 0`) and set it as `game.world`.
3. `_build` it from the cached definition: new `LevelEntities`, new `SimulationRules` (new queue, log, `RopeStateMachine`, `WinEvaluator`), new visual components.
4. Emit `LevelReset`.

**Async destroy:** native worlds aren't garbage collected (ADR-0017). A retired world is destroyed (`destroyPhysics()`) only once Flame has removed it from the tree (`old.removed`). `HookItGame.destroy()` pauses the engine, waits one microtask turn so components still loading attach their prebuilt bodies, then destroys every retired world and the current one. `GameController.dispose()` awaits it.

Rebuilding from the definition (instead of restoring a snapshot) guarantees every attempt starts identically.

---

## 3. Level system (`lib/levels/`)

### 3.1 Models (freezed)

```dart
@freezed
class LevelDefinition with _$LevelDefinition {
  const factory LevelDefinition({
    required int schemaVersion, required String id, required String worldId, required int index,
    required String name, required WorldBounds world, required LauncherDef launcher,
    @Default([]) List<PayloadDef> payloads, @Default([]) List<AnchorDef> anchors,
    @Default([]) List<TargetDef> targets, @Default([]) List<SolidDef> solids,
    @Default([]) List<HazardDef> hazards, @Default([]) List<MechanismDef> mechanisms,
    @Default([]) List<GearDef> gears, @Default([]) List<ZoneDef> zones,
    required StarRules stars, TutorialDef? tutorial,
  }) = _LevelDefinition;
  factory LevelDefinition.fromJson(Map<String, dynamic> j) => _$LevelDefinitionFromJson(j);
}
```

Full schema: [05-level-format-spec.md](05-level-format-spec.md).

### 3.2 Pipeline

```
assets/levels/<worldId>/<levelId>.json → LevelRepository.load(id)       (AssetLevelRepository)
                     → LevelParser (schema migration by schemaVersion)
                     → LevelValidator (returns List<ValidationIssue>; any error → LevelLoadException)
                     → LevelDefinition
                     → LevelFactory.build(def, world) → LevelEntities   (lib/game/, §2.3)
```

`LevelRepository` has three methods: `manifest()`, `load(levelId)` and `loadSolution(levelId)` (the raw solution JSON or `null`; parse it with `Solution.fromJson`).

**Validator rules:** codes L000–L012, listed in [05-level-format-spec.md](05-level-format-spec.md) §4. Errors block loading and fail `tool/validate_levels.dart`. L009 and L010 need solution files and the simulation, so they are added as `LevelValidator(extraChecks: …)` by the tool (file and static checks) and by `flutter test test/replay` (the replay itself).

### 3.3 Level manifest

`assets/levels/manifest.json` lists worlds, level order, unlock requirements and asset theme. `LevelRepository` reads the manifest first. Level files are loaded lazily.

---

## 4. App layer (`lib/features/`, `lib/data/`)

### 4.1 Game bridge

```dart
// lib/game/hook_it_game_controller.dart — the contract the app codes against
abstract interface class HookItGameController {
  LevelDefinition get level;
  Game get game;                         // mounted in a GameWidget
  Stream<GameEvent> get events;          // in tick order
  void reel({required bool on});         // ReelStart/ReelStopCommand at tick + 1
  Future<void> reset();                  // HookItGame.resetLevel (§2.11)
  void pause(); void resume();
  Future<void> showHint();
  Future<void> dispose();                // stops the game, closes events, frees native worlds
}
typedef HookItGameControllerFactory = HookItGameController Function(LevelDefinition level);

// lib/game/render/game_presentation.dart — the game-side view of settings + cosmetics
@immutable class GamePresentation { ArtTier? artTier; bool reduceMotion; bool leftHanded; GameLoadout loadout; }
abstract interface class GamePresentationTarget { void applyPresentation(GamePresentation presentation); }

// lib/game/game_controller.dart — the real implementation
class GameController implements HookItGameController, GamePresentationTarget {
  GameController(this.level, {this.levels, GamePresentation presentation = const GamePresentation()});
  static HookItGameControllerFactory factory({LevelRepository? levels, GamePresentation Function()? presentation});
}

// lib/app/app_scope.dart
typedef GameControllerFactoryBuilder =
    HookItGameControllerFactory Function(GamePresentation Function() presentation);

// lib/simulation/game_events.dart
sealed class GameEvent {}
final class AimChanged extends GameEvent { final double angleRad; final EntityId? snapTarget; }
final class RopeChanged extends GameEvent { final RopePhase phase; }
final class MoveMade extends GameEvent { final int moves; }
final class GearCollected extends GameEvent { final int collected, total; }
final class PayloadLost extends GameEvent { final EntityId payloadId; final FailReason reason; }
final class LevelWon extends GameEvent { final int moves, gears, tick; }
final class LevelFailed extends GameEvent { final FailReason reason; final EntityId payloadId; } // auto-reset follows
final class LevelReset extends GameEvent {}
```

**Visual event channel (ADR-0018, `lib/game/events/`).** Separate from `GameEvent`s, `SimulationRules.visualEvents` (a `VisualEventBus`) carries sealed `VisualEvent`s with their tick: `HookFired`, `HookAttached`, `RopeRetargeted`, `RopeReleased`, `RopeCut`, `ShotMissed`, `GearPickedUp`. Rope events are mapped from each `RopeTransition` by `ropeVisualEvents`. Events are recorded during the tick and delivered synchronously, in order, at the end of `postStep`. With no listeners nothing is recorded. Nothing in the simulation reads the bus, so replays are unaffected. Only visual components listen, through the `ListensToVisualEvents` mixin.

`main.dart` gives `AppScope.controllerFactory` a `GameControllerFactoryBuilder`: `(presentation) => GameController.factory(levels: levels, presentation: presentation)`. `AppScope` calls it once with a reader that maps the current `SettingsCubit` and `CosmeticsCubit` state through `gamePresentationFrom` (`lib/features/gameplay/models/game_presentation_mapping.dart`), and provides the resulting `HookItGameControllerFactory`. Each controller reads the presentation when it is created. Tests inject a fake factory. The controller has no HUD notifier: the HUD reads only `GameplayState`.

A route-scoped `GameplayBloc` owns the controller for the life of the gameplay route (ADR-0014):

```dart
// events
sealed class GameplayEvent {}
final class GameplayStarted extends GameplayEvent { final String levelId; }
final class GameEventReceived extends GameplayEvent { final GameEvent event; } // from the Flame game
final class ReelPressed extends GameplayEvent {}
final class ReelReleased extends GameplayEvent {}
final class ResetPressed extends GameplayEvent {}
final class HintPressed extends GameplayEvent {}
final class PauseToggled extends GameplayEvent {}
final class HintAdRequested extends GameplayEvent {}      // the player chose the rewarded ad in the hint prompt
final class HintPromptDismissed extends GameplayEvent {}  // cancel, or read the "no ad" message
final class PresentationChanged extends GameplayEvent { final GamePresentation presentation; }

// state (freezed)
enum GameplayStatus { loading, playing, paused, won, failed, error }
@freezed
abstract class GameplayState with _$GameplayState {
  const factory GameplayState({
    @Default(GameplayStatus.loading) GameplayStatus status,
    @Default('') String levelId, @Default('') String levelName,
    @Default(RopePhase.idle) RopePhase rope,
    @Default(0) int moves, @Default(0) int maxMoves,
    @Default(0) int gears, @Default(0) int gearsTotal,
    @Default(1) int attempt, @Default(0) int hintsUsed,   // per route; kept across resets
    @Default(HintPrompt.none) HintPrompt hintPrompt,       // none | needCoinsOrAd | adUnavailable
    LevelResult? result, @Default(0) int previousStars,
    @Default(CoinReward.none) CoinReward reward, String? error,
  }) = _GameplayState;
  bool get withinMoveLimit;              // moves <= maxMoves
  bool get canReel;                      // playing and rope is tethered | anchored | mechanism
  bool get nextHintFree;                 // hintsUsed < kFreeHintsPerLevel (1)
}

class GameplayBloc extends Bloc<GameplayEvent, GameplayState> {
  GameplayBloc({required LevelRepository levels, required HookItGameControllerFactory controllerFactory,
                required ProgressCubit progress, required WalletCubit wallet, required AnalyticsService analytics,
                required AdsService ads, DateTime Function()? now});
  // GameplayStarted (droppable): load level, create controller, subscribe to controller.events
  // GameEventReceived (sequential): MoveMade → moves, GearCollected → gears, RopeChanged → rope,
  //   LevelWon → stars + LevelResult + CoinReward, ProgressCubit.recordResult, WalletCubit.earnReward → won,
  //   LevelFailed → failed, LevelReset → attempt + 1, counters cleared, playing
  // ReelPressed → controller.reel(on: true) only if state.canReel; ReelReleased → reel(on: false)
  // ResetPressed (droppable): resume if paused, await controller.reset(); state changes on LevelReset
  // HintPressed (droppable): only while playing and no prompt is open. Free if nextHintFree, else
  //   WalletCubit.spendCoins(kHintCoinPrice, 'hint'); too few coins → hintPrompt = needCoinsOrAd (09 §4)
  // HintAdRequested (droppable): AdsService.showRewarded('extra_hint'); rewarded → hint, else adUnavailable
  // HintPromptDismissed: hintPrompt = none
  // PresentationChanged: if the controller is a GamePresentationTarget → applyPresentation(presentation)
  // every hint given: controller.showHint(), hintsUsed + 1, analytics hint_used {source: free | coins | ad}
  // PauseToggled: controller.pause()/resume()
  HookItGameController? get controller;  // null until loaded
}
```

Rules:
- The bloc **sends commands to** the game; it never changes bodies.
- HUD widgets use `BlocSelector` on `GameplayState` for fine-grained rebuilds (moves, gears and rope phase change often). They never read the controller or the game directly.
- **Settings and cosmetics reach the game** as a `GamePresentation` (art tier from Graphics quality, reduce motion, left-handed, the equipped `GameLoadout`). `lib/game` may not import `lib/data` (16-coding-standards.md §2), so the mapping from `Settings` and `CosmeticLoadout` lives in `lib/features/gameplay/models/game_presentation_mapping.dart`. The controller gets the presentation when it is created (factory builder above).
- Later changes go UI → `PresentationChanged` → `GameplayBloc` → `GamePresentationTarget.applyPresentation` → `HookItGame.presentation`. `GameplayScreen` listens to `SettingsCubit` and `CosmeticsCubit` and adds the event. `GamePresentationTarget` is kept apart from the frozen controller contract; the bloc checks for it with `is`.
- Only visual code reads the presentation, so replays don't depend on it. A changed art tier applies from the next level (the loaded atlas is kept). The feedback effects in `lib/game/fx/` read `reduceMotion` (08-art-and-audio.md §6). The loadout is read once per level by `HookItGame` and `LevelSceneGame` (08-art-and-audio.md §6).
- Planned: inside `HookItGame`, a `FlameMultiBlocProvider` component (holding `CosmeticsCubit` and `SettingsCubit`) wraps only the **visual layer**. `RopeRenderer`, the `LauncherSkin` and `ScreenShake` read them with `FlameBlocListenable`/`FlameBlocReader`. Physics components are added outside this provider (see 15-project-setup.md §7). Not built yet: no game component uses `flame_bloc` so far.

**Blocs and cubits as built.** App-wide: `AppCubit`, `SettingsCubit`, `WalletCubit`, `ProgressCubit`, `CosmeticsCubit` (`lib/app_state/`). Route-scoped: only `GameplayBloc`. There is **no `WorldMapBloc`, `LevelCompleteCubit` or `ShopBloc`** (ADR-0014's catalogue planned them):
- World map and level select gate worlds and levels with pure getters on `ProgressState` (`isWorldUnlocked`: total stars ≥ `unlockStars`; `isLevelUnlocked`: first level of an unlocked world, or the previous level completed).
- Level Complete gets its data through the route: `GameplayScreen` pushes `/play/:levelId/complete` with a `LevelCompleteData` in `extra` (result, `CoinReward`, max moves, gears total, previous stars, next level id).
- The shop is not built (Home shows "coming soon").

### 4.2 Screens and routes

| Route | Screen | Notes |
|---|---|---|
| `/` | HomeScreen | Play, Shop (not wired yet), Settings, coin balance |
| `/worlds` | WorldMapScreen | Star gates |
| `/worlds/:worldId` | LevelSelectScreen | Tiles with stars |
| `/play/:levelId` | GameplayScreen | `GameWidget` + HUD overlay; provides `GameplayBloc` |
| `/play/:levelId/complete` | LevelCompleteScreen | Stars, coins, next / retry; data via `extra` |
| `/shop` | ShopScreen | Cosmetics — **not built yet** |
| `/settings` | SettingsScreen | Audio, haptics, reduce motion, left-hand mode, graphics quality; the language row shows English only (picker not wired) |
| `/debug/sandbox` | SandboxScreen | Physics sandbox; `DEBUG_TOOLS` only |
| `/debug/editor` | LevelEditorScreen | `DEBUG_TOOLS` only — **not built yet** |

All routes are sub-routes of `/` (URLs unchanged), so `go` to any location, including a deep link, builds Home beneath it and the system back never closes the app early. Gameplay intercepts the system back (`PopScope`) and goes to its world's level select; "Levels" on Level complete and in the pause menu do the same (`context.goToLevelSelect`), leaving the stack Home > World map > Level select.

### 4.3 Persistence models

```dart
@freezed class LevelResult with _$LevelResult {
  const factory LevelResult({required String levelId, required int stars, required int bestMoves,
    required bool allGears, required DateTime completedAt}) = _LevelResult; … }

@freezed class PlayerProgress with _$PlayerProgress {
  const factory PlayerProgress({@Default({}) Map<String, LevelResult> results,
    @Default(0) int coins, @Default({}) Set<String> ownedCosmetics,
    @Default(CosmeticLoadout()) CosmeticLoadout loadout,
    @Default(1) int schemaVersion}) = _PlayerProgress; … }
```

```dart
// Exposed to UI via ProgressCubit / WalletCubit / CosmeticsCubit (ADR-0014)
abstract interface class ProgressRepository {
  Future<PlayerProgress> load();                                // corrupted data is backed up and replaced
  Future<PlayerProgress> saveResult(LevelResult r);             // keeps best stars, fewest moves, allGears once true
  Future<PlayerProgress> addCoins(int amount, CoinSource source);
  Future<PlayerProgress?> spendCoins(int amount, String reason); // e.g. 'hint'; null (no write) if too poor
  Future<PlayerProgress?> purchase(String itemId, int price);   // spend + grant in one write; null if too poor or owned
  Future<PlayerProgress> saveLoadout(CosmeticLoadout loadout);
}
```

Every write returns the new `PlayerProgress`, so cubits emit from it. `spendCoins` exists for paid hints (09-economy-and-monetization.md §4) but nothing calls it yet. `WalletCubit.spend(itemId, price)` goes through `purchase`.

Stored as one JSON blob under key `progress.v1` (`PrefsProgressRepository`); a corrupted blob is kept under `progress.corrupt.<epochMs>`. Every save is a full write; the data is small (under 50 KB).

---

## 5. Sequence diagrams

### 5.1 Grab → retarget → release → win

```
Player      InputRouter     CommandQueue   LevelWorld(tick)   RopeSM      RopeController   WinEvaluator   Controller/UI
  │ drag+lift   │                │               │               │              │               │              │
  │────────────►│ Fire(t+1, θ)   │               │               │              │               │              │
  │             │───────────────►│               │               │              │               │              │
  │             │                │ drain(t+1)    │               │              │               │              │
  │             │                │──────────────►│ onCommand     │              │               │              │
  │             │                │               │──────────────►│ →firing      │               │              │
  │             │                │               │ hook sweeps… hit payload     │               │              │
  │             │                │               │──────────────►│ →tethered    │ attach(L,P)   │              │
  │ drag+lift at anchor          │               │               │──────────────►│               │              │
  │────────────►│ Fire           │──────────────►│──────────────►│ →retargeting │               │              │
  │             │                │               │ hook hits anchor             │               │              │
  │             │                │               │──────────────►│ →anchored    │ detach; attach(A,P)          │
  │ tap         │ Release        │──────────────►│──────────────►│ →idle        │ detach        │              │
  │             │                │               │ payload flies, enters target sensor, settles 0.5 s           │
  │             │                │               │───────────────────────────────────────────────►│ Won          │
  │             │                │               │                                               │─────────────►│ LevelWon
```

### 5.2 Hint playback

1. The player taps Hint and watches a rewarded ad (after the first free hint per level).
2. The controller loads `assets/solutions/<worldId>/<levelId>.solution.json` and creates `ReplayDriver` in **ghost mode**: a separate, invisible `HookItGame` instance runs headless up to the first `FireCommand`.
3. The HUD shows a dotted aim line at that angle plus a hand animation. The player's own game state is not touched.

(MVP fallback: show the first command's aim angle directly from the solution file. No ghost simulation needed.)

**As built (fallback):** `GameController.showHint()` loads the solution once through `LevelRepository.loadSolution` and parses it with `Solution.fromJson`. It takes the fire command after the moves made in this attempt (`fires[min(moves, fires.length - 1)]`) and calls `HookItGame.showAimHint(angle)`, which shows the aim line for `kHintDisplaySeconds` (3 s) or until the player aims. No ghost game and no hand animation. Paying for the hint (first free, then coins or a rewarded ad) happens in `GameplayBloc` before it calls `showHint()` (§4.1, 09-economy-and-monetization.md §4). Without a repository, a solution file or a fire command, it does nothing.

---

## 6. Error handling

| Failure | Handling |
|---|---|
| Level JSON invalid | Validator lists the issues; release build shows "Level unavailable" and logs to Crashlytics |
| Missing asset | Placeholder sprite and a warning log |
| Physics instability (NaN position) | Detect in `postStep`, auto-reset the level, log telemetry `physics_nan` |
| Payload stuck (asleep, not in target, no rope, 8 s) | Pulse the reset button in the HUD (soft hint) |
| Progress load corrupted | Back up the raw string to `progress.corrupt.<ts>` and start fresh with a migration attempt |

## 7. Debug tooling (`DEBUG_TOOLS=true`)

- Forge2D debug draw (bodies, joints, AABBs, contact points).
- Tick counter, FPS and body count overlay.
- **Record solution:** saves the current `CommandLog` as `<levelId>.solution.json` to app documents. Share it with adb pull.
- **Level editor:** drag entities, edit properties, snap to a 0.25 m grid, export JSON to the clipboard or a file.
- Slow motion (0.25×) and single-tick step buttons. These change only how many ticks run per frame, never `kFixedDt`.
- **Sandbox** (`/debug/sandbox`, `assets/levels/sandbox.json`, 10 × 17.78 m): every payload kind (p1–p6), three anchors, a lever and gate, a basket, a gear, and a pulley, a cog and a conveyor (started by the lever). The launcher sits mid-left at (1.2, 9.4) and aims −150..100° (up at the anchors, down at the shelf), so it has clear shots at p1–p5, a1–a3 and the lever handle.
