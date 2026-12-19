import 'package:args/args.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/cli_args.dart';

void main() {
  final parser = ArgParser()
    ..addOption('dir')
    ..addFlag('force', negatable: false);

  String messageFor(List<String> args) {
    try {
      parseArgs(parser, args);
    } on FormatException catch (e) {
      return e.message;
    }
    fail('no FormatException for $args');
  }

  test('parses valid arguments', () {
    final results = parseArgs(parser, ['--dir=x', '--force', 'rest']);
    expect(results.option('dir'), 'x');
    expect(results.flag('force'), isTrue);
    expect(results.rest, ['rest']);
  });

  test('rewords unknown options and missing values', () {
    expect(messageFor(['--nope']), 'Unknown argument: --nope');
    expect(messageFor(['-q']), 'Unknown argument: -q');
    expect(messageFor(['--dir']), 'Missing value for --dir');
  });

  test('keeps other args messages', () {
    expect(messageFor(['--no-force']), contains('--no-force'));
  });

  test('exit codes', () {
    expect((exitOk, exitFailed, exitUsage), (0, 1, 64));
  });
}
