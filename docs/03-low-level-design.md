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
class CommandLog {
  final List<GameCommand> _commands = [];
  void record(GameCommand c) => _commands.add(c);
  List<GameCommand> forTick(int tick) => …;   // commands are ordered by tick
  int get moveCount => _commands.whereType<FireCommand>().length;
  Map<String, dynamic> toJson();               // → solution file format (05-level-format-spec.md §6)
  factory CommandLog.fromJson(Map<String, dynamic> json);
}
```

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

```dart
enum RopePhase { idle, firing, retargeting, tethered, anchored, mechanism }

@immutable
class RopeState {
  final RopePhase phase;
  final EntityId? endA;      // launcher or anchor id
  final EntityId? endB;      // payload or mechanism handle id
  final double maxLength;    // metres
  final bool reeling;
  …
}

class RopeStateMachine {
  RopeState state = RopeState.idle();

  /// Pure transition function; side effects are applied by RopeController.
  RopeTransition onCommand(GameCommand cmd);
  RopeTransition onHookHit(HitInfo hit);     // hit.kind: payload | anchor | handle | solid
  RopeTransition onHookMissed();
  RopeTransition onRopeCut(CutReason reason); // hazard, payload destroyed, electric barrier
}
```

`RopeTransition` is a small value object (`from`, `to`, and a list of `RopeEffect`s: `createJoint`, `destroyJoint`, `spawnHook`, `despawnHook`, `playSfx`). Keeping transitions pure means the full transition table can be unit-tested.

**Transition table (authoritative)**

| From | Event | Guard | To | Effects |
|---|---|---|---|---|
| idle | Fire | — | firing | spawnHook(launcher, angle), moves++ |
| firing | hit payload | — | tethered | createJoint(launcher, payload, len=dist) |
| firing | hit handle | — | mechanism | createJoint(launcher, handle, len=dist) |
| firing | hit anchor | — | idle | sfx "clink" (nothing to carry) |
| firing | hit solid / max range | — | idle | despawnHook, sfx "miss" |
| tethered | Fire | — | retargeting | spawnHook(launcher, angle), moves++ (what it hits is only known on hit) |
| retargeting | hit anchor | — | anchored | despawnHook, destroyJoint(launcher), createJoint(anchor, payload, len=dist) |
| retargeting | hit payload | payload ≠ current | tethered | despawnHook, destroyJoint (release current), createJoint(launcher, new payload, len=dist) |
| retargeting | hit current payload / handle / solid / max range | — | tethered | despawnHook (move still counted) |
| tethered / anchored / mechanism | Release | — | idle | destroyJoint |
| any attached | cut | — | idle | destroyJoint, sfx "snap" |
| tethered / mechanism | ReelStart / ReelStop | — | same | reeling = true/false |
| anchored | ReelStart | — | anchored | reeling = true (shortens the swing radius; allowed) |

While **retargeting**, the payload stays tethered to the launcher. The hook shown in flight is a second visual projectile. If it misses (or hits a handle or the payload already held), nothing changes except the move count. If it hits a different payload, the current one is released and the new one is tethered.

### 1.5 Win evaluator

```dart
class WinEvaluator {
  WinEvaluator(this.requirements, {this.settleTicks = 30}); // 0.5 s
  final List<DeliveryRequirement> requirements;             // payloadId|tag → targetId
  final Map<String, int> _insideSince = {};

  /// Called every tick with the current overlap set from target sensors.
  WinStatus update(int tick, Set<(String payloadId, String targetId)> overlaps, Set<String> destroyed);
}

sealed class WinStatus {}
final class InProgress extends WinStatus {}
final class Won extends WinStatus { final int tick; }
final class Failed extends WinStatus { final FailReason reason; } // requiredPayloadDestroyed, outOfBounds
```

A payload counts as inside a target only if its centre is inside the target sensor **and** its speed is below `kSettleSpeed` (0.5 m/s), for `settleTicks` ticks in a row.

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
class HookItGame extends Forge2DGame {   // Forge2D handles collisions; no HasCollisionDetection
  HookItGame({required this.level, required this.events, this.replay})
      : super(world: LevelWorld(level), gravity: Vector2(0, kGravity),
              camera: CameraComponent.withFixedResolution(
                  width: level.world.width, height: level.world.height));

  final LevelDefinition level;
  final GameEventSink events;      // bridge → Flutter
  final CommandLog? replay;        // non-null = replay mode (hints, tests)
  final commandQueue = CommandQueue();

  void enqueue(GameCommand c);     // called by InputRouter / controller
  Future<void> resetLevel();       // rebuilds the world from the definition
}
```

