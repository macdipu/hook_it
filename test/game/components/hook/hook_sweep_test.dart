// Explicit filters on purpose: the category is what is under test.
// ignore_for_file: avoid_redundant_argument_values

import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

void main() {
  setUpAll(initializeForge2D);

  late World world;
  late HookSweep sweep;
  final origin = Vector2.zero();

  setUp(() {
    world = World(gravity: Vector2.zero());
    sweep = HookSweep(world);
  });

  tearDown(() => world.destroy());

  Body payloadAt(String id, Vector2 p, {double radius = 0.35}) {
    final ref = EntityRef(EntityKind.payload, id);
    return world.createBody(
      BodyDef(type: BodyType.dynamic, position: p),
    )..createShape(
      Circle(radius: radius),
      ShapeDef(
        userData: ref,
        filter: Filter(categoryBits: kCategoryPayload, maskBits: kMaskPayload),
      ),
    );
  }

  Body anchorAt(String id, Vector2 p) {
    final ref = EntityRef(EntityKind.anchor, id);
    return world.createBody(BodyDef(position: p))
      ..userData = ref
      ..createShape(
        Circle(radius: 0.15),
        ShapeDef(
          isSensor: true,
          userData: ref,
          filter: Filter(categoryBits: kCategoryAnchor, maskBits: kMaskAnchor),
        ),
      );
  }

  Body handleAt(String id, Vector2 p) {
    final ref = EntityRef(EntityKind.handle, id);
    return world.createBody(BodyDef(position: p))..createShape(
      Circle(radius: 0.2),
      ShapeDef(
        isSensor: true,
        userData: ref,
        filter: Filter(categoryBits: kCategoryHandle, maskBits: kMaskHandle),
      ),
    );
  }

  Body wallAt(Vector2 p, Vector2 halfSize) =>
      world.createBody(BodyDef(position: p))..createShape(
        Polygon.box(halfSize.x, halfSize.y),
        ShapeDef(
          filter: Filter(categoryBits: kCategorySolid, maskBits: kMaskSolid),
        ),
      );

  group('HookSweep.step', () {
    test('flies kHookSpeed * kFixedDt per tick', () {
      final s = sweep.step(origin, Vector2(1, 0), 0);
      expect(s, isA<HookFlying>());
      s as HookFlying;
      expect(s.position.x, closeTo(kHookSpeed * kFixedDt, 1e-9));
      expect(s.travelled, closeTo(kHookSpeed * kFixedDt, 1e-9));
    });

    test('misses at kMaxRopeLength', () {
      final s = sweep.step(Vector2(11.9, 0), Vector2(1, 0), 11.9);
      expect(s, isA<HookMissed>());
      expect((s as HookMissed).position.x, closeTo(12, 1e-9));
    });
  });

  group('HookSweep.trace', () {
    test('hits a payload in line, at its centre of mass', () {
      payloadAt('p1', Vector2(5, 0));
      final t = sweep.trace(origin, 0);
      final r = t.result as HookHit;
      expect(r.hit, const HitInfo(HitKind.payload, 'p1'));
      expect(r.point.x, closeTo(5, 1e-5));
      expect(r.point.y, closeTo(0, 1e-5));
      expect(t.snapTarget, const EntityRef(EntityKind.payload, 'p1'));
    });

    test('a solid blocks the shot', () {
      wallAt(Vector2(3, 0), Vector2(0.2, 1));
      payloadAt('p1', Vector2(5, 0));
      anchorAt('a1', Vector2(6, 0.3));
      final t = sweep.trace(origin, 0);
      final r = t.result as HookHit;
      expect(r.hit, const HitInfo(HitKind.solid));
      expect(r.point.x, closeTo(2.8, 1e-4));
      expect(t.snapTarget, isNull);
      expect(t.end.x, closeTo(2.8, 1e-4));
    });

    test('hits a mechanism handle', () {
      handleAt('h1', Vector2(4, 0));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit, const HitInfo(HitKind.handle, 'h1'));
    });

    test('misses after kMaxRopeLength with nothing in the way', () {
      final t = sweep.trace(origin, math.pi / 2);
      expect(t.result, isA<HookMissed>());
      expect(t.end.length, closeTo(kMaxRopeLength, 1e-6));
    });

    test(
      'payload magnet: snaps within kPayloadAssistRadius of the surface',
      () {
        // Surface 0.2 m from the ray (< 0.25).
        payloadAt('near', Vector2(5, 0.35 + 0.2));
        final r = sweep.trace(origin, 0).result as HookHit;
        expect(r.hit, const HitInfo(HitKind.payload, 'near'));
        expect(r.point.y, closeTo(0.55, 1e-5));
      },
    );

    test('payload magnet: ignores payloads farther than the radius', () {
      payloadAt('far', Vector2(5, 0.35 + 0.3));
      expect(sweep.trace(origin, 0).result, isA<HookMissed>());
    });

    test('anchor magnet: snaps within kAnchorAssistRadius of the centre', () {
      anchorAt('a1', Vector2(5, kAnchorAssistRadius - 0.05));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit, const HitInfo(HitKind.anchor, 'a1'));
      expect(r.point.x, closeTo(5, 1e-5));
    });

    test('anchor magnet: ignores anchors farther than the radius', () {
      anchorAt('a1', Vector2(5, kAnchorAssistRadius + 0.05));
      expect(sweep.trace(origin, 0).result, isA<HookMissed>());
    });

    test('the closest target along the ray wins', () {
      payloadAt('p1', Vector2(7, 0));
      anchorAt('a1', Vector2(4, 0.3));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit.id, 'a1');
    });

    test('ties go to the lower entity id, whatever the creation order', () {
      anchorAt('b', Vector2(5, 0.3));
      anchorAt('a', Vector2(5, -0.3));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit.id, 'a');
    });

    test('an anchor magnet is hidden behind a solid', () {
      wallAt(Vector2(3, 0), Vector2(0.2, 0.1));
      anchorAt('a1', Vector2(5, 0.3));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit.kind, HitKind.solid);
    });

    test('a shape without an EntityRef counts as solid', () {
      world
          .createBody(BodyDef(position: Vector2(4, 0)))
          .createShape(Circle(radius: 0.3));
      final r = sweep.trace(origin, 0).result as HookHit;
      expect(r.hit, const HitInfo(HitKind.solid));
    });

    group('mechanism parts', () {
      const gateRef = EntityRef(EntityKind.mechanism, 'gate');

      Body gateAt(Vector2 p) =>
          world.createBody(
            BodyDef(type: BodyType.kinematic, position: p, userData: gateRef),
          )..createShape(
            Polygon.box(0.2, 1),
            ShapeDef(
              userData: gateRef,
              filter: Filter(
                categoryBits: kCategoryMechanism,
                maskBits: kMaskMechanism,
              ),
            ),
          );

      test('a closed gate blocks the shot like a solid', () {
        gateAt(Vector2(3, 0));
        payloadAt('p1', Vector2(5, 0));
        final t = sweep.trace(origin, 0);
        final r = t.result as HookHit;
        expect(r.hit, const HitInfo(HitKind.solid));
        expect(r.point.x, closeTo(2.8, 1e-4));
        expect(t.snapTarget, isNull);
      });

      test('a closed gate hides the payload magnet and anchor magnet', () {
        gateAt(Vector2(3, 0));
        payloadAt('near', Vector2(5, 0.35 + 0.2));
        anchorAt('a1', Vector2(6, 0.3));
        expect(
          (sweep.trace(origin, 0).result as HookHit).hit.kind,
          HitKind.solid,
        );
      });

      test('an open gate (moved away) no longer blocks', () {
        final gate = gateAt(Vector2(3, 0));
        payloadAt('p1', Vector2(5, 0));
        gate.setTransform(Vector2(3, -3), const Rot.identity());
        final r = sweep.trace(origin, 0).result as HookHit;
        expect(r.hit, const HitInfo(HitKind.payload, 'p1'));
      });

      test('a button plate (mechanism sensor) does not block', () {
        world
            .createBody(BodyDef(position: Vector2(3, 0), userData: gateRef))
            .createShape(
              Polygon.box(0.5, 0.5),
              ShapeDef(
                isSensor: true,
                userData: gateRef,
                filter: Filter(
                  categoryBits: kCategoryMechanism,
                  maskBits: kCategoryPayload,
                ),
              ),
            );
        payloadAt('p1', Vector2(5, 0));
        final r = sweep.trace(origin, 0).result as HookHit;
        expect(r.hit, const HitInfo(HitKind.payload, 'p1'));
      });

      test('a lever arm does not block; only its handle is hooked', () {
        const handleRef = EntityRef(EntityKind.handle, 'lever');
        // Arm body origin at the tip (5, 0); the arm reaches back to x = 3.
        world.createBody(
            BodyDef(
              type: BodyType.dynamic,
              position: Vector2(5, 0),
              gravityScale: 0,
              userData: handleRef,
            ),
          )
          ..createShape(
            Polygon.offsetBox(1, 0.1, center: Vector2(-1, 0)),
            ShapeDef(
              userData: gateRef,
              filter: Filter(
                categoryBits: kCategoryMechanism,
                maskBits: kMaskMechanism,
              ),
            ),
          )
          ..createShape(
            Circle(radius: 0.2),
            ShapeDef(
              isSensor: true,
              userData: handleRef,
              filter: Filter(
                categoryBits: kCategoryHandle,
                maskBits: kMaskHandle,
              ),
            ),
          );
        final r = sweep.trace(origin, 0).result as HookHit;
        expect(r.hit, const HitInfo(HitKind.handle, 'lever'));
        expect(r.point.x, closeTo(5, 1e-5));
      });
    });
  });

  group('HookProjectile', () {
    test('does nothing until launched', () {
      final hook = HookProjectile(sweep);
      expect(hook.isActive, isFalse);
      expect(hook.preStep(0), isNull);
    });

    test('ends exactly where the aim preview said it would', () {
      payloadAt('p1', Vector2(3, 4.2));
      anchorAt('a1', Vector2(-2, 6));
      wallAt(Vector2(0, 9), Vector2(5, 0.2));
      for (final angle in [0.9, 1.2, 1.5, 1.9, 2.3]) {
        final trace = sweep.trace(origin, angle);
        final hook = HookProjectile(sweep)..launch(origin, angle);
        HookStep? last;
        var ticks = 0;
        while (true) {
          last = hook.preStep(ticks++);
          if (last is! HookFlying) break;
        }
        expect(last, isNotNull);
        switch ((last, trace.result)) {
          case (final HookHit a, final HookHit b):
            expect(a.hit, b.hit, reason: 'angle $angle');
            expect(a.point, b.point);
          case (final HookMissed a, final HookMissed b):
            expect(a.position, b.position);
          default:
            fail('projectile and preview disagree at angle $angle');
        }
        expect(hook.position, trace.end);
        hook.despawn();
        expect(hook.isActive, isFalse);
      }
    });

    test('takes ceil(range / step) ticks to miss', () {
      final hook = HookProjectile(sweep)..launch(origin, 0);
      var ticks = 0;
      while (hook.preStep(ticks) is HookFlying) {
        ticks++;
      }
      expect(ticks + 1, (kMaxRopeLength / (kHookSpeed * kFixedDt)).ceil());
      expect(hook.travelled, closeTo(kMaxRopeLength - 0.5, 1e-6));
    });
  });
}
