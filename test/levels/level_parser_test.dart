import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/vec2.dart';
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

  test('reads falling platforms and branches with contract defaults', () {
    final json = validLevelJson()
      ..['mechanisms'] = [
        {
          'id': 'fp1',
          'kind': 'fallingPlatform',
          'position': [5, 9],
          'size': [2, 0.3],
        },
        {
          'id': 'br1',
          'kind': 'branch',
          'position': [1, 6],
          'length': 2,
          'angle': -20,
        },
        {
          'id': 'br2',
          'kind': 'branch',
          'position': [1, 6],
          'length': 2,
          'angle': 10,
          'stiffness': 3,
          'damping': 0.2,
          'breakForce': 60,
        },
      ];
    final [p, b1, b2] = parser.parseJson(json).mechanisms;
    expect(
      p,
      const FallingPlatformDef(
        id: 'fp1',
        position: Vec2(5, 9),
        size: Vec2(2, 0.3),
      ),
    );
    expect((p as FallingPlatformDef).angle, 0);
    expect(p.fallDelay, 1.0);
    expect(b1, isA<BranchDef>());
    final branch = b1 as BranchDef;
    expect(branch.angle, -20);
    expect(branch.stiffness, 2.0);
    expect(branch.damping, 0.5);
    expect(branch.breakForce, isNull);
    expect((b2 as BranchDef).breakForce, 60);
    expect(b2.stiffness, 3);
  });

  test('reads pulleys, conveyors and cogs with contract defaults', () {
    const platform = {
      'position': [3, 6],
      'size': [1, 0.2],
    };
    final json = validLevelJson()
      ..['mechanisms'] = [
        {
          'id': 'pu1',
          'kind': 'pulley',
          'platformA': platform,
          'platformB': platform,
        },
        {
          'id': 'cv1',
          'kind': 'conveyor',
          'position': [5, 9],
          'size': [2, 0.3],
          'speed': -1.5,
        },
        {
          'id': 'cog1',
          'kind': 'cog',
          'position': [5, 9],
          'radius': 0.8,
          'speed': 90,
        },
        {
          'id': 'cog2',
          'kind': 'cog',
          'position': [5, 9],
          'radius': 1,
          'speed': -45,
          'teeth': 12,
          'running': false,
        },
      ];
    final [pulley, belt, cog1, cog2] = parser.parseJson(json).mechanisms;
    expect((pulley as PulleyDef).ratio, 1);
    expect(pulley.travel, 2);
    expect((belt as ConveyorDef).running, isTrue);
    expect(
      cog1,
      const CogDef(id: 'cog1', position: Vec2(5, 9), radius: 0.8, speed: 90),
    );
    expect((cog1 as CogDef).teeth, 8);
    expect(cog1.running, isTrue);
    expect((cog2 as CogDef).teeth, 12);
    expect(cog2.running, isFalse);
  });

  test('a branch without angle or with an unknown key is L000', () {
    final cases = <Map<String, dynamic>>[
      {
        'id': 'br1',
        'kind': 'branch',
        'position': [1, 6],
        'length': 2,
      },
      {
        'id': 'fp1',
        'kind': 'fallingPlatform',
        'position': [5, 9],
        'size': [2, 0.3],
        'delay': 1,
      },
    ];
    for (final mechanism in cases) {
      final json = validLevelJson()..['mechanisms'] = [mechanism];
      expect(
        () => parser.parseJson(json),
        _throwsIssue(LevelIssueCode.fileFormat),
      );
    }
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
