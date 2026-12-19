import 'package:flutter_test/flutter_test.dart';

import '../../tool/difficulty_report.dart';

void main() {
  group('parseDifficultyArgs', () {
    test('no level ids means every level, with defaults', () {
      final o = parseDifficultyArgs([]);
      expect(o.help, isFalse);
      expect(o.levelIds, isEmpty);
      expect(o.runs, 100);
      expect(o.seed, 1);
      expect(o.maxTicks, 120);
      expect(o.maxAngleSteps, 500);
      expect(o.angleStep, 5);
    });

    test('level ids and options in any order', () {
      final o = parseDifficultyArgs([
        'w1_001',
        '--runs=20',
        'w1_002',
        '--seed',
        '7',
        '--max-ticks=60',
        '--max-angle-steps=200',
        '--angle-step=2',
      ]);
      expect(o.levelIds, ['w1_001', 'w1_002']);
      expect(o.runs, 20);
      expect(o.seed, 7);
      expect(o.maxTicks, 60);
      expect(o.maxAngleSteps, 200);
      expect(o.angleStep, 2);
    });

    test('--help', () {
      expect(parseDifficultyArgs(['-h']).help, isTrue);
    });

    void rejects(List<String> args, String message) {
      expect(
        () => parseDifficultyArgs(args),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', message),
        ),
        reason: '$args',
      );
    }

    test('usage errors', () {
      rejects(['--bogus'], 'Unknown argument: --bogus');
      rejects(['--runs=0'], '--runs must be at least 1');
      rejects(['--angle-step=x'], '--angle-step must be an integer, not "x"');
      rejects(['--seed=1.5'], '--seed must be an integer, not "1.5"');
      rejects(['w1_001,w1_002'], 'Unknown argument: w1_001,w1_002');
      rejects(['--runs'], 'Missing value for --runs');
    });
  });

  group('runDifficultyReport', () {
    test('exits 64 on bad arguments without starting flutter test', () async {
      expect(await runDifficultyReport(['--bogus']), 64);
    });

    test('exits 0 on --help', () async {
      expect(await runDifficultyReport(['--help']), 0);
    });
  });
}