Note: with `withFixedResolution` set in world units, **1 world unit = 1 metre**, and the viewport letterboxes on non-9:16 screens. If the chosen Flame version scales sprites or text badly at that resolution, switch to a pixel resolution plus `camera.viewfinder.zoom = pixelsPerMetre`. Record the switch in ADR-0005.

### 2.2 LevelWorld (fixed step)

```dart
class LevelWorld extends Forge2DWorld {
  final clock = TickClock();
  late final SimulationRules rules; // rope, hazards, win, gears

  @override
  void update(double dt) {
    final steps = clock.advance(dt);
    for (var i = 0; i < steps; i++) {
      final t = clock.tick;
      for (final c in game.commandQueue.drain(t)) rules.apply(c);  // 1. commands
      rules.preStep(t);                                            // 2. hook travel, reel, scripted movers
      physicsWorld.step(kFixedDt, subStepCount: kSubStepCount);   // 3. physics (Box2D v3)
      rules.postStep(t);                                           // 4. contacts → hazards, gears, win
      clock.tick++;
    }
    // Do NOT call super.update(dt): it would step physics again with a variable dt.
    // Still update child components for visuals:
    updateChildrenVisuals(dt, clock.alpha);
  }
}
```

On the pinned `flame_forge2d` 0.20.0, `Forge2DWorld.update` only steps physics with the frame `dt` and dispatches contact callbacks; child components are updated separately by Flame's `updateTree`. So `LevelWorld.update` replaces it completely and never calls `super.update`. Contact events are read from `physicsWorld.contactEvents` in `postStep` instead (ADR-0017).

**Scripted movers** (saws, moving walls, platforms) are kinematic bodies. Their position is a function of `tick` (`pos = path.at(tick * kFixedDt)`), and velocity is set so contacts are correct. They never use `dt` directly.

### 2.3 Component catalogue

| Component | Body | Fixtures / filter | userData |
|---|---|---|---|
| `LauncherComponent` | static | none (rope end only) | `EntityRef(launcher)` |
| `HookProjectile` | none (raycast-driven) | — | — |
| `RopeComponent` | none (owns a `RopeJoint`) | — | — |
| `PayloadComponent` | dynamic | circle/box, cat=PAYLOAD | `EntityRef(payload, id, material)` |
| `AnchorComponent` | static | small circle sensor, cat=ANCHOR | `EntityRef(anchor, id)` |
| `TargetComponent` | static | sensor polygon, cat=TARGET | `EntityRef(target, id, accepts)` |
| `HazardComponent` | static/kinematic | sensor or solid, cat=HAZARD | `EntityRef(hazard, kind)` |
| `MechanismComponent` | dynamic + joints | handle sensor cat=HANDLE | `EntityRef(handle, id)` |
| `GearComponent` | static | sensor cat=COLLECTIBLE | `EntityRef(gear, id)` |
| `WallComponent` | static | edge/chain, cat=SOLID | — |

Collision categories and masks are listed in [04-physics-spec.md](04-physics-spec.md) §4.

### 2.4 Hook projectile (sweep raycast)

The hook is **not** a physics body. Each tick:

```dart
void preStep(int tick) {
  final from = position;
  final to = position + direction * (kHookSpeed * kFixedDt);
  final hit = raycastClosest(from, to, mask: HOOKABLE_MASK); // PAYLOAD|ANCHOR|HANDLE|SOLID
  traveled += (to - from).length;
  if (hit != null) { position = hit.point; onHit(hit); return; }
  if (traveled >= kMaxRopeLength) { onMissed(); return; }
  position = to;
}
```

- `kHookSpeed` = 30 m/s, so the hook crosses the screen in about 0.5 s. That's fast enough to feel instant and slow enough to see.
- Anchors use a **magnet radius** (`kAnchorAssistRadius` = 0.45 m). If the ray passes within this radius of an anchor centre, it snaps to it. This makes aiming forgiving and is applied the same way every time, so it stays deterministic.
- When the ray hits a payload, the hook attaches at the **payload's centre of mass** (not the surface point). This avoids unwanted spin and keeps swings readable.

### 2.5 Rope controller and joint

