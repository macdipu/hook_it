import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/tick_rules.dart';
import 'package:hook_it/simulation/tick_clock.dart';

/// The physics world, stepped only in fixed ticks (ADR-0004, ADR-0017).
///
/// [update] replaces `Forge2DWorld.update` completely: physics never steps
/// with the frame `dt`, and contact callbacks are not dispatched (contact
/// events are read in [TickRules.postStep]). Child components still get
/// `update(dt)` from Flame's `updateTree`, which is fine for visuals only.
class LevelWorld extends Forge2DWorld {
  LevelWorld({this.rules = const NoTickRules()})
    : super(gravity: Vector2(0, kGravity)) {
    subStepCount = kSubStepCount;
  }

  final TickClock clock = TickClock();

  /// The gameplay rules run inside each tick.
  TickRules rules;

  /// Debug only: whole ticks to run per frame instead of real time
  /// (0 = paused, null = real time). Never changes [kFixedDt].
  int? debugTicksPerFrame;

  /// Asked before every tick of the frame loop; `true` holds the clock
  /// between two ticks (the start gate and tutorial waits). Time spent
  /// waiting does not exist for the simulation, so replays are unaffected.
  bool Function(int tick)? holdBefore;

  @override
  void update(double dt) {
    // Leave the clock alone while held, so its alpha stays put and nothing
    // drawn between two ticks trembles.
    if (holdBefore?.call(clock.tick) ?? false) return;
    final steps = debugTicksPerFrame ?? clock.advance(dt);
    for (var i = 0; i < steps; i++) {
      if (i > 0 && (holdBefore?.call(clock.tick) ?? false)) return;
      stepOneTick();
    }
  }

  /// Runs exactly one fixed tick. The frame loop and headless replays both
  /// use this, so there is no separate test path.
  void stepOneTick() {
    final tick = clock.tick;
    rules
      ..applyCommands(tick)
      ..preStep(tick);
    // Explicit on purpose: the tuning constant, not the library default,
    // decides the sub-step count.
    // ignore: avoid_redundant_argument_values
    physicsWorld.step(kFixedDt, subStepCount: kSubStepCount);
    rules.postStep(tick);
    clock.tick++;
  }

  /// Frees the native Box2D world. Call when the level is torn down for good.
  void destroyPhysics() => physicsWorld.destroy();
}
