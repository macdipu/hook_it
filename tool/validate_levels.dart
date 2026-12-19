// Validates the level manifest, every level it lists and the sandbox level
// (docs/05-level-format-spec.md §4). Exit code 1 on any error, 0 when only
// warnings are found, 64 on bad arguments.
//
// Also checks solution files: L009 (the file exists; a warning unless
// --require-solutions) and the static part of L010 (the file parses, names
// the level, expects a win and uses at most stars.maxMoves). Replaying the
// solution needs Flame and native Box2D, so the replay itself is enforced
// by `flutter test test/replay`.
//
// Usage: dart run tool/validate_levels.dart [options]
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/level_validator.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/validation_issue.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:path/path.dart' as p;

import 'cli_args.dart';

const _usageHeader = '''
Validates level JSON files.

Usage: dart run tool/validate_levels.dart [options]

Options:''';

const _usageFooter = '''
Prints one line per issue: <path>: <CODE> <severity> [<entity>] <message>.
Exits with 1 if any error is found, 0 if only warnings are found.''';

const _defaultLevelsDir = 'assets/levels';

final RegExp _levelIdPattern = RegExp(r'^(w\d+)_\d+$');

final ArgParser _parser = ArgParser(usageLineLength: 80)
  ..addOption(
    'levels-dir',
    valueHelp: 'dir',
    defaultsTo: _defaultLevelsDir,
    help: 'Folder with manifest.json and <worldId>/<levelId>.json',
  )
  ..addOption(
    'sandbox',
    valueHelp: 'file',
    help:
        'Sandbox level to validate as well '
        '(default: <levels-dir>/sandbox.json)',
  )
  ..addFlag('no-sandbox', negatable: false, help: 'Skip the sandbox level')
  ..addOption(
    'solutions-dir',
    valueHelp: 'dir',
    help:
        'Folder with <worldId>/<levelId>.solution.json '
        '(default: <levels-dir>/../solutions)',
  )
  ..addFlag(
    'require-solutions',
    negatable: false,
    help: 'Report a missing solution (L009) as an error (CI)',
  )
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help');

/// The help text printed by `--help` and after a usage error.
String get validateLevelsUsage =>
    '$_usageHeader\n${_parser.usage}\n\n$_usageFooter';

/// The parsed command line of `tool/validate_levels.dart`.
final class ValidateLevelsOptions {
  /// Creates options; the defaults match an invocation without arguments.
  const ValidateLevelsOptions({
    this.help = false,
    this.levelsDir = _defaultLevelsDir,
    this.sandbox,
    this.checkSandbox = true,
    this.solutionsDir,
    this.requireSolutions = false,
  });

  /// `-h` / `--help`: print usage and exit 0.
  final bool help;

  /// `--levels-dir`: folder with `manifest.json` and the level files.
  final String levelsDir;

  /// `--sandbox`: explicit sandbox level, or `null` for the default.
  final String? sandbox;

  /// `false` with `--no-sandbox`.
  final bool checkSandbox;

  /// `--solutions-dir`: explicit solutions folder, or `null` for the default.
  final String? solutionsDir;

  /// `--require-solutions`: a missing solution is an error.
  final bool requireSolutions;

  /// The sandbox level to validate (`<levels-dir>/sandbox.json` by default).
  String get sandboxPath => sandbox ?? p.join(levelsDir, 'sandbox.json');

  /// The solutions folder (`<levels-dir>/../solutions` by default).
  String get solutionsPath =>
      solutionsDir ?? p.join(levelsDir, '..', 'solutions');
}

/// Parses [args] into [ValidateLevelsOptions].
///
/// Throws a [FormatException] with a one-line message on bad arguments.
ValidateLevelsOptions parseValidateLevelsArgs(List<String> args) {
  final results = parseArgs(_parser, args);
  if (results.rest.isNotEmpty) {
    throw FormatException('Unknown argument: ${results.rest.first}');
  }
  return ValidateLevelsOptions(
    help: results.flag('help'),
    levelsDir: results.option('levels-dir')!,
    sandbox: results.option('sandbox'),
    checkSandbox: !results.flag('no-sandbox'),
    solutionsDir: results.option('solutions-dir'),
    requireSolutions: results.flag('require-solutions'),
  );
}

Future<void> main(List<String> args) async {
  exitCode = runValidateLevels(args, out: stdout, err: stderr);
}

