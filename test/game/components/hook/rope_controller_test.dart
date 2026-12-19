// Ports the ADR-0008/ADR-0017 spike checks onto RopeController.
// Explicit filters and sub-steps on purpose: they are what is under test.
// ignore_for_file: avoid_redundant_argument_values

import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_joint.dart';
import 'package:hook_it/simulation/entity_ref.dart';

class _Scene {
  _Scene({
    required double payloadDensity,
    required Vector2 payloadAt,
    Vector2? gravity,
    ReelFloor? reelFloor,
  }) {
    world = World(gravity: gravity ?? Vector2(0, kGravity));
    anchor = world.createBody(BodyDef(position: Vector2(5, 2)))
      ..createShape(Circle(radius: 0.1));
    payload = world.createBody(
      BodyDef(type: BodyType.dynamic, position: payloadAt),
    )..createShape(Circle(radius: 0.4), ShapeDef(density: payloadDensity));
    rope = RopeController(world, reelFloor: reelFloor);
  }

  late final World world;
  late final Body anchor;
  late final Body payload;
  late final RopeController rope;

  void step([int ticks = 1]) {
    for (var i = 0; i < ticks; i++) {
      rope.tickReel();
      world.step(kFixedDt, subStepCount: kSubStepCount);
    }
  }

  double get distance => (payload.position - anchor.position).length;
}

