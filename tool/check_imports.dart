// Fails if a layer imports something it must not
// (docs/16-coding-standards.md §2, AGENTS.md rule 4).
//
// Usage: dart run tool/check_imports.dart
import 'dart:io';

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

void main() {
  final violations = <String>[];
  for (final MapEntry(key: folder, value: banned) in _rules.entries) {
    final dir = Directory(folder);
    if (!dir.existsSync()) continue;
    final files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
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
    stdout.writeln('Import boundaries OK.');
    return;
  }
  violations.forEach(stderr.writeln);
  exitCode = 1;
}
