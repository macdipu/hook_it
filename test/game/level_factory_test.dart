import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/simulation/entity_ref.dart';

import 'level_fixtures.dart';

double deg(double d) => d * math.pi / 180;

void main() {
  setUpAll(initializeForge2D);

  group('LevelFactory on sandbox.json', () {
    late BuiltLevel level;
    late LevelEntities e;

    setUp(() {
      level = BuiltLevel(loadLevelFile('assets/levels/sandbox.json'));
      e = level.entities;
    });
    tearDown(() => level.dispose());

    test('creates every entity in file order', () {
      expect(e.payloadIds, ['p1', 'p2', 'p3', 'p4', 'p5', 'p6']);
      expect(e.anchors.keys, ['a1', 'a2', 'a3']);
      expect(e.targetIds, ['t1']);
      expect(e.solids.keys, ['floor', 'wallL', 'wallR', 'shelf', 'ramp']);
      expect(e.mechanisms.keys, [
        'lever1',
        'gate1',
        'fall1',
        'branch1',
        'pulley1',
        'belt1',
        'cog1',
      ]);
      expect(e.zones.keys, ['water1', 'wind1']);
      expect(e.gearIds, ['g1']);
      // launcher + 6 payloads + 3 anchors + 1 target + 5 solids
      // + lever (pivot + arm) + gate + falling platform + branch (root +
      // limb) + pulley (2 platforms, rail root, rocker) + belt + cog
      // + 2 zones + 1 gear.
      expect(level.world.bodies, hasLength(31));
    });

    test('payloads draw above targets, solids and the launcher', () {
      int layer(Object c) => LevelFactory.renderLayerOf(c as Component);
      final payload = layer(e.payloads['p1']!);
      expect(payload, greaterThan(layer(e.targets['t1']!)));
      expect(payload, greaterThan(layer(e.solids['shelf']!)));
      expect(payload, greaterThan(layer(e.launcher)));
      expect(layer(e.zones['water1']!), lessThan(layer(e.targets['t1']!)));
    });

    test('every body and shape carries an EntityRef', () {
      for (final body in level.world.bodies) {
        expect(body.userData, isA<EntityRef>(), reason: '$body');
        for (final shape in body.shapes) {
          expect(entityRefOf(shape), isNotNull);
        }
      }
      expect(
        e.payloads['p1']!.body.shapes.single.userData,
        const EntityRef(EntityKind.payload, 'p1'),
      );
    });

    test('collision filters follow docs/04 §4', () {
      Filter filterOf(Body b) => b.shapes.first.filter;
      final payload = filterOf(e.payloads['p1']!.body);
      expect(payload.categoryBits, kCategoryPayload);
      expect(payload.maskBits, kMaskPayload);
      final solid = filterOf(e.solids['floor']!.body);
      expect(solid.categoryBits, kCategorySolid);
      expect(solid.maskBits, kMaskSolid);
      final target = e.targets['t1']!.body.shapes.single;
      expect(target.isSensor, isTrue);
      expect(target.filter.categoryBits, kCategoryTarget);
      final anchor = filterOf(e.anchors['a1']!.body);
      expect(anchor.categoryBits, kCategoryAnchor);
      expect(anchor.maskBits, kCategoryQueryOnly);
      final gear = e.gears['g1']!.body.shapes.single;
      expect(gear.isSensor, isTrue);
      expect(gear.filter.categoryBits, kCategoryCollectible);
      final zone = e.zones['water1']!.body.shapes.single;
      expect(zone.filter.categoryBits, kCategoryZone);
      expect(zone.filter.maskBits, kMaskZone);
      final lever = e.mechanisms['lever1']! as LeverComponent;
      final handle = lever.body.shapes.firstWhere(
        (s) => s.filter.categoryBits == kCategoryHandle,
      );
      expect(handle.filter.maskBits, kMaskHandle);
      expect(handle.userData, const EntityRef(EntityKind.handle, 'lever1'));
    });

    test('converts degrees to radians', () {
      expect(e.launcherAngles.min, closeTo(deg(-150), 1e-12));
      expect(e.launcherAngles.max, closeTo(deg(100), 1e-12));
      final lever = e.mechanisms['lever1']! as LeverComponent;
      expect(lever.restAngle, closeTo(deg(-30), 1e-12));
      expect(lever.body.angle, closeTo(deg(-30), 1e-6));
      expect(lever.jointAngle, closeTo(deg(-30), 1e-4));
      // The arm's origin is the handle tip, 1.2 m from the pivot.
      final tip = Vector2(
        3 + 1.2 * math.cos(deg(-30)),
        6.5 + 1.2 * math.sin(deg(-30)),
      );
      expect(lever.body.position.distanceTo(tip), lessThan(1e-5));
    });

    test('exposes deliveries, required payloads and tags', () {
      expect(e.deliveries, hasLength(2));
      expect(e.deliveries.first.payloadId, 'p1');
      expect(e.deliveries.last.tag, 'heavy');
      expect(e.requiredPayloadIds, {'p1', 'p2', 'p3', 'p6'});
      expect(e.payloadTags['p2'], {'ball', 'heavy'});
    });

    test('bodyOf resolves rope ends', () {
      expect(e.bodyOf(e.launcherRef), e.launcher.body);
      expect(
        e.bodyOf(const EntityRef(EntityKind.handle, 'lever1')),
        e.mechanisms['lever1']!.body,
      );
      expect(e.bodyOf(const EntityRef(EntityKind.payload, 'nope')), isNull);
    });

    test('payloads use the material table', () {
      final iron = e.payloads['p2']!.body;
      expect(iron.mass, closeTo(7.5 * math.pi * 0.4 * 0.4, 1e-3));
      expect(e.payloads['p4']!.body.gravityScale, closeTo(-0.35, 1e-6));
    });
  });

  group('LevelFactory on the docs/05 example (w1_007)', () {
    late BuiltLevel level;

    setUp(
      () => level = BuiltLevel(
        loadLevelFile('test/levels/model/fixtures/w1_007.json'),
      ),
    );
    tearDown(() => level.dispose());

    test('builds the documented entities', () {
      final e = level.entities;
      expect(e.payloadIds, ['p1']);
      expect(e.hazards.keys, ['h1']);
      expect(e.gearIds, ['g1', 'g2']);
      expect(e.mechanisms['gate1'], isA<GateComponent>());
      expect(e.launcherPosition, Vector2(1.5, 15.5));
      final spikes = e.hazards['h1']!.body.shapes.single;
      expect(spikes.isSensor, isTrue);
      expect(spikes.filter.categoryBits, kCategoryHazard);
      expect(spikes.filter.maskBits, kMaskHazard);
      // launcher, payload, anchor, target, 2 solids, lever (2), gate,
      // spikes, 2 gears.
      expect(level.world.bodies, hasLength(12));
    });
  });

  test('adds components to the world by default', () {
    final world = LevelWorld();
    final e = const LevelFactory().build(
      loadLevelFile('assets/levels/sandbox.json'),
      world,
    );
    // One component per entity; lever pivots, branch roots and pulley parts
    // are extra bodies.
    expect(e.components, hasLength(26));
    expect(world.children.toSet(), containsAll(e.components));
    world.destroyPhysics();
  });
}
