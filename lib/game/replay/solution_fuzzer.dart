import 'dart:math' as math;

import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/replay/replayer.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:meta/meta.dart';

/// The outcome of fuzzing one solution.
@immutable
final class FuzzReport {
  /// Creates a report of [successes] out of [runs].
  const FuzzReport({
    required this.levelId,
    required this.runs,
    required this.successes,
  });

  /// The level that was fuzzed.
  final String levelId;

  /// Jittered replays run.
  final int runs;

  /// Replays that still reached the expected result.
  final int successes;

  /// The success rate, 0..1.
  double get rate => runs == 0 ? 0 : successes / runs;

  /// Whether [rate] reaches [kFuzzTargetRate].
  bool get meetsTarget => rate >= kFuzzTargetRate;

  @override
  String toString() =>
      '$levelId: $successes/$runs (${(rate * 100).toStringAsFixed(1)} %)';
}

/// Returns [commands] with every tick moved by up to ±[tickJitter] and
/// every fire angle by up to ±[angleSteps] × `kAngleQuantum`, drawn from
/// [random].
///
/// Ticks never go below 0 and never before the previous command, so the
/// order of the commands is kept. Angles stay quantised.
List<GameCommand> jitterCommands(
  List<GameCommand> commands,
  math.Random random, {
  int angleSteps = kFuzzAngleSteps,
  int tickJitter = kFuzzTickJitter,
}) {
  int offset(int range) => random.nextInt(2 * range + 1) - range;
  var previous = 0;
  return [
    for (final command in commands)
      () {
        final tick = math.max(previous, command.tick + offset(tickJitter));
        previous = tick;
        return switch (command) {
          FireCommand(:final angleRad) => FireCommand(
            tick,
            quantiseAngle(angleRad + offset(angleSteps) * kAngleQuantum),
          ),
          AimCommand(:final angleRad) => AimCommand(tick, angleRad),
          ReleaseCommand() => ReleaseCommand(tick),
          ReelStartCommand() => ReelStartCommand(tick),
          ReelStopCommand() => ReelStopCommand(tick),
        };
      }(),
  ];
}

/// Replays [solution] [runs] times with jittered timing and angles
/// (docs/07-level-design-guide.md §3) and counts how often it still
/// reaches its expected result.
///
/// The jitter comes from a `Random` seeded with [seed]: this is a design
/// tool and never touches gameplay, and the same seed gives the same
/// report. Each run may take up to `expect.maxTick` plus the largest
/// possible delay. Needs `initializeForge2D()` first, like [replay].
FuzzReport fuzzSolution(
  LevelDefinition level,
  Solution solution, {
  int runs = 100,
  int seed = 1,
  int angleSteps = kFuzzAngleSteps,
  int tickJitter = kFuzzTickJitter,
}) {
  final random = math.Random(seed);
  final maxTick =
      solution.expectation.maxTick + tickJitter * solution.commands.length;
  var successes = 0;
  for (var i = 0; i < runs; i++) {
    final commands = jitterCommands(
      solution.commands,
      random,
      angleSteps: angleSteps,
      tickJitter: tickJitter,
    );
    final result = replay(level, commands, maxTick: maxTick);
    if (result.matches(solution.expectation.result)) successes++;
  }
  return FuzzReport(levelId: level.id, runs: runs, successes: successes);
}
