import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/level_constants.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/level_validator.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/validation_issue.dart';

import 'level_test_helpers.dart';

const _validator = LevelValidator();

List<ValidationIssue> _validate(Map<String, dynamic> json) =>
    _validator.validate(LevelDefinition.fromJson(json));

Set<String> _codes(Map<String, dynamic> json) => {
  for (final i in _validate(json)) i.code,
};

void main() {
  test('the valid fixture has no issues', () {
    expect(_validate(validLevelJson()), isEmpty);
  });

  test('the sandbox level has no issues', () {
    final source = File('assets/levels/sandbox.json').readAsStringSync();
    expect(_validator.validate(const LevelParser().parse(source)), isEmpty);
  });

  test('L001 schemaVersion other than the current one', () {
    final json = validLevelJson()..['schemaVersion'] = 2;
    expect(_codes(json), {LevelIssueCode.schemaVersion});
  });

  group('L002', () {
    test('duplicate ids across entity lists', () {
      final json = validLevelJson();
      entity(json, 'gears', 'g1')['id'] = 'p1';
      final issues = _validate(json);
      expect(issues.single.code, LevelIssueCode.duplicateId);
      expect(issues.single.entityId, 'p1');
      expect(issues.single.isError, isTrue);
    });

    test('reports each duplicate once', () {
      final json = validLevelJson();
      entity(json, 'zones', 'z2')['id'] = 'z1';
      entity(json, 'zones', 'z3')['id'] = 'z1';
      expect(_validate(json), hasLength(1));
    });
  });

  group('L003', () {
    test('delivery to a missing target', () {
      final json = validLevelJson();
      (listOf(json, 'deliveries').first as Map)['targetId'] = 'nope';
      expect(_codes(json), {LevelIssueCode.badReference});
    });

    test('delivery of a missing payload', () {
      final json = validLevelJson();
      (listOf(json, 'deliveries').first as Map)['payloadId'] = 'nope';
      expect(_codes(json), {LevelIssueCode.badReference});
    });

    test('delivery of a tag no payload has', () {
      final json = validLevelJson();
      (listOf(json, 'deliveries').last as Map)['tag'] = 'nope';
      expect(_codes(json), {LevelIssueCode.badReference});
    });

    test('delivery with both or neither payloadId and tag', () {
      final both = validLevelJson();
      (listOf(both, 'deliveries').first as Map)['tag'] = 'fruit';
      expect(_codes(both), {LevelIssueCode.badReference});
      final neither = validLevelJson();
      (listOf(neither, 'deliveries').first as Map).remove('payloadId');
      expect(_codes(neither), {LevelIssueCode.badReference});
    });

    test('target that does not accept the delivered payload', () {
      final json = validLevelJson();
      entity(json, 'targets', 't1')['accepts'] = ['tag:fruit'];
      final issue = _validate(json).single;
      expect(issue.code, LevelIssueCode.badReference);
      expect(issue.entityId, 't1');
    });

    test('accepts entry naming a missing payload or tag', () {
      final json = validLevelJson();
      entity(json, 'targets', 't1')['accepts'] = [
        'p1',
        'tag:fruit',
        'ghost',
        'tag:ghost',
      ];
      expect(_validate(json), hasLength(2));
      expect(_codes(json), {LevelIssueCode.badReference});
    });
  });

  group('L004', () {
    test('payload outside the world', () {
      final json = validLevelJson();
      entity(json, 'payloads', 'p1')['position'] = [10.5, 12];
      final issue = _validate(json).single;
      expect(issue.code, LevelIssueCode.outOfBounds);
      expect(issue.entityId, 'p1');
    });

    test('launcher, poly point, electric end and path point', () {
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [-0.1, 15];
      (entity(json, 'solids', 'ledge')['points'] as List)[1] = [10.2, 10];
      entity(json, 'hazards', 'h4')['to'] = [9, 18];
      ((entity(json, 'anchors', 'a2')['movement'] as Map)['path'] as List)[1] =
          [8, -1];
      final issues = _validate(json)
          .where((i) => i.code == LevelIssueCode.outOfBounds)
          .toList();
      expect(issues.map((i) => i.entityId), [null, 'a2', 'ledge', 'h4']);
    });

    test('points on the edge are inside', () {
      final json = validLevelJson();
      entity(json, 'gears', 'g1')['position'] = [10, 17.78];
      expect(_validate(json), isEmpty);
    });
  });

  group('L005', () {
    test('launcher inside a box', () {
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [5, 17.5];
      expect(_validate(json).single.entityId, 'floor');
    });

    test('rotated box respects its angle in degrees', () {
      // "tilted" is 2 × 0.3 m at [2, 9], rotated 30° clockwise (y down).
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [2.8, 9.45];
      expect(_validate(json).single.entityId, 'tilted');
      (json['launcher'] as Map)['position'] = [2.8, 8.6];
      expect(_validate(json), isEmpty);
    });

    test('launcher inside a circle', () {
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [6.3, 9.3];
      expect(_codes(json), {LevelIssueCode.launcherInSolid});
    });

    test('launcher inside a poly', () {
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [8, 10.2];
      expect(_codes(json), {LevelIssueCode.launcherInSolid});
    });

    test('chains are ignored', () {
      final json = validLevelJson();
      (json['launcher'] as Map)['position'] = [3, 16.5];
      expect(_validate(json), isEmpty);
    });
  });

  group('L006', () {
    List<ValidationIssue> poly(List<List<num>> points) {
      final json = validLevelJson();
      entity(json, 'solids', 'ledge')['points'] = points;
      return _validate(json);
    }

    test('accepts a clockwise convex polygon', () {
      expect(
        poly([
          [6, 10],
          [9, 10],
          [9, 11],
        ]),
        isEmpty,
      );
    });

    test('rejects counter-clockwise', () {
      final issue = poly([
        [6, 10],
        [9, 11],
        [9, 10],
      ]).single;
      expect(issue.code, LevelIssueCode.badPolygon);
      expect(issue.message, contains('counter-clockwise'));
    });

    test('rejects concave', () {
      final issue = poly([
        [6, 10],
        [9, 10],
        [7, 10.5],
        [9, 11],
        [6, 11],
      ]).single;
      expect(issue.message, contains('not convex'));
    });

    test('rejects a self-intersecting star', () {
      final issue = poly([
        [7, 8],
        [8.2, 11.6],
        [5.1, 9.4],
        [8.9, 9.4],
        [5.8, 11.6],
      ]).single;
      expect(issue.code, LevelIssueCode.badPolygon);
    });

    test('rejects collinear points and bad vertex counts', () {
      expect(
        poly([
          [6, 10],
          [7, 10],
          [8, 10],
          [8, 11],
        ]).single.code,
        LevelIssueCode.badPolygon,
      );
      expect(
        poly([
          [6, 10],
          [9, 10],
        ]).single.code,
        LevelIssueCode.badPolygon,
      );
      final nine = [
        for (var i = 0; i < kMaxPolyVertices + 1; i++)
          [5 + 2 * math.cos(_step * i), 10 + 2 * math.sin(_step * i)],
      ];
      expect(poly(nine).single.message, contains('9 vertices'));
    });
  });

  test('L007 maxMoves below 1', () {
    final json = validLevelJson();
    (json['stars'] as Map)['maxMoves'] = 0;
    expect(_codes(json), {LevelIssueCode.maxMoves});
  });

  test('L008 link to a missing mechanism', () {
    final json = validLevelJson();
    ((entity(json, 'mechanisms', 'button1')['links'] as List).single
            as Map)['targetId'] =
        'nope';
    final issue = _validate(json).single;
    expect(issue.code, LevelIssueCode.badLink);
    expect(issue.entityId, 'button1');
  });

  test('L011 small objects are warnings', () {
    final json = validLevelJson();
    entity(json, 'solids', 'rock')['radius'] = 0.04;
    entity(json, 'mechanisms', 'gate1')['size'] = [0.05, 2.5];
    final issues = _validate(json);
    expect(issues.map((i) => i.code), everyElement(LevelIssueCode.tooSmall));
    expect(issues.map((i) => i.entityId), ['rock', 'gate1']);
    expect(issues.every((i) => !i.isError), isTrue);
  });

  test('L012 too many dynamic bodies is a warning', () {
    final json = validLevelJson();
    // The fixture has 2 payloads + lever + seesaw + 3 pulley bodies = 7.
    const extra = kMaxDynamicBodies - 7 + 1;
    listOf(json, 'payloads').addAll([
      for (var i = 0; i < extra; i++)
        {
          'id': 'x$i',
          'kind': 'rubberBall',
          'position': [5, 5],
        },
    ]);
    final issue = _validate(json).single;
    expect(issue.code, LevelIssueCode.tooManyBodies);
    expect(issue.isError, isFalse);
    listOf(json, 'payloads').removeLast();
    expect(_validate(json), isEmpty);
  });

  group('World 2 mechanisms', () {
    Map<String, dynamic> withW2({
      Map<String, dynamic> platform = const {},
      Map<String, dynamic> branch = const {},
    }) => validLevelJson()
      ..['mechanisms'] = [
        ...listOf(validLevelJson(), 'mechanisms'),
        {
          'id': 'fp1',
          'kind': 'fallingPlatform',
          'position': [5, 9],
          'size': [2, 0.3],
          ...platform,
        },
        {
          'id': 'br1',
          'kind': 'branch',
          'position': [1, 6],
          'length': 2,
          'angle': 0,
          ...branch,
        },
      ];

    List<ValidationIssue> issues(Map<String, dynamic> json) =>
        _validate(json).where((i) => i.entityId != null).toList();

    test('a valid falling platform and branch have no issues', () {
      expect(_validate(withW2()), isEmpty);
    });

    test('L013 non-positive falling platform size', () {
      final found = issues(
        withW2(
          platform: {
            'size': [0, 0.3],
          },
        ),
      );
      final bad = found.where((i) => i.code == LevelIssueCode.badValue);
      expect(bad.single.entityId, 'fp1');
      expect(bad.single.isError, isTrue);
    });

    test('L013 negative fallDelay; 0 is allowed', () {
      expect(_codes(withW2(platform: {'fallDelay': -0.5})), {
        LevelIssueCode.badValue,
      });
      expect(_validate(withW2(platform: {'fallDelay': 0})), isEmpty);
    });

    test('L013 bad branch length, stiffness, damping and breakForce', () {
      for (final field in <Map<String, dynamic>>[
        {'length': 0},
        {'stiffness': 0},
        {'damping': -0.1},
        {'breakForce': 0},
      ]) {
        final found = _validate(withW2(branch: field))
            .where((i) => i.code == LevelIssueCode.badValue)
            .toList();
        expect(found.single.entityId, 'br1', reason: '$field');
        expect(found.single.isError, isTrue);
      }
      expect(_validate(withW2(branch: {'breakForce': 40})), isEmpty);
    });

    test('L004 checks the branch root and platform centre', () {
      final json = withW2(
        branch: {
          'position': [-1, 6],
        },
        platform: {
          'position': [5, 99],
        },
      );
      final out = _validate(json)
          .where((i) => i.code == LevelIssueCode.outOfBounds);
      expect(out.map((i) => i.entityId).toSet(), {'fp1', 'br1'});
    });

    test('L011 short branch is a warning', () {
      final issue = _validate(withW2(branch: {'length': 0.05})).single;
      expect(issue.code, LevelIssueCode.tooSmall);
      expect(issue.isError, isFalse);
    });
  });

  group('World 3 mechanisms', () {
    Map<String, dynamic> withW3({
      Map<String, dynamic> pulley = const {},
      Map<String, dynamic> cog = const {},
    }) => validLevelJson()
      ..['mechanisms'] = [
        ...listOf(validLevelJson(), 'mechanisms'),
        {
          'id': 'pu2',
          'kind': 'pulley',
          'platformA': {
            'position': [3, 6],
            'size': [1, 0.2],
          },
          'platformB': {
            'position': [6, 6],
            'size': [1, 0.2],
          },
          ...pulley,
        },
        {
          'id': 'cog1',
          'kind': 'cog',
          'position': [5, 9],
          'radius': 0.8,
          'speed': 90,
          ...cog,
        },
      ];

    test('a valid pulley and cog have no issues', () {
      expect(_validate(withW3()), isEmpty);
    });

    test('L013 bad pulley ratio, travel and platform size', () {
      for (final field in <Map<String, dynamic>>[
        {'ratio': 0},
        {'ratio': -1},
        {'travel': 0},
        {
          'platformB': {
            'position': [6, 6],
            'size': [1, 0],
          },
        },
      ]) {
        final found = _validate(withW3(pulley: field))
            .where((i) => i.code == LevelIssueCode.badValue)
            .toList();
        expect(found.single.entityId, 'pu2', reason: '$field');
        expect(found.single.isError, isTrue);
      }
    });

    test('L013 bad cog radius and tooth count', () {
      for (final field in <Map<String, dynamic>>[
        {'radius': 0},
        {'teeth': 0},
        {'teeth': kMinCogTeeth - 1},
        {'teeth': kMaxCogTeeth + 1},
      ]) {
        final found = _validate(withW3(cog: field))
            .where((i) => i.code == LevelIssueCode.badValue)
            .toList();
        expect(found.single.entityId, 'cog1', reason: '$field');
        expect(found.single.isError, isTrue);
      }
    });

    test('L014 fast tooth tips are a warning, either way round', () {
      // 0.8 m at 450°/s = 6.3 m/s.
      for (final speed in [450, -450]) {
        final issue = _validate(withW3(cog: {'speed': speed})).single;
        expect(issue.code, LevelIssueCode.tooFast);
        expect(issue.entityId, 'cog1');
        expect(issue.isError, isFalse);
      }
    });

    test('L011 thin cog teeth are a warning', () {
      final issue = _validate(withW3(cog: {'radius': 0.3})).single;
      expect(issue.code, LevelIssueCode.tooSmall);
      expect(issue.message, contains('tooth width'));
    });

    test('L004 checks the cog centre', () {
      final issue = _validate(
        withW3(
          cog: {
            'position': [5, 99],
          },
        ),
      ).single;
      expect(issue.code, LevelIssueCode.outOfBounds);
      expect(issue.entityId, 'cog1');
    });
  });

  test('extra checks run after the built-in rules (L009/L010 hook)', () {
    final validator = LevelValidator(
      extraChecks: [
        (level) => [
          ValidationIssue(
            LevelIssueCode.missingSolution,
            'no solution for ${level.id}',
          ),
        ],
      ],
    );
    final issues = validator.validate(
      LevelDefinition.fromJson(validLevelJson()),
    );
    expect(issues.single.code, LevelIssueCode.missingSolution);
  });

  test('ValidationIssue formats code, severity, entity and message', () {
    const issue = ValidationIssue.warning(
      LevelIssueCode.tooSmall,
      'tiny',
      entityId: 'p1',
    );
    expect(issue.toString(), 'L011 warning [p1] tiny');
  });
}

/// Corner angle of a regular polygon with one vertex too many; increasing
/// angles run clockwise on screen (y down).
const double _step = 2 * math.pi / (kMaxPolyVertices + 1);
