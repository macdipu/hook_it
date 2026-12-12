import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/replay/replayer.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/win_status.dart';

import 'replay_helpers.dart';

/// Replays every manifest level's recorded solution headless
/// (docs/10-testing-strategy.md §2; validator rule L010).
void main() {
  setUpAll(initializeForge2D);

  final levels = manifestLevels();

  test('the manifest lists levels', () {
    expect(levels, isNotEmpty);
  });

  for (final entry in levels) {
    test('solution replays: ${entry.levelId}', () {
      final level = loadLevel(entry);
      final solution = loadSolution(entry);
      final expectation = solution.expectation;
      expect(solution.levelId, entry.levelId);

      final result = replaySolution(level, solution);

      expect(
        result.matches(expectation.result),
        isTrue,
        reason: 'expected ${expectation.result.name}, got $result',
      );
      expect(result.tick, lessThanOrEqualTo(expectation.maxTick));
      expect(result.moves, lessThanOrEqualTo(expectation.moves));
      expect(result.moves, lessThanOrEqualTo(level.stars.maxMoves));
      if (result.status is Won) {
        final won = result.events.whereType<LevelWon>().single;
        expect(won.moves, result.moves);
        expect(won.tick, result.tick);
      }
    });
  }

  test('replays are deterministic: identical final bodies', () {
    for (final entry in levels) {
      final level = loadLevel(entry);
      final solution = loadSolution(entry);
      final a = replaySolution(level, solution);
      final b = replaySolution(level, solution);
      expect(b.tick, a.tick, reason: entry.levelId);
      expect(b.moves, a.moves, reason: entry.levelId);
      // Records compare field by field with ==, so doubles must be
      // bit-identical.
      expect(b.payloads, a.payloads, reason: entry.levelId);
      expect(a.payloads, isNotEmpty, reason: entry.levelId);
    }
  });
}