```dart
class RopeController {
  RopeJoint? _joint;

  void attach(Body a, Body b, double length) {
    final def = RopeJointDef()
      ..bodyA = a ..bodyB = b
      ..localAnchorA.setZero() ..localAnchorB.setZero()
      ..maxLength = length.clamp(kMinRopeLength, kMaxRopeLength)
      ..collideConnected = true;
    _joint = world.createJoint(RopeJoint(def));
  }

  void tickReel() {
    if (!reeling || _joint == null) return;
    final next = _joint!.maxLength - kReelSpeed * kFixedDt;
    if (next < kMinRopeLength) return;
    // Heavy payloads: limit reel force by mass.
    if (payload.mass > kMaxReelableMass) { _joint!.maxLength = max(next, currentDistance - kReelSlack); return; }
    _joint!.maxLength = next;
    payload.body.setAwake(true);
  }

  void detach() { world.destroyJoint(_joint!); _joint = null; }
}
```

The pinned backend (native Box2D v3) has no `RopeJoint`. The rope is one `DistanceJoint` with `enableSpring: true`, `hertz: 0`, `enableLimit: true` and range `[0, maxLength]`; reeling calls `setLengthRange(min: 0, max: next)` and sets `length = next` (ADR-0017). The `RopeJointDef` sketch above shows intent only.

**Rope cut checks (post-step):** each tick, raycast the straight line between the rope ends against `HAZARD_CUTTER` (saws, electric barriers). On a hit, call `onRopeCut(hazard)`.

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

When a barrel is hit hard (impulse above `kBarrelTriggerImpulse`) or touches fire:

1. Mark it for destruction (never destroy bodies inside a contact callback).
2. In `postStep`, query the AABB of radius `kBlastRadius`. Apply impulse `kBlastImpulse * (1 - d/r)` along the direction from the barrel to each body centre.
3. Spawn particles, shake the camera, play the sound.

### 2.9 Contact handling

Box2D v3 reports contacts after the step. `rules.postStep` copies `physicsWorld.contactEvents` (begin, end, hit with approach speed) and `sensorEvents` into `ContactLog`; components don't use `ContactCallbacks` (ADR-0017). It then processes the log in a fixed order: hazards → gears → barrel triggers → target overlaps → win evaluation. Never change the world inside callbacks.

Iteration order must be deterministic: sort events by `(entityIdA, entityIdB)` before processing.

### 2.10 Input router

```dart
class InputRouter extends Component with DragCallbacks, TapCallbacks {
  // Idle/Tethered/Anchored states decide gesture meaning — see 06-controls-and-ux.md
  void onDragStart(e) { if (!rope.canAim) return; aiming = true; }
  void onDragUpdate(e) { angle = aimAngleFrom(launcher, e.localEndPosition); game.events.emit(AimChanged(angle)); }
  void onDragEnd(e)   { if (aiming) game.enqueue(FireCommand(clock.tick + 1, quantise(angle))); aiming = false; }
  void onTapUp(e)     { if (rope.isAttached && !aiming) game.enqueue(ReleaseCommand(clock.tick + 1)); }
}
```

