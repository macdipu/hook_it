import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/replay/replayer.dart';
import 'package:hook_it/game/replay/solution_fuzzer.dart';
import 'package:hook_it/game/replay/tolerance_sweep.dart';
import 'package:hook_it/simulation/commands.dart';

import 'replay_helpers.dart';

/// Tolerance report for recorded solutions (docs/07-level-design-guide.md
/// §9). Driven by `tool/difficulty_report.dart`; skipped unless
/// `--dart-define=DIFFICULTY_LEVELS=<id,id,…|all>` is set, because a full
/// sweep runs thousands of replays.
///
/// Other defines: `DIFFICULTY_RUNS` (jittered replays per curve point,
/// default 100), `DIFFICULTY_SEED` (default 1), `DIFFICULTY_MAX_TICKS`
/// (default 120), `DIFFICULTY_MAX_ANGLE_STEPS` (×0.001 rad, default 500),
/// `DIFFICULTY_ANGLE_STEP` (default 5).
void main() {
  setUpAll(initializeForge2D);

  const only = String.fromEnvironment('DIFFICULTY_LEVELS');
  const runs = int.fromEnvironment('DIFFICULTY_RUNS', defaultValue: 100);
  const seed = int.fromEnvironment('DIFFICULTY_SEED', defaultValue: 1);
  const limits = (
    maxTicks: int.fromEnvironment('DIFFICULTY_MAX_TICKS', defaultValue: 120),
    maxAngleSteps: int.fromEnvironment(
      'DIFFICULTY_MAX_ANGLE_STEPS',
      defaultValue: 500,
    ),
    angleStep: int.fromEnvironment('DIFFICULTY_ANGLE_STEP', defaultValue: 5),
  );
  const skip = only == '' ? 'set DIFFICULTY_LEVELS to run' : null;

  final wanted = only == 'all' ? null : only.split(',').toSet();
  final levels = [
    for (final entry in manifestLevels())
      if (wanted == null || wanted.contains(entry.levelId)) entry,
  ];

  // Printed for tool/difficulty_report.dart, which strips the prefix.
  // ignore: avoid_print
  void out(String line) => print('DIFF $line');

  test('the levels to report exist', skip: skip, () {
    expect(levels, isNotEmpty, reason: 'no level matches "$only"');
  });

  final tightness = <String, LevelTightness>{};

  for (final entry in levels) {
    test('difficulty ${entry.levelId}', skip: skip, () {
      final level = loadLevel(entry);
      final solution = loadSolution(entry);
      final maxTick = solution.expectation.maxTick + limits.maxTicks;
      final watch = Stopwatch()..start();
      var replays = 0;
      bool wins(List<GameCommand> commands) {
        replays++;
        return replay(
          level,
          commands,
          maxTick: maxTick,
        ).matches(solution.expectation.result);
      }

      final tolerances = sweepSolution(
        solution.commands,
        wins,
        // Set by --dart-define; may equal the default.
        // ignore: avoid_redundant_argument_values
        limits: limits,
      );
      out('## ${entry.levelId}');
      out('| # | Command | Angle window (rad) | Tick window |');
      out('|---|---|---|---|');
      for (final t in tolerances) {
        final angle = t.angle == null ? '—' : formatAngleWindow(t.angle!);
        out(
          '| ${t.index} | ${commandLabel(t.command)} | $angle | '
          '${formatTickWindow(t.ticks)} |',
        );
      }
      final curve = <String>[];
      for (final p in kJitterCurve) {
        final report = fuzzSolution(
          level,
          solution,
          // Set by --dart-define; may equal the default.
          // ignore: avoid_redundant_argument_values
          runs: runs,
          // Same: set by --dart-define.
          // ignore: avoid_redundant_argument_values
          seed: seed,
          angleSteps: p.angleSteps,
          tickJitter: p.tickJitter,
        );
        replays += runs;
        final label = p.angleSteps > 0
            ? '±${(p.angleSteps * kAngleQuantum).toStringAsFixed(2)}rad'
            : '±${p.tickJitter}t';
        curve.add('$label ${(report.rate * 100).round()}%');
      }
      out('Jitter ($runs runs, seed $seed): ${curve.join(' · ')}');
      final tight = tightest(tolerances);
      tightness[entry.levelId] = tight;
      out(
        'Tightest: angle ${tight.angleRad?.toStringAsFixed(3) ?? '—'} rad, '
        'ticks ${tight.ticks ?? '—'} · $replays replays in '
        '${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s',
      );
      out('');
      expect(tolerances.every((t) => !t.ticks.isEmpty), isTrue);
    });
  }

  test('ranking', skip: skip, () {
    out('## Ranking (tightest first)');
    for (final id in rankByTightness(tightness)) {
      final t = tightness[id]!;
      out(
        '$id: angle ${t.angleRad?.toStringAsFixed(3) ?? '—'} rad, '
        'ticks ${t.ticks ?? '—'}',
      );
    }
  });
}
