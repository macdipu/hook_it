import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/validate_levels.dart';

void main() {
  group('parseValidateLevelsArgs', () {
    test('defaults match the CI invocation without options', () {
      final options = parseValidateLevelsArgs(const []);
      expect(options.help, isFalse);
      expect(options.levelsDir, 'assets/levels');
      expect(options.checkSandbox, isTrue);
      expect(options.requireSolutions, isFalse);
      expect(options.sandboxPath, p.join('assets/levels', 'sandbox.json'));
      expect(options.solutionsPath, p.join('assets/levels', '..', 'solutions'));
    });

    test('--require-solutions (CI)', () {
      expect(
        parseValidateLevelsArgs(['--require-solutions']).requireSolutions,
        isTrue,
      );
    });

    test('options take "=value" or the next argument', () {
      final options = parseValidateLevelsArgs([
        '--levels-dir=lv',
        '--sandbox',
        'sb.json',
        '--solutions-dir=sol',
        '--no-sandbox',
      ]);
      expect(options.levelsDir, 'lv');
      expect(options.sandboxPath, 'sb.json');
      expect(options.solutionsPath, 'sol');
      expect(options.checkSandbox, isFalse);
    });

    test('defaults follow --levels-dir', () {
      final options = parseValidateLevelsArgs(['--levels-dir=lv']);
      expect(options.sandboxPath, p.join('lv', 'sandbox.json'));
      expect(options.solutionsPath, p.join('lv', '..', 'solutions'));
    });

    test('-h and --help', () {
      expect(parseValidateLevelsArgs(['-h']).help, isTrue);
      expect(parseValidateLevelsArgs(['--help']).help, isTrue);
    });

    test('unknown options and positional arguments are rejected', () {
      for (final arg in ['--bogus', '-x', 'extra']) {
        expect(
          () => parseValidateLevelsArgs([arg]),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'Unknown argument: $arg',
            ),
          ),
        );
      }
    });

    test('a missing option value is rejected', () {
      expect(
        () => parseValidateLevelsArgs(['--levels-dir']),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Missing value for --levels-dir',
          ),
        ),
      );
    });

    test('flags take no value', () {
      expect(
        () => parseValidateLevelsArgs(['--require-solutions=yes']),
        throwsFormatException,
      );
    });
  });

  group('runValidateLevels exit codes', () {
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
    });

    test('--help: usage on stdout, exit 0', () {
      expect(runValidateLevels(['-h'], out: out, err: err), 0);
      expect(out.toString(), contains('--require-solutions'));
      expect(err.toString(), isEmpty);
    });

    test('bad arguments: message and usage on stderr, exit 64', () {
      expect(runValidateLevels(['--levels-dir'], out: out, err: err), 64);
      expect(err.toString(), contains('Missing value for --levels-dir'));
      expect(err.toString(), contains('Usage:'));
      expect(out.toString(), isEmpty);
    });

    test('the repository levels pass with --require-solutions', () {
      expect(
        runValidateLevels(['--require-solutions'], out: out, err: err),
        0,
        reason: '$out',
      );
    });
  });
}
