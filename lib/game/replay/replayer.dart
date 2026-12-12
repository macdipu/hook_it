import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:meta/meta.dart';

/// Where a payload ended up: position (m), angle (rad) and velocity (m/s).
typedef BodySnapshot = ({
  double x,
  double y,
  double angle,
  double vx,
  double vy,
});

/// The outcome of one headless replay.
@immutable
final class ReplayResult {
  /// Creates a result.
  const ReplayResult({
    required this.status,
    required this.tick,
    required this.moves,
    required this.gears,
    required this.events,
    required this.payloads,
  });

  /// `Won`, `Failed`, or `InProgress` if the replay ran out of ticks.
  final WinStatus status;

  /// The tick the attempt ended at, or the last tick run.
  final int tick;

  /// Moves made (accepted fire commands).
  final int moves;

  /// Gears collected.
  final int gears;

  /// Every event the attempt emitted, in order.
  final List<GameEvent> events;

  /// The final state of every payload still in the world, by id.
  final Map<EntityId, BodySnapshot> payloads;

  /// Whether the level was won.
  bool get won => status is Won;

  /// Whether the outcome matches [result].
  bool matches(SolutionResult result) => switch (result) {
    SolutionResult.won => status is Won,
    SolutionResult.failed => status is Failed,
  };

  @override
  String toString() => 'ReplayResult($status, tick $tick, moves $moves)';
}

/// Replays tick-stamped commands on a level, headless
/// (docs/10-testing-strategy.md §2).
///
/// Builds the level in a fresh `LevelWorld` without components, queues
/// every command at its tick and calls `LevelWorld.stepOneTick`, the same
/// path the frame loop uses, until the attempt is won or failed or
/// [maxTick] has run. The native world is destroyed before returning.
///
/// Needs the native Box2D library: call `initializeForge2D()` once first
/// (in tests, in `setUpAll`). It runs under `flutter test`, not plain
/// `dart run`, because the game code imports Flame.
///
/// ```dart
/// final result = replay(level, solution.commands);
/// assert(result.won);
/// ```
ReplayResult replay(
  LevelDefinition level,
  Iterable<GameCommand> commands, {
  int maxTick = kReplayMaxTicks,
}) {
  final world = LevelWorld();
  try {
    final entities = const LevelFactory().build(
      level,
      world,
      addComponents: false,
    );
    final events = <GameEvent>[];
    final rules = SimulationRules(
      entities: entities,
      world: world,
      onEvent: events.add,
    );
    commands.forEach(rules.enqueue);
    world.rules = rules;
    while (world.clock.tick <= maxTick && rules.status is InProgress) {
      world.stepOneTick();
    }
    return ReplayResult(
      status: rules.status,
      tick: rules.endTick ?? world.clock.tick - 1,
      moves: rules.moves,
      gears: rules.gears,
      events: List.unmodifiable(events),
      payloads: {
        for (final payload in entities.payloads.values)
          if (rules.worldRules.isAlive(payload.id))
            payload.id: (
              x: payload.body.position.x,
              y: payload.body.position.y,
              angle: payload.body.angle,
              vx: payload.body.linearVelocity.x,
              vy: payload.body.linearVelocity.y,
            ),
      },
    );
  } finally {
    world.destroyPhysics();
  }
}

/// Replays [solution] on [level], stopping at its `expect.maxTick`.
ReplayResult replaySolution(LevelDefinition level, Solution solution) =>
    replay(level, solution.commands, maxTick: solution.expectation.maxTick);
