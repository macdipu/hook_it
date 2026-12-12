import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/validation_issue.dart';

import 'level_test_helpers.dart';

Matcher _throwsIssue(String code) => throwsA(
  isA<LevelLoadException>().having((e) => e.issues.single.code, 'code', code),
);

void main() {
  const parser = LevelParser();

  test('parses a valid level; angles stay in degrees', () {
    final level = parser.parse(jsonEncode(validLevelJson()));
    expect(level.id, 'w1_001');
    expect(level.launcher.minAngle, -170);
  });

  test('rejects invalid JSON and non-objects with L000', () {
    expect(() => parser.parse('{'), _throwsIssue(LevelIssueCode.fileFormat));
    expect(() => parser.parse('[]'), _throwsIssue(LevelIssueCode.fileFormat));
  });

  test('rejects unknown keys with L000', () {
    final json = validLevelJson()..['speedrun'] = true;
    expect(
      () => parser.parseJson(json),
      _throwsIssue(LevelIssueCode.fileFormat),
    );
  });

  test('rejects wrong types, bad enums and unknown union types with L000', () {
    final cases = <void Function(Map<String, dynamic>)>[
      (j) => j['index'] = 'one',
      (j) => entity(j, 'payloads', 'p1')['kind'] = 'cheese',
      (j) => entity(j, 'solids', 'rock')['type'] = 'blob',
      (j) => j.remove('stars'),
      (j) => entity(j, 'payloads', 'p1')['position'] = [1],
    ];
    for (final mutate in cases) {
      final json = validLevelJson();
      mutate(json);
      expect(
        () => parser.parseJson(json),
        _throwsIssue(LevelIssueCode.fileFormat),
      );
    }
  });

  test('rejects missing, old-without-migration and future versions (L001)', () {
    for (final version in [null, 0, kLevelSchemaVersion + 1, '1']) {
      final json = validLevelJson()..['schemaVersion'] = version;
      expect(
        () => parser.parseJson(json),
        _throwsIssue(LevelIssueCode.schemaVersion),
        reason: '$version',
      );
    }
  });

  group('migration', () {
    // A fake v1 → v2 step that renames a key, as a real migration would.
    Map<String, dynamic> renameTitle(Map<String, dynamic> json) {
      final copy = Map.of(json);
      copy['name'] = copy.remove('title');
      return copy;
    }

    final migrating = LevelParser(
      migrations: {kLevelSchemaVersion: renameTitle},
      currentVersion: kLevelSchemaVersion + 1,
    );

    test('applies steps in order and stamps the version', () {
      final old = validLevelJson()
        ..['title'] = 'Old name'
        ..remove('name');
      final migrated = migrating.migrate(old);
      expect(migrated['name'], 'Old name');
      expect(migrated.containsKey('title'), isFalse);
      expect(migrated['schemaVersion'], kLevelSchemaVersion + 1);
    });

    test('chains several steps', () {
      final calls = <int>[];
      final parser = LevelParser(
        migrations: {
          1: (j) {
            calls.add(1);
            return j;
          },
          2: (j) {
            calls.add(2);
            return j;
          },
        },
        currentVersion: 3,
      );
      final result = parser.migrate({'schemaVersion': 1});
      expect(calls, [1, 2]);
      expect(result['schemaVersion'], 3);
    });

    test('leaves current files untouched', () {
      final json = validLevelJson()..['schemaVersion'] = 2;
      expect(migrating.migrate(json)['name'], 'Everything');
    });

    test('reports a gap in the migration chain as L001', () {
      const gap = LevelParser(currentVersion: 2);
      expect(
        () => gap.migrate(validLevelJson()),
        _throwsIssue(LevelIssueCode.schemaVersion),
      );
    });
  });

  group('parseManifest', () {
    test('reads the manifest asset', () {
      final manifest = parser.parseManifest(
        '{"schemaVersion": 1, "worlds": [{"id": "w1", "name": "Workshop", '
        '"theme": "workshop", "unlockStars": 0, "levels": []}]}',
      );
      expect(manifest.worlds.single.id, 'w1');
    });

    test('rejects other versions and bad shapes', () {
      expect(
        () => parser.parseManifest('{"schemaVersion": 2, "worlds": []}'),
        _throwsIssue(LevelIssueCode.schemaVersion),
      );
      expect(
        () => parser.parseManifest('{"schemaVersion": 1}'),
        _throwsIssue(LevelIssueCode.fileFormat),
      );
    });
  });
}