/// Runs the tool with [args], writing to [out] and [err], and returns the
/// exit code.
int runValidateLevels(
  List<String> args, {
  required StringSink out,
  required StringSink err,
}) {
  final ValidateLevelsOptions options;
  try {
    options = parseValidateLevelsArgs(args);
  } on FormatException catch (e) {
    err
      ..writeln(e.message)
      ..writeln(validateLevelsUsage);
    return exitUsage;
  }
  if (options.help) {
    out.writeln(validateLevelsUsage);
    return exitOk;
  }
  final levelsDir = options.levelsDir;

  final report = _Report(out);
  const parser = LevelParser();
  final validator = LevelValidator(
    extraChecks: [
      solutionCheck(options.solutionsPath, required: options.requireSolutions),
    ],
  );

  final manifestPath = p.join(levelsDir, 'manifest.json');
  final manifest = _readManifest(manifestPath, parser, report);
  if (manifest != null) {
    var levelCount = 0;
    for (final world in manifest.worlds) {
      for (final levelId in world.levels) {
        levelCount++;
        final path = p.join(levelsDir, world.id, '$levelId.json');
        final level = _readLevel(path, parser, report);
        if (level == null) continue;
        if (level.id != levelId) {
          report.add(
            path,
            ValidationIssue(
              LevelIssueCode.fileFormat,
              'Level id "${level.id}" differs from manifest id "$levelId"',
            ),
          );
        }
        if (level.worldId != world.id) {
          report.add(
            path,
            ValidationIssue(
              LevelIssueCode.fileFormat,
              'worldId "${level.worldId}" differs from manifest world '
              '"${world.id}"',
            ),
          );
        }
        report.addAll(path, validator.validate(level));
      }
    }
    out.writeln(
      'Manifest: ${manifest.worlds.length} worlds, $levelCount levels.',
    );
  }

  if (options.checkSandbox) {
    final path = options.sandboxPath;
    final level = _readLevel(path, parser, report);
    // The sandbox has no solution file.
    if (level != null) {
      report.addAll(path, const LevelValidator().validate(level));
    }
  }

  out.writeln('${report.errors} errors, ${report.warnings} warnings.');
  return report.errors > 0 ? exitFailed : exitOk;
}

LevelManifest? _readManifest(String path, LevelParser parser, _Report report) {
  final source = _readFile(path, report);
  if (source == null) return null;
  final LevelManifest manifest;
  try {
    manifest = parser.parseManifest(source, name: path);
  } on LevelLoadException catch (e) {
    report.addAll(path, e.issues);
    return null;
  }
  final worldIds = <String>{};
  final levelIds = <String>{};
  for (final world in manifest.worlds) {
    if (!worldIds.add(world.id)) {
      report.add(
        path,
        ValidationIssue(
          LevelIssueCode.duplicateId,
          'World id "${world.id}" is listed twice',
          entityId: world.id,
        ),
      );
    }
    for (final levelId in world.levels) {
      if (!levelIds.add(levelId)) {
        report.add(
          path,
          ValidationIssue(
            LevelIssueCode.duplicateId,
            'Level id "$levelId" is listed twice',
            entityId: levelId,
          ),
        );
      }
      if (_levelIdPattern.firstMatch(levelId)?.group(1) != world.id) {
        report.add(
          path,
          ValidationIssue(
            LevelIssueCode.fileFormat,
            'Level id "$levelId" should be ${world.id}_<nnn>',
            entityId: levelId,
          ),
        );
      }
    }
  }
  return manifest;
}

LevelDefinition? _readLevel(String path, LevelParser parser, _Report report) {
  final source = _readFile(path, report);
  if (source == null) return null;
  try {
    return parser.parse(source, name: path);
  } on LevelLoadException catch (e) {
    report.addAll(path, e.issues);
    return null;
  }
}

String? _readFile(String path, _Report report) {
  try {
    return File(path).readAsStringSync();
  } on FileSystemException catch (e) {
    report.add(
      path,
      ValidationIssue(
        LevelIssueCode.fileFormat,
        'Cannot read file: ${e.osError?.message ?? e.message}',
      ),
    );
    return null;
  }
}

/// Prints issues as they are found and counts them.
final class _Report {
  _Report(this._out);

  final StringSink _out;
  int errors = 0;
  int warnings = 0;

  void add(String path, ValidationIssue issue) {
    issue.isError ? errors++ : warnings++;
    _out.writeln('$path: $issue');
  }

  void addAll(String path, Iterable<ValidationIssue> issues) {
    for (final issue in issues) {
      add(path, issue);
    }
  }
}

/// L009 and the static part of L010 for levels whose solutions live in
/// [solutionsDir] as `<worldId>/<levelId>.solution.json`.
///
/// A missing file is an error when [required] (CI) and a warning otherwise
/// (docs/05-level-format-spec.md §4).
LevelCheck solutionCheck(String solutionsDir, {required bool required}) =>
    (level) {
      final path = p.join(
        solutionsDir,
        level.worldId,
        '${level.id}.solution.json',
      );
      final file = File(path);
      if (!file.existsSync()) {
        const message = 'No solution file';
        return [
          if (required)
            ValidationIssue(LevelIssueCode.missingSolution, '$message: $path')
          else
            ValidationIssue.warning(
              LevelIssueCode.missingSolution,
              '$message: $path',
            ),
        ];
      }
      final Solution solution;
      try {
        solution = Solution.fromJson(jsonDecode(file.readAsStringSync()));
      } on FormatException catch (e) {
        return [
          ValidationIssue(
            LevelIssueCode.solutionFails,
            'Malformed solution $path: ${e.message}',
          ),
        ];
      }
      final expect = solution.expectation;
      return [
        if (solution.levelId != level.id)
          ValidationIssue(
            LevelIssueCode.solutionFails,
            'Solution is for "${solution.levelId}", not "${level.id}"',
          ),
        if (expect.result != SolutionResult.won)
          const ValidationIssue(
            LevelIssueCode.solutionFails,
            'Solution must expect "won"',
          ),
        if (expect.moves > level.stars.maxMoves)
          ValidationIssue(
            LevelIssueCode.solutionFails,
            'Solution uses ${expect.moves} moves; stars.maxMoves is '
            '${level.stars.maxMoves}',
          ),
      ];
    };
