import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/levels/level_parser.dart';

import '../../tool/new_level.dart';

void main() {
  late Directory root;

  File at(String path) => File('${root.path}/$path');

  setUp(() {
    root = Directory.systemTemp.createTempSync('new_level');
    at('assets/levels/manifest.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        File('assets/levels/manifest.json').readAsStringSync(),
      );
    at('pubspec.yaml')
        .writeAsStringSync(File('pubspec.yaml').readAsStringSync());
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<dynamic> worlds() =>
      (jsonDecode(at('assets/levels/manifest.json').readAsStringSync())
              as Map<String, dynamic>)['worlds']
          as List;

  test('knows every theme of the game', () {
    expect(kThemes, WorldTheme.values.map((t) => t.name));
  });

  test('rewriting the manifest changes nothing by itself', () {
    final text = File('assets/levels/manifest.json').readAsStringSync();
    expect(manifestText(jsonDecode(text) as Map<String, dynamic>), text);
  });

  test('starts a new world', () {
    final written = createLevel(
      parseNewLevelArgs([
        'w9_001',
        '--world-name=Harbour',
        '--theme=forest',
        '--name=Low "Tide"',
      ]),
      root,
    );
    expect(written, contains('pubspec.yaml'));
    final level = const LevelParser().parse(
      at('assets/levels/w9/w9_001.json').readAsStringSync(),
    );
    expect((level.id, level.worldId, level.index), ('w9_001', 'w9', 1));
    expect(level.name, 'Low "Tide"');
    expect(worlds().last, {
      'id': 'w9',
      'name': 'Harbour',
      'theme': 'forest',
      'unlockStars': 70,
      'levels': ['w9_001'],
    });
    expect(
      at('pubspec.yaml').readAsStringSync(),
      allOf(
        contains('    - assets/levels/w9/\n'),
        contains('    - assets/solutions/w9/\n'),
      ),
    );
    expect(Directory('${root.path}/assets/solutions/w9').existsSync(), isTrue);
    expect(at('levels/briefs/w9_001.md').existsSync(), isTrue);
  });

  test('adds a level to a world it already has', () {
    final pubspec = at('pubspec.yaml').readAsStringSync();
    createLevel(parseNewLevelArgs(['w3_021']), root);
    final w3 = worlds()[2] as Map<String, dynamic>;
    expect((w3['levels'] as List).last, 'w3_021');
    expect(at('pubspec.yaml').readAsStringSync(), pubspec);
  });

  test('refuses gaps, nameless worlds and existing files', () {
    for (final args in [
      ['w3_023'],
      ['w3_020'],
      ['w9_001'],
      ['w9_002', '--world-name=X'],
    ]) {
      expect(
        () => createLevel(parseNewLevelArgs(args), root),
        throwsA(isA<NewLevelException>()),
        reason: '$args',
      );
    }
    at('levels/briefs/w3_021.md')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('mine');
    expect(run(['w3_021'], root), 1);
    expect(at('levels/briefs/w3_021.md').readAsStringSync(), 'mine');
    expect(at('assets/levels/w3/w3_021.json').existsSync(), isFalse);
  });

  test('rejects bad arguments', () {
    for (final args in [
      <String>[],
      ['level1'],
      ['w1_000'],
      ['w4_001', '--theme=moon'],
      ['w4_001', '--unlock-stars=-1'],
    ]) {
      expect(() => parseNewLevelArgs(args), throwsFormatException);
    }
    expect(run(['--help'], root), 0);
    expect(run([], root), 64);
  });
}
