import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/model/vec2.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/levels/model/fixtures/$name').readAsStringSync())
        as Map<String, dynamic>;

/// Encodes and decodes through a JSON string, as a file round trip would.
Map<String, dynamic> _viaString(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

void main() {
  group('LevelDefinition', () {
    late LevelDefinition level;

    setUp(() => level = LevelDefinition.fromJson(_fixture('w1_007.json')));

    test('reads the docs/05 example', () {
      expect(level.id, 'w1_007');
      expect(level.world.gravity, const Vec2(0, 10));
      expect(level.launcher.minAngle, -170);
      expect(level.payloads.single.kind, PayloadKind.rubberBall);
      expect(level.payloads.single.isRequired, isTrue);
      expect(level.solids.first, isA<BoxSolidDef>());
      expect((level.solids.last as PolySolidDef).material, SolidMaterial.metal);
      final lever = level.mechanisms.first as LeverDef;
      expect(lever.links.single.action, LinkAction.open);
      expect(level.mechanisms.last, isA<GateDef>());
      expect(level.hazards.single, isA<SpikesDef>());
      expect(level.gears, hasLength(2));
      expect(level.stars.maxMoves, 3);
      expect(level.tutorial, isNull);
    });

    test('round-trips through JSON', () {
      final again = LevelDefinition.fromJson(_viaString(level.toJson()));
      expect(again, level);
    });

    test('rejects unknown keys', () {
      final json = _fixture('w1_007.json')..['speedrun'] = true;
      expect(() => LevelDefinition.fromJson(json), throwsA(isA<Exception>()));
    });

    test('rejects a malformed position', () {
      expect(() => Vec2.fromJson(const [1]), throwsFormatException);
    });
  });

  test('every union variant round-trips', () {
    final defs = <Object>[
      const SolidDef.circle(id: 's', position: Vec2(1, 2), radius: 0.5),
      const SolidDef.chain(id: 'c', points: [Vec2.zero, Vec2(1, 1)]),
      const MechanismDef.platform(
        id: 'm',
        position: Vec2(1, 1),
        size: Vec2(2, 0.3),
        movement: MovementDef(path: [Vec2(1, 1), Vec2(5, 1)], period: 4),
      ),
      const MechanismDef.pulley(
        id: 'pu',
        platformA: PulleyPlatformDef(position: Vec2(2, 8), size: Vec2(1, 0.2)),
        platformB: PulleyPlatformDef(position: Vec2(6, 8), size: Vec2(1, 0.2)),
      ),
      const MechanismDef.seesaw(
        id: 'ss',
        position: Vec2(5, 10),
        size: Vec2(4, 0.2),
        pivot: Vec2(5, 10.2),
      ),
      const MechanismDef.spring(id: 'sp', position: Vec2(3, 16), power: 9),
      const MechanismDef.button(
        id: 'b',
        position: Vec2(4, 16),
        size: Vec2(1, 0.2),
        massThreshold: 2,
      ),
      const MechanismDef.conveyor(
        id: 'cv',
        position: Vec2(5, 12),
        size: Vec2(4, 0.3),
        speed: 2,
      ),
      const MechanismDef.cog(
        id: 'cog',
        position: Vec2(5, 12),
        radius: 1,
        speed: 90,
      ),
      const HazardDef.saw(id: 'saw', position: Vec2(5, 5), radius: 0.6),
      const HazardDef.fire(id: 'f', position: Vec2(5, 5), size: Vec2(1, 1)),
      const HazardDef.electric(
        id: 'e',
        from: Vec2(1, 1),
        to: Vec2(1, 4),
        period: 2,
        onTicks: 60,
      ),
      const ZoneDef.water(id: 'w', position: Vec2(5, 15), size: Vec2(10, 3)),
      const ZoneDef.wind(
        id: 'wi',
        position: Vec2(5, 5),
        size: Vec2(2, 6),
        direction: -90,
        strength: 8,
      ),
      const ZoneDef.lowGravity(
        id: 'lg',
        position: Vec2(5, 5),
        size: Vec2(2, 2),
        gravityScale: 0.3,
      ),
    ];
    for (final def in defs) {
      final round = switch (def) {
        final SolidDef d => SolidDef.fromJson(_viaString(d.toJson())),
        final MechanismDef d => MechanismDef.fromJson(_viaString(d.toJson())),
        final HazardDef d => HazardDef.fromJson(_viaString(d.toJson())),
        final ZoneDef d => ZoneDef.fromJson(_viaString(d.toJson())),
        _ => throw StateError('unexpected $def'),
      };
      expect(round, def, reason: '$def');
    }
  });

  test('LevelManifest round-trips', () {
    const manifest = LevelManifest(
      schemaVersion: 1,
      worlds: [
        WorldEntry(
          id: 'w1',
          name: 'Workshop',
          theme: 'workshop',
          unlockStars: 0,
          levels: ['w1_001', 'w1_002'],
        ),
      ],
    );
    expect(LevelManifest.fromJson(_viaString(manifest.toJson())), manifest);
  });
}
