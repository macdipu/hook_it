// Fails if a layer imports something it must not
// (docs/16-coding-standards.md §2, AGENTS.md rule 4).
//
// Usage: dart run tool/check_imports.dart [-h]
// Exit codes: 0 clean, 1 violations, 64 bad arguments.
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'cli_args.dart';

const _rules = <String, List<String>>{
  'lib/simulation': [
    'package:flutter/',
    'package:material_ui/',
    'package:flame',
    'package:forge2d/',
    'package:bloc/',
    'package:flutter_bloc/',
    'package:hook_it/game/',
    'package:hook_it/features/',
    'package:hook_it/app_state/',
  ],
  'lib/levels': [
    'package:flame',
    'package:bloc/',
    'package:flutter_bloc/',
    'package:hook_it/game/',
    'package:hook_it/features/',
  ],
  'lib/data': ['package:hook_it/features/', 'package:hook_it/game/'],
};

final _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

final ArgParser _parser = ArgParser()
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help');

String get _usage =>
    'Checks layer import boundaries.\n\n'
    'Usage: dart run tool/check_imports.dart [options]\n\n'
    'Options:\n${_parser.usage}';

void main(List<String> args) {
  exitCode = runCheckImports(args, out: stdout, err: stderr);
}

/// Runs the tool with [args], writing to [out] and [err], and returns the
/// exit code.
int runCheckImports(
  List<String> args, {
  required StringSink out,
  required StringSink err,
}) {
  try {
    final results = parseArgs(_parser, args);
    if (results.rest.isNotEmpty) {
      throw FormatException('Unknown argument: ${results.rest.first}');
    }
    if (results.flag('help')) {
      out.writeln(_usage);
      return exitOk;
    }
  } on FormatException catch (e) {
    err
      ..writeln(e.message)
      ..writeln(_usage);
    return exitUsage;
  }
  final violations = <String>[];
  for (final MapEntry(key: folder, value: banned) in _rules.entries) {
    final dir = Directory(folder);
    if (!dir.existsSync()) continue;
    final files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => p.extension(f.path) == '.dart');
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final uri = _import.firstMatch(lines[i])?.group(1);
        if (uri == null) continue;
        if (banned.any(uri.startsWith)) {
          violations.add('${file.path}:${i + 1}: $folder must not import $uri');
        }
      }
    }
  }
  if (violations.isEmpty) {
    out.writeln('Import boundaries OK.');
    return exitOk;
  }
  violations.forEach(err.writeln);
  return exitFailed;
}
