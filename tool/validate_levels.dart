// Validates the level manifest, every level it lists and the sandbox level
// (docs/05-level-format-spec.md §4). Exit code 1 on any error, 0 when only
// warnings are found, 64 on bad arguments.
//
// Usage: dart run tool/validate_levels.dart [options]
import 'dart:io';

import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/level_validator.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/validation_issue.dart';

const _usage = '''
Validates level JSON files.

Usage: dart run tool/validate_levels.dart [options]

Options:
  --levels-dir=<dir>   Folder with manifest.json and <worldId>/<levelId>.json
                       (default: assets/levels)
  --sandbox=<file>     Sandbox level to validate as well
                       (default: <levels-dir>/sandbox.json)
  --no-sandbox         Skip the sandbox level
  -h, --help           Show this help

Prints one line per issue: <path>: <CODE> <severity> [<entity>] <message>.
Exits with 1 if any error is found, 0 if only warnings are found.''';

const _exitOk = 0;
const _exitErrors = 1;
const _exitUsage = 64;

final RegExp _levelIdPattern = RegExp(r'^(w\d+)_\d+$');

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
  var levelsDir = 'assets/levels';
  String? sandbox;
  var checkSandbox = true;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    String value(String name) {
      if (arg.startsWith('$name=')) return arg.substring(name.length + 1);
      if (i + 1 < args.length) return args[++i];
      throw FormatException('Missing value for $name');
    }

    try {
      switch (arg) {
        case '-h' || '--help':
          out.writeln(_usage);
          return _exitOk;
        case '--no-sandbox':
          checkSandbox = false;
        case _ when _isOption(arg, '--levels-dir'):
          levelsDir = value('--levels-dir');
        case _ when _isOption(arg, '--sandbox'):
          sandbox = value('--sandbox');
        default:
          throw FormatException('Unknown argument: $arg');
      }
    } on FormatException catch (e) {
      err
        ..writeln(e.message)
        ..writeln(_usage);
      return _exitUsage;
    }
  }

  final report = _Report(out);
  const parser = LevelParser();
  const validator = LevelValidator();

  final manifestPath = '$levelsDir/manifest.json';
  final manifest = _readManifest(manifestPath, parser, report);
  if (manifest != null) {
    var levelCount = 0;
    for (final world in manifest.worlds) {
      for (final levelId in world.levels) {
        levelCount++;
        final path = '$levelsDir/${world.id}/$levelId.json';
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

  if (checkSandbox) {
    final path = sandbox ?? '$levelsDir/sandbox.json';
    final level = _readLevel(path, parser, report);
    if (level != null) report.addAll(path, validator.validate(level));
  }

  out.writeln('${report.errors} errors, ${report.warnings} warnings.');
  return report.errors > 0 ? _exitErrors : _exitOk;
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

bool _isOption(String arg, String name) =>
    arg == name || arg.startsWith('$name=');
