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

const _usage = '''
Fuzzes a level's recorded solution.

Usage: dart run tool/fuzz_solution.dart <levelId> [options]

Options:
  --runs=<n>    Jittered replays to run (default: 200)
  --seed=<n>    Random seed for the jitter (default: 1)
  -h, --help    Show this help''';

const _exitOk = 0;
const _exitFailed = 1;
const _exitUsage = 64;

Future<void> main(List<String> args) async {
  exitCode = await runFuzz(args);
}

/// Parses [args]; returns the level id, runs and seed, or `null` after
/// printing usage to [err].
({String levelId, int runs, int seed})? parseFuzzArgs(
  List<String> args, {
  required StringSink out,
  required StringSink err,
}) {
  String? levelId;
  var runs = 200;
  var seed = 1;
  try {
    for (final arg in args) {
      if (arg == '-h' || arg == '--help') {
        out.writeln(_usage);
        return null;
      } else if (arg.startsWith('--runs=')) {
        runs = int.parse(arg.substring('--runs='.length));
      } else if (arg.startsWith('--seed=')) {
        seed = int.parse(arg.substring('--seed='.length));
      } else if (!arg.startsWith('-') && levelId == null) {
        levelId = arg;
      } else {
        throw FormatException('Unknown argument: $arg');
      }
    }
    if (levelId == null) throw const FormatException('Missing <levelId>');
    if (runs < 1) throw const FormatException('--runs must be at least 1');
  } on FormatException catch (e) {
    err
      ..writeln(e.message)
      ..writeln(_usage);
    return null;
  }
  return (levelId: levelId, runs: runs, seed: seed);
}

/// Runs the tool with [args] and returns the exit code.
Future<int> runFuzz(List<String> args) async {
  final options = parseFuzzArgs(args, out: stdout, err: stderr);
  if (options == null) {
    return args.contains('-h') || args.contains('--help')
        ? _exitOk
        : _exitUsage;
  }
  final process = await Process.start('flutter', [
    'test',
    'test/replay/fuzz_test.dart',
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
    return _exitFailed;
  }
  return _exitOk;
}
