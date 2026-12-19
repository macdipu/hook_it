import 'package:flutter_test/flutter_test.dart';

import '../../tool/fuzz_solution.dart';

void main() {
  group('parseFuzzArgs', () {
    test('level id with default runs and seed', () {
      expect(parseFuzzArgs(['w1_007']), (
        help: false,
        levelId: 'w1_007',
        runs: 200,
        seed: 1,
      ));
    });

    test('--runs and --seed, before or after the level id', () {
      expect(parseFuzzArgs(['--runs=50', 'w1_007', '--seed', '9']), (
        help: false,
        levelId: 'w1_007',
        runs: 50,
        seed: 9,
      ));
    });

    test('--help needs no level id', () {
      expect(parseFuzzArgs(['--help']).help, isTrue);
      expect(parseFuzzArgs(['-h']).help, isTrue);
    });

    void rejects(List<String> args, String message) {
      expect(
        () => parseFuzzArgs(args),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'message', message),
        ),
        reason: '$args',
      );
    }

    test('usage errors', () {
      rejects([], 'Missing <levelId>');
      rejects(['w1_001', 'w1_002'], 'Unknown argument: w1_002');
      rejects(['w1_001', '--bogus'], 'Unknown argument: --bogus');
      rejects(['w1_001', '--runs=0'], '--runs must be at least 1');
      rejects(['w1_001', '--runs=abc'], '--runs must be an integer, not "abc"');
      rejects(['w1_001', '--seed=1.5'], '--seed must be an integer, not "1.5"');
      rejects(['w1_001', '--runs'], 'Missing value for --runs');
    });
  });

  group('runFuzz', () {
    test('exits 64 on bad arguments without starting flutter test', () async {
      expect(await runFuzz(['--bogus']), 64);
    });

    test('exits 0 on --help', () async {
      expect(await runFuzz(['--help']), 0);
    });
  });
}