void main() {
  setUpAll(initializeForge2D);

  group('RopeController', () {
    test('attach uses the current distance as the maximum length', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
      expect(s.rope.isAttached, isFalse);
      expect(s.rope.maxLength, 0);
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.isAttached, isTrue);
      expect(s.rope.maxLength, closeTo(4, 1e-5));
      expect(s.rope.bodyA, s.anchor);
      expect(s.rope.bodyB, s.payload);
      expect(s.rope.endB, s.payload.position);
      s.world.destroy();
    });

    test('attach clamps very short and very long ropes', () {
      final near = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 2.3));
      near.rope.attach(near.anchor, near.payload);
      expect(near.rope.maxLength, closeTo(kMinRopeLength, 1e-5));
      near.world.destroy();

      final far = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 20));
      far.rope.attach(far.anchor, far.payload);
      expect(far.rope.maxLength, closeTo(kMaxRopeLength, 1e-5));
      far.world.destroy();
    });

    test('attach replaces the existing rope and clears reeling', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
      final first = s.rope.attach(s.anchor, s.payload);
      s.rope.reeling = true;
      s.rope.attach(s.payload, s.anchor);
      expect(first.isValid, isFalse);
      expect(s.rope.reeling, isFalse);
      s.world.destroy();
    });

    test('detach removes the joint; detaching twice is safe', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
      final joint = s.rope.attach(s.anchor, s.payload);
      s.rope
        ..detach()
        ..detach();
      expect(joint.isValid, isFalse);
      expect(s.rope.isAttached, isFalse);
      expect(s.rope.currentDistance, 0);
      s.world.destroy();
    });

    test('a destroyed end body leaves the rope detached', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
      s.rope.attach(s.anchor, s.payload);
      s.payload.destroy();
      expect(s.rope.isAttached, isFalse);
      expect(s.rope.joint, isNull);
      s.world.destroy();
    });
  });

  group('rope physics (ADR-0008 spike checks)', () {
    test('rope goes slack: payload inside maxLength falls freely', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 4));
      s.rope.attach(s.anchor, s.payload);
      setRopeMaxLength(s.rope.joint!, 6);
      // Free fall for 10 ticks: y += ½·g·t² ≈ 0.14 m; a rigid rod would
      // hold the distance at 2 m.
      final before = s.distance;
      s.step(10);
      expect(s.distance, greaterThan(before + 0.1));
      s.world.destroy();
    });

    test('max length holds under heavy payloads (iron, 7.5 density)', () {
      final s = _Scene(payloadDensity: 7.5, payloadAt: Vector2(9, 2));
      s.rope.attach(s.anchor, s.payload);
      s.step(240); // swing and settle for 4 s
      expect(s.distance, lessThanOrEqualTo(4 + 0.05));
      s.world.destroy();
    });

    test('mass ratio 1:150 (balloon 0.05 vs iron 7.5) stays stable', () {
      final world = World(gravity: Vector2(0, kGravity));
      final iron = world.createBody(
        BodyDef(type: BodyType.dynamic, position: Vector2(5, 5)),
      )..createShape(Circle(radius: 0.4), ShapeDef(density: 7.5));
      final balloon = world.createBody(
        BodyDef(type: BodyType.dynamic, position: Vector2(5, 3)),
      )..createShape(Circle(radius: 0.4), ShapeDef(density: 0.05));
      final ceiling = world.createBody(BodyDef(position: Vector2(5, 1)));
      RopeController(world).attach(ceiling, balloon);
      RopeController(world).attach(balloon, iron);
      for (var i = 0; i < 300; i++) {
        world.step(kFixedDt, subStepCount: kSubStepCount);
      }
      expect((iron.position - balloon.position).length, lessThan(2.1));
      expect(iron.linearVelocity.length, lessThan(1));
      expect(iron.position.y.isFinite, isTrue);
      world.destroy();
    });

    test('reeling at kReelSpeed does not explode velocity', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 10));
      s.rope.attach(s.anchor, s.payload);
      s.step(60);
      s.rope.reeling = true;
      var maxSpeed = 0.0;
      var ticks = 0;
      while (s.rope.maxLength > kMinRopeLength + 1e-4 && ticks < 600) {
        s.step();
        ticks++;
        final v = s.payload.linearVelocity.length;
        if (v > maxSpeed) maxSpeed = v;
      }
      s.step(30);
      expect(s.distance, lessThan(kMinRopeLength + 0.1));
      expect(maxSpeed, lessThan(kReelSpeed * 2));
      s.world.destroy();
    });

    test('release keeps tangential velocity', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
      s.rope.attach(s.anchor, s.payload);
      s.step(40); // mid-swing
      final before = s.payload.linearVelocity.clone();
      s.rope.detach();
      s.step();
      final after = s.payload.linearVelocity;
      expect(after.x, closeTo(before.x, 0.05));
      expect(after.y, closeTo(before.y + kGravity * kFixedDt, 0.05));
      s.world.destroy();
    });

    test('two identical runs give bit-identical positions', () {
      List<double> run() {
        final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
        s.rope.attach(s.anchor, s.payload);
        s.step(120);
        s.rope.reeling = true;
        s.step(60);
        s.rope.detach();
        s.step(120);
        final p = s.payload.position;
        final out = [p.x, p.y];
        s.world.destroy();
        return out;
      }

      expect(run(), run());
    });
  });

  group('tickReel', () {
    test('does nothing unless reeling', () {
      final s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(9, 2),
        gravity: Vector2.zero(),
      );
      s.rope.tickReel(); // detached: no-op
      s.rope.attach(s.anchor, s.payload);
      s.rope.tickReel();
      expect(s.rope.maxLength, closeTo(4, 1e-5));
      s.world.destroy();
    });

    test('shortens by kReelSpeed * kFixedDt per tick and wakes the body', () {
      final s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(9, 2),
        gravity: Vector2.zero(),
      );
      s.rope.attach(s.anchor, s.payload);
      s.payload.isAwake = false;
      s.rope
        ..reeling = true
        ..tickReel();
      expect(s.rope.maxLength, closeTo(4 - kReelSpeed * kFixedDt, 1e-5));
      expect(s.payload.isAwake, isTrue);
      s.world.destroy();
    });

    test('stops at kMinRopeLength', () {
      final s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(5, 3),
        gravity: Vector2.zero(),
      );
      s.rope
        ..attach(s.anchor, s.payload)
        ..reeling = true;
      for (var i = 0; i < 60; i++) {
        s.rope.tickReel();
      }
      expect(s.rope.maxLength, closeTo(kMinRopeLength, 1e-5));
      s.world.destroy();
    });

    group('heavy payloads (mass > kMaxReelableMass)', () {
      // Iron ball: 7.5 × π × 0.4² ≈ 3.77 kg > kMaxReelableMass.
      const iron = 7.5;

      test('a heavy payload hanging on a taut rope is not lifted', () {
        final s = _Scene(payloadDensity: iron, payloadAt: Vector2(5, 6));
        expect(s.payload.mass, greaterThan(kMaxReelableMass));
        s.rope.attach(s.anchor, s.payload);
        s.step(60); // hang still on the 4 m rope
        final hangingY = s.payload.position.y;
        s.rope.reeling = true;
        s.step(120);
        expect(s.payload.position.y, greaterThan(hangingY - 0.02));
        expect(s.rope.maxLength, greaterThan(4 - 0.05));
        expect(s.rope.joint!.motorEnabled, isTrue);
        s.world.destroy();
      });

      test('a light payload in the same place is lifted', () {
        final s = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 6));
        expect(s.payload.mass, lessThan(kMaxReelableMass));
        s.rope.attach(s.anchor, s.payload);
        s.step(60);
        final hangingY = s.payload.position.y;
        s.rope.reeling = true;
        s.step(60);
        expect(s.payload.position.y, lessThan(hangingY - 2));
        s.world.destroy();
      });

      test('a heavy payload on a floor is dragged, not lifted', () {
        final s = _Scene(payloadDensity: iron, payloadAt: Vector2(9, 6));
        // Floor top at y = 6.4: the ball rests on it.
        s.world
            .createBody(BodyDef(position: Vector2(6, 6.9)))
            .createShape(Polygon.box(8, 0.5));
        s.step(30);
        final restY = s.payload.position.y;
        s.rope.attach(s.anchor, s.payload);
        s.rope.reeling = true;
        s.step(60);
        expect(s.payload.position.x, lessThan(9 - 1));
        expect(s.payload.position.y, closeTo(restY, 0.02));
        s.world.destroy();
      });

      test('the reel motor is off whenever reeling is', () {
        final s = _Scene(payloadDensity: iron, payloadAt: Vector2(5, 6));
        s.rope.attach(s.anchor, s.payload);
        s.step();
        expect(s.rope.joint!.motorEnabled, isFalse);
        s.rope.reeling = true;
        s.step();
        expect(s.rope.joint!.motorEnabled, isTrue);
        expect(
          s.rope.joint!.maxMotorForce,
          closeTo(kMaxReelableMass * kGravity, 1e-3),
        );
        s.rope.reeling = false;
        s.step();
        expect(s.rope.joint!.motorEnabled, isFalse);
        s.world.destroy();
      });

      test('max length takes in slack at kReelSpeed and never grows', () {
        final s = _Scene(
          payloadDensity: iron,
          payloadAt: Vector2(9, 2),
          gravity: Vector2.zero(),
        );
        s.rope.attach(s.anchor, s.payload);
        setRopeMaxLength(s.rope.joint!, 6);
        s.rope.reeling = true;
        var last = s.rope.maxLength;
        for (var i = 0; i < 10; i++) {
          s.rope.tickReel();
          expect(s.rope.maxLength, lessThanOrEqualTo(last));
          last = s.rope.maxLength;
        }
        expect(s.rope.maxLength, closeTo(6 - 10 * kReelSpeed * kFixedDt, 1e-4));
        s.world.destroy();
      });
    });

    test('never reels below the reel floor', () {
      final s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(9, 2),
        gravity: Vector2.zero(),
        reelFloor: (a, b) => 3.5,
      );
      s.rope
        ..attach(s.anchor, s.payload)
        ..reeling = true;
      for (var i = 0; i < 60; i++) {
        s.rope.tickReel();
      }
      expect(s.rope.maxLength, closeTo(3.5, 1e-5));
      s.world.destroy();
    });
    test('light payloads reel past the slack limit', () {
      final s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(9, 2),
        gravity: Vector2.zero(),
      );
      expect(s.payload.mass, lessThan(kMaxReelableMass));
      s.rope
        ..attach(s.anchor, s.payload)
        ..reeling = true;
      for (var i = 0; i < 30; i++) {
        s.rope.tickReel();
      }
      expect(s.rope.maxLength, closeTo(4 - 30 * kReelSpeed * kFixedDt, 1e-4));
      s.world.destroy();
    });

    group('at kMinRopeLength', () {
      // Play-test bug: a payload reeled in from the side kept the angular
      // momentum of its swing, so at 0.8 m it orbited the launcher at
      // ~19 m/s (11 turns in 3 s) instead of settling under it.

      /// Reels a payload hooked level with the anchor until the rope is at
      /// kMinRopeLength, then keeps or stops reeling and steps [ticks].
      /// Returns the turns the payload travels round the anchor from
      /// [measureFrom] ticks on.
      double turnsAfterReelIn(
        _Scene s, {
        required bool keepReeling,
        int ticks = 180,
        int measureFrom = 60,
      }) {
        s.rope
          ..attach(s.anchor, s.payload)
          ..reeling = true;
        var guard = 0;
        while (s.rope.maxLength > kMinRopeLength + 1e-6 && guard++ < 600) {
          s.step();
        }
        expect(s.rope.maxLength, closeTo(kMinRopeLength, 1e-6));
        s.rope.reeling = keepReeling;
        double angle() {
          final d = s.payload.position - s.anchor.position;
          return math.atan2(d.y, d.x);
        }

        var turns = 0.0;
        var previous = angle();
        for (var i = 0; i < ticks; i++) {
          s.step();
          final now = angle();
          var delta = now - previous;
          if (delta > math.pi) delta -= 2 * math.pi;
          if (delta < -math.pi) delta += 2 * math.pi;
          if (i >= measureFrom) turns += delta.abs() / (2 * math.pi);
          previous = now;
        }
        return turns;
      }

      for (final keepReeling in [true, false]) {
        test('a swinging payload settles under the anchor '
            '(reel ${keepReeling ? 'held' : 'released'})', () {
          final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2));
          final turns = turnsAfterReelIn(s, keepReeling: keepReeling);
          expect(turns, lessThan(0.1));
          expect(s.payload.linearVelocity.length, lessThan(kSettleSpeed));
          final hang = s.payload.position - s.anchor.position;
          expect(hang.x.abs(), lessThan(0.05));
          expect(hang.y, closeTo(kMinRopeLength, 0.05));
          s.world.destroy();
        });
      }

      test('a slack rope does not brake the payload', () {
        final s = _Scene(
          payloadDensity: 1,
          payloadAt: Vector2(5, 2.4),
          gravity: Vector2.zero(),
        );
        s.rope.attach(s.anchor, s.payload);
        expect(s.rope.maxLength, closeTo(kMinRopeLength, 1e-6));
        s.payload.linearVelocity = Vector2(3, 0);
        s.step();
        expect(s.payload.linearVelocity.x, closeTo(3, 1e-4));
        s.world.destroy();
      });

      test('a rope above kMinRopeLength does not brake the swing', () {
        final s = _Scene(
          payloadDensity: 1,
          payloadAt: Vector2(5, 4),
          gravity: Vector2.zero(),
        );
        s.rope.attach(s.anchor, s.payload);
        s.payload.linearVelocity = Vector2(3, 0);
        s.step(30);
        expect(s.payload.linearVelocity.length, closeTo(3, 0.05));
        s.world.destroy();
      });
    });
  });

  group('findCutter', () {
    late _Scene s;

    setUp(() {
      s = _Scene(
        payloadDensity: 1,
        payloadAt: Vector2(9, 2),
        gravity: Vector2.zero(),
      );
    });

    tearDown(() => s.world.destroy());

    Body cutterAt(Vector2 p, {int mask = kMaskHazardCutter, Object? ref}) =>
        s.world.createBody(BodyDef(position: p))..createShape(
          Polygon.box(0.2, 0.2),
          ShapeDef(
            isSensor: true,
            userData: ref,
            filter: Filter(categoryBits: kCategoryHazardCutter, maskBits: mask),
          ),
        );

    test('is null when detached or nothing crosses the rope', () {
      cutterAt(Vector2(7, 5));
      expect(s.rope.findCutter(), isNull);
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.findCutter(), isNull);
    });

    test('reports the cutter crossing the rope', () {
      cutterAt(Vector2(7, 2), ref: const EntityRef(EntityKind.hazard, 'saw'));
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.findCutter(), const EntityRef(EntityKind.hazard, 'saw'));
    });

    test('an unnamed cutter still cuts', () {
      cutterAt(Vector2(7, 2));
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.findCutter(), const EntityRef(EntityKind.hazard, ''));
    });

    test('ignores non-cutter shapes on the rope line', () {
      s.world
          .createBody(BodyDef(position: Vector2(7, 2)))
          .createShape(
            Polygon.box(0.2, 0.2),
            ShapeDef(filter: Filter(categoryBits: kCategorySolid)),
          );
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.findCutter(), isNull);
    });

    test('Box2D v3: a cutter with maskBits 0 is invisible to rays', () {
      cutterAt(Vector2(7, 2), mask: 0);
      s.rope.attach(s.anchor, s.payload);
      expect(s.rope.findCutter(), isNull);
    });
  });
}
