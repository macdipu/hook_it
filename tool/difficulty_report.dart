// Measures how forgiving each level's recorded solution is
// (docs/07-level-design-guide.md §9, "Tolerance analysis"): per command,
// the widest contiguous fire-angle and tick window around the recorded
// value that still wins (other commands fixed), plus a seeded jitter curve
// (win rate at ±0.01/0.02/0.03/0.05/0.08 rad and ±3/6/12 ticks).
//
// Like fuzz_solution.dart, it runs `test/replay/difficulty_report_test.dart`
// under `flutter test` (native Box2D) with --dart-define options and prints
// its markdown report. Deterministic: same options, same report.
//
// Usage: dart run tool/difficulty_report.dart [levelId...] [options]
// Exit codes: 0 report printed, 1 run failed, 64 bad arguments.
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'cli_args.dart';

const _usageHeader = '''
Reports angle and timing tolerance of recorded solutions.

Usage: dart run tool/difficulty_report.dart [levelId...] [options]
With no level ids, reports every level in the manifest.

Options:''';

final ArgParser _parser = ArgParser(usageLineLength: 80)
  ..addOption(
    'runs',
    valueHelp: 'n',
    defaultsTo: '100',
    help: 'Jittered replays per jitter-curve point',
  )
  ..addOption(
    'seed',
    valueHelp: 'n',
    defaultsTo: '1',
    help: 'Random seed for the jitter curve',
  )
  ..addOption(
    'max-ticks',
    valueHelp: 'n',
    defaultsTo: '120',
    help: 'Tick sweep limit each side',
  )
  ..addOption(
    'max-angle-steps',
    valueHelp: 'n',
    defaultsTo: '500',
    help: 'Angle sweep limit each side, in 0.001 rad',
  )
  ..addOption(
    'angle-step',
    valueHelp: 'n',
    defaultsTo: '5',
    help: 'Angle sweep step, in 0.001 rad',
  )
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help');

/// The help text printed by `--help` and after a usage error.
String get difficultyUsage => '$_usageHeader\n${_parser.usage}';

/// The parsed command line of `tool/difficulty_report.dart`.
typedef DifficultyOptions = ({
  bool help,
  List<String> levelIds,
  int runs,
  int seed,
  int maxTicks,
  int maxAngleSteps,
  int angleStep,
});

Future<void> main(List<String> args) async {
  exitCode = await runDifficultyReport(args);
}

/// Parses [args] into [DifficultyOptions].
///
/// Throws a [FormatException] with a one-line message on bad arguments.
DifficultyOptions parseDifficultyArgs(List<String> args) {
  final results = parseArgs(_parser, args);
  int positive(String name) {
    final value = results.option(name)!;
    final n =
        int.tryParse(value) ??
        (throw FormatException('--$name must be an integer, not "$value"'));
    if (n < 1) throw FormatException('--$name must be at least 1');
    return n;
  }

  for (final id in results.rest) {
    if (id.startsWith('-') || id.contains(',')) {
      throw FormatException('Unknown argument: $id');
    }
  }
  return (
    help: results.flag('help'),
    levelIds: results.rest,
    runs: positive('runs'),
    seed:
        int.tryParse(results.option('seed')!) ??
        (throw FormatException(
          '--seed must be an integer, not "${results.option('seed')}"',
        )),
    maxTicks: positive('max-ticks'),
    maxAngleSteps: positive('max-angle-steps'),
    angleStep: positive('angle-step'),
  );
}

/// Runs the tool with [args] and returns the exit code.
Future<int> runDifficultyReport(List<String> args) async {
  final DifficultyOptions options;
  try {
    options = parseDifficultyArgs(args);
  } on FormatException catch (e) {
    stderr
      ..writeln(e.message)
      ..writeln(difficultyUsage);
    return exitUsage;
  }
  if (options.help) {
    stdout.writeln(difficultyUsage);
    return exitOk;
  }
  final levels = options.levelIds.isEmpty ? 'all' : options.levelIds.join(',');
  final watch = Stopwatch()..start();
  final process = await Process.start('flutter', [
    'test',
    p.join('test', 'replay', 'difficulty_report_test.dart'),
    '--dart-define=DIFFICULTY_LEVELS=$levels',
    '--dart-define=DIFFICULTY_RUNS=${options.runs}',
    '--dart-define=DIFFICULTY_SEED=${options.seed}',
    '--dart-define=DIFFICULTY_MAX_TICKS=${options.maxTicks}',
    '--dart-define=DIFFICULTY_MAX_ANGLE_STEPS=${options.maxAngleSteps}',
    '--dart-define=DIFFICULTY_ANGLE_STEP=${options.angleStep}',
  ], runInShell: true);
  final reported = process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .where((line) => line.startsWith('DIFF '))
      .forEach((line) => stdout.writeln(line.substring('DIFF '.length)));
  final errors = stderr.addStream(process.stderr);
  final code = await process.exitCode;
  await Future.wait([reported, errors]);
  stderr.writeln(
    'Finished in ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(0)} s.',
  );
  if (code != 0) {
    stderr.writeln(
      'The difficulty run failed (a recorded solution no '
      'longer wins, or a level id is unknown).',
    );
    return exitFailed;
  }
  return exitOk;
}
