// Replays a level's recorded solution with jittered fire angles (±0.03 rad)
// and command ticks (±6) and reports how often it still wins
// (docs/07-level-design-guide.md §3; target ≥ 80 %).
//
// The simulation needs Flame and the native Box2D library, which plain
// `dart run` cannot load, so this tool runs `test/replay/fuzz_test.dart`
// under `flutter test` with --dart-define options and prints its report.
// The jitter uses a seeded Random: same seed, same report.
//
// Usage: dart run tool/fuzz_solution.dart <levelId> [--runs=200] [--seed=1]
// Exit codes: 0 target met, 1 below target or failed, 64 bad arguments.
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'cli_args.dart';

const _usageHeader = '''
Fuzzes a level's recorded solution.

Usage: dart run tool/fuzz_solution.dart <levelId> [options]

Options:''';

const _defaultRuns = 200;
const _defaultSeed = 1;

final ArgParser _parser = ArgParser(usageLineLength: 80)
  ..addOption(
    'runs',
    valueHelp: 'n',
    defaultsTo: '$_defaultRuns',
    help: 'Jittered replays to run',
  )
  ..addOption(
    'seed',
    valueHelp: 'n',
    defaultsTo: '$_defaultSeed',
    help: 'Random seed for the jitter',
  )
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help');

/// The help text printed by `--help` and after a usage error.
String get fuzzUsage => '$_usageHeader\n${_parser.usage}';

/// The parsed command line of `tool/fuzz_solution.dart`.
typedef FuzzOptions = ({bool help, String levelId, int runs, int seed});

Future<void> main(List<String> args) async {
  exitCode = await runFuzz(args);
}

/// Parses [args] into [FuzzOptions].
///
/// With `--help` the other fields are not checked (`levelId` may be empty).
/// Throws a [FormatException] with a one-line message on bad arguments.
FuzzOptions parseFuzzArgs(List<String> args) {
  final results = parseArgs(_parser, args);
  if (results.flag('help')) {
    return (help: true, levelId: '', runs: _defaultRuns, seed: _defaultSeed);
  }
  final rest = results.rest;
  if (rest.length > 1) throw FormatException('Unknown argument: ${rest[1]}');
  final levelId = rest.singleOrNull;
  if (levelId == null) throw const FormatException('Missing <levelId>');
  final runs = _intOption(results, 'runs');
  if (runs < 1) throw const FormatException('--runs must be at least 1');
  return (
    help: false,
    levelId: levelId,
    runs: runs,
    seed: _intOption(results, 'seed'),
  );
}

int _intOption(ArgResults results, String name) {
  final value = results.option(name)!;
  return int.tryParse(value) ??
      (throw FormatException('--$name must be an integer, not "$value"'));
}

/// Runs the tool with [args] and returns the exit code.
Future<int> runFuzz(List<String> args) async {
  final FuzzOptions options;
  try {
    options = parseFuzzArgs(args);
  } on FormatException catch (e) {
    stderr
      ..writeln(e.message)
      ..writeln(fuzzUsage);
    return exitUsage;
  }
  if (options.help) {
    stdout.writeln(fuzzUsage);
    return exitOk;
  }
  final process = await Process.start('flutter', [
    'test',
    p.join('test', 'replay', 'fuzz_test.dart'),
    '--dart-define=FUZZ_LEVEL=${options.levelId}',
    '--dart-define=FUZZ_RUNS=${options.runs}',
    '--dart-define=FUZZ_SEED=${options.seed}',
  ], runInShell: true);
  final reported = process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .where((line) => line.startsWith('FUZZ '))
      .forEach((line) => stdout.writeln(line.substring('FUZZ '.length)));
  final errors = stderr.addStream(process.stderr);
  final code = await process.exitCode;
  await Future.wait([reported, errors]);
  if (code != 0) {
    stderr.writeln('Below the 80 % target, or the fuzz run failed.');
    return exitFailed;
  }
  return exitOk;
}