- Dragging always aims, even while the rope is attached (that's how you retarget). A **tap** (movement under 12 logical px and under 250 ms) releases.
- The reel button is a Flutter widget in the HUD that calls `controller.reel(true/false)`.
- Commands are always scheduled for `tick + 1`, never the current tick, so live play and replay follow the same path.
- In replay mode, the `InputRouter` is disabled and `ReplayDriver` feeds commands from the `CommandLog`.

### 2.11 Reset

`resetLevel()`:
1. Destroy all joints and bodies (`world.removeAll(children)` plus clearing the physics world).
2. `LevelFactory.build(level, world)` again from the cached definition.
3. `clock.tick = 0`, clear the command queue and log, reset `RopeStateMachine` and `WinEvaluator`.
4. Emit `LevelReset`.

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
assets/levels/*.json → LevelRepository.load(id)
                     → LevelParser (schema migration by schemaVersion)
                     → LevelValidator (returns List<ValidationIssue>)
                     → LevelDefinition
                     → LevelFactory.build(def, world)  → components
```

**Validator rules (errors block loading in debug and fail CI):**
- Unique ids across all entities.
- Every `deliveries[].targetId` exists, and every payload referenced exists.
- All positions are within `world` bounds.
- `launcher` is not inside a solid.
- `stars.maxMoves >= 1`.
- A solution file exists, and replaying it in CI produces `Won`.

### 3.3 Level manifest

`assets/levels/manifest.json` lists worlds, level order, unlock requirements and asset theme. `LevelRepository` reads the manifest first. Level files are loaded lazily.

---

## 4. App layer (`lib/features/`, `lib/data/`)

### 4.1 Game bridge

```dart
class HookItGameController {
  HookItGameController(LevelDefinition level, {CommandLog? replay});
  late final HookItGame game;
  final _events = StreamController<GameEvent>.broadcast();
  Stream<GameEvent> get events => _events.stream;
  final hud = ValueNotifier<HudState>(HudState.initial());

  void reel(bool on); void reset(); void pause(); void resume(); void showHint(); void dispose();
}

sealed class GameEvent {}
final class AimChanged extends GameEvent { … }
final class RopeChanged extends GameEvent { final RopePhase phase; }
final class MoveMade extends GameEvent { final int moves; }
final class GearCollected extends GameEvent { final int collected, total; }
final class PayloadLost extends GameEvent { final String payloadId; final FailReason reason; }
final class LevelWon extends GameEvent { final int moves, gears, tick; }
final class LevelReset extends GameEvent {}
```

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

// state (freezed)
@freezed
class GameplayState with _$GameplayState {
  const factory GameplayState({
    @Default(GameplayStatus.loading) GameplayStatus status, // loading|playing|paused|won|failed
    @Default(RopePhase.idle) RopePhase rope,
    @Default(0) int moves, required int maxMoves,
    @Default(0) int gears, required int gearsTotal,
    @Default(0) int attempt, LevelResult? result,
  }) = _GameplayState;
}

class GameplayBloc extends Bloc<GameplayEvent, GameplayState> {
  GameplayBloc({required LevelRepository levels, required ProgressCubit progress, required WalletCubit wallet,
                required CosmeticsCubit cosmetics, required SettingsCubit settings, required AnalyticsService analytics})
      : super(const GameplayState.initial()) {
    on<GameplayStarted>(_onStarted);          // load level, create controller, subscribe to controller.events
    on<GameEventReceived>(_onGameEvent);      // MoveMade → moves, GearCollected → gears, LevelWon → result
    on<ReelPressed>((e, emit) => controller.reel(true));
    on<ReelReleased>((e, emit) => controller.reel(false));
    on<ResetPressed>((e, emit) { controller.reset(); emit(state.copyWith(attempt: state.attempt + 1, moves: 0, gears: 0)); });
    on<HintPressed>(_onHint);
    on<PauseToggled>(_onPause);
  }
  late final HookItGameController controller;
  StreamSubscription<GameEvent>? _sub;

  @override
  Future<void> close() { _sub?.cancel(); controller.dispose(); return super.close(); }
}
```

Rules:
- The bloc **sends commands to** the game; it never changes bodies.
- HUD widgets use `BlocSelector` for fine-grained rebuilds (moves, gears and rope phase change often).
- Inside `HookItGame`, a `FlameMultiBlocProvider` component (holding `CosmeticsCubit` and `SettingsCubit`) wraps only the **visual layer**. `RopeRenderer`, the `LauncherSkin` and `ScreenShake` read them with `FlameBlocListenable`/`FlameBlocReader`. Physics components are added outside this provider (see 15-project-setup.md §7).

### 4.2 Screens and routes

| Route | Screen | Notes |
|---|---|---|
| `/` | HomeScreen | Play, Shop, Settings |
| `/worlds` | WorldMapScreen | Star gates |
| `/worlds/:worldId` | LevelSelectScreen | 10–20 tiles with stars |
| `/play/:levelId` | GameplayScreen | `GameWidget` + HUD overlay |
| `/play/:levelId/complete` | LevelCompleteSheet | Stars, coins, next / retry |
| `/shop` | ShopScreen | Cosmetics |
| `/settings` | SettingsScreen | Audio, haptics, reduce motion, language |
| `/debug/editor` | LevelEditorScreen | `DEBUG_TOOLS` only |

### 4.3 Persistence models

```dart
@freezed class LevelResult with _$LevelResult {
  const factory LevelResult({required String levelId, required int stars, required int bestMoves,
    required bool allGears, required DateTime completedAt}) = _LevelResult; … }

@freezed class PlayerProgress with _$PlayerProgress {
  const factory PlayerProgress({@Default({}) Map<String, LevelResult> results,
    @Default(0) int coins, @Default({}) Set<String> ownedCosmetics,
    @Default(CosmeticLoadout.defaults()) CosmeticLoadout loadout,
    @Default(1) int schemaVersion}) = _PlayerProgress; … }
```

```dart
// Exposed to UI via ProgressCubit / WalletCubit / CosmeticsCubit (ADR-0014)
abstract interface class ProgressRepository {
  Future<PlayerProgress> load();
  Future<void> saveResult(LevelResult r);   // keeps the best stars and moves
  Future<void> addCoins(int amount, CoinSource source);
  Future<bool> spendCoins(int amount);
}
```

Stored as one JSON blob under key `progress.v1`. Every save is a full write; the data is small (under 50 KB).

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
