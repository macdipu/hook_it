import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/replay/solution_fuzzer.dart';

import 'replay_helpers.dart';

/// Fuzzes recorded solutions (docs/07-level-design-guide.md §3).
///
/// In a normal test run every level gets a short, seeded fuzz and must
/// reach [kFuzzTargetRate]. `tool/fuzz_solution.dart` runs this file with
/// `--dart-define`s to fuzz one level for longer and print the rate:
/// `FUZZ_LEVEL` (level id), `FUZZ_RUNS` and `FUZZ_SEED`.
void main() {
  setUpAll(initializeForge2D);

  const only = String.fromEnvironment('FUZZ_LEVEL');
  const runs = int.fromEnvironment('FUZZ_RUNS', defaultValue: 20);
  const seed = int.fromEnvironment('FUZZ_SEED', defaultValue: 1);

  final levels = [
    for (final entry in manifestLevels())
      if (only.isEmpty || entry.levelId == only) entry,
  ];

  test('the level to fuzz exists', () {
    expect(levels, isNotEmpty, reason: 'no level "$only" in the manifest');
  });

  for (final entry in levels) {
    test('fuzz ${entry.levelId}', () {
      final report = fuzzSolution(
        loadLevel(entry),
        loadSolution(entry),
        runs: runs,
        // Set by --dart-define=FUZZ_SEED; the default happens to match.
        // ignore: avoid_redundant_argument_values
        seed: seed,
      );
      // Printed for tool/fuzz_solution.dart, which parses this line.
      // ignore: avoid_print
      print('FUZZ $report');
      expect(report.meetsTarget, isTrue, reason: '$report');
    });
  }
}
