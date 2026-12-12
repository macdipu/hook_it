// M1 spike for ADR-0008: can the pinned forge2d (native Box2D v3) model the
// rope as a single max-length constraint? Box2D v3 has no RopeJoint; the
// candidate is a DistanceJoint with the spring on at 0 Hz (no spring force)
// and the limit enabled over [0, maxLength].
//
// Spike tests live outside the lib/ mirror on purpose; delete this file once
// RopeController (M2) has its own tests.
// ignore_for_file: cascade_invocations, avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:forge2d/forge2d.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';

class _Scene {
  _Scene({required double payloadDensity, required Vector2 payloadAt}) {
    world = World(gravity: Vector2(0, kGravity));
    anchor = world.createBody(BodyDef(position: Vector2(5, 2)))
      ..createShape(Circle(radius: 0.1));
    payload = world.createBody(
      BodyDef(type: BodyType.dynamic, position: payloadAt),
    )..createShape(Circle(radius: 0.4), ShapeDef(density: payloadDensity));
  }

  late final World world;
  late final Body anchor;
  late final Body payload;
  DistanceJoint? rope;

  void attach(double maxLength) {
    rope = world.createDistanceJoint(
      DistanceJointDef(
        bodyA: anchor,
        bodyB: payload,
        length: maxLength,
        enableSpring: true,
        enableLimit: true,
        maxLength: maxLength,
        collideConnected: true,
      ),
    );
  }

  void step([int ticks = 1]) {
    for (var i = 0; i < ticks; i++) {
      world.step(kFixedDt, subStepCount: kSubStepCount);
    }
  }

  double get distance => (payload.position - anchor.position).length;
}

void main() {
  setUpAll(initializeForge2D);

  group('ADR-0008 rope as DistanceJoint(spring 0 Hz + limit)', () {
    test('rope goes slack: payload inside maxLength falls freely', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 4))..attach(6);
      // Free fall for 10 ticks: y += ½·g·t² ≈ 0.14 m; a rigid rod would
      // hold the distance at 2 m.
      final before = s.distance;
      s.step(10);
      expect(s.distance, greaterThan(before + 0.1));
      s.world.destroy();
    });

    test('max length holds under heavy payloads (iron, 7.5 density)', () {
      final s = _Scene(payloadDensity: 7.5, payloadAt: Vector2(9, 2))
        ..attach(4);
      s.step(240); // swing and settle for 4 s
      expect(s.distance, lessThanOrEqualTo(4 + 0.05));
      s.world.destroy();
    });

    test(
      'mass ratio 1:150 (balloon density 0.05 vs iron 7.5) stays stable',
      () {
        final world = World(gravity: Vector2(0, kGravity));
        final iron = world.createBody(
          BodyDef(type: BodyType.dynamic, position: Vector2(5, 5)),
        )..createShape(Circle(radius: 0.4), ShapeDef(density: 7.5));
        final balloon = world.createBody(
          BodyDef(type: BodyType.dynamic, position: Vector2(5, 3)),
        )..createShape(Circle(radius: 0.4), ShapeDef(density: 0.05));
        final ceiling = world.createBody(BodyDef(position: Vector2(5, 1)));
        world
          ..createDistanceJoint(
            DistanceJointDef(
              bodyA: ceiling,
              bodyB: balloon,
              length: 2,
              enableSpring: true,
              enableLimit: true,
              maxLength: 2,
            ),
          )
          ..createDistanceJoint(
            DistanceJointDef(
              bodyA: balloon,
              bodyB: iron,
              length: 2,
              enableSpring: true,
              enableLimit: true,
              maxLength: 2,
            ),
          );
        for (var i = 0; i < 300; i++) {
          world.step(kFixedDt, subStepCount: kSubStepCount);
        }
        expect((iron.position - balloon.position).length, lessThan(2.1));
        expect(iron.linearVelocity.length, lessThan(1));
        expect(iron.position.y.isFinite, isTrue);
        world.destroy();
      },
    );

    test('reeling at kReelSpeed does not explode velocity', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(5, 10))..attach(8);
      s.step(60);
      var maxSpeed = 0.0;
      var length = 8.0;
      while (length > kMinRopeLength) {
        length -= kReelSpeed * kFixedDt;
        s.rope!.setLengthRange(min: 0, max: length);
        s.rope!.length = length;
        s.payload.isAwake = true;
        s.step();
        final v = s.payload.linearVelocity.length;
        if (v > maxSpeed) maxSpeed = v;
      }
      expect(s.distance, lessThan(kMinRopeLength + 0.1));
      expect(maxSpeed, lessThan(kReelSpeed * 2));
      s.world.destroy();
    });

    test('release keeps tangential velocity', () {
      final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2))..attach(4);
      s.step(40); // mid-swing
      final before = s.payload.linearVelocity.clone();
      s.rope!.destroy();
      s.step();
      final after = s.payload.linearVelocity;
      expect(after.x, closeTo(before.x, 0.05));
      expect(after.y, closeTo(before.y + kGravity * kFixedDt, 0.05));
      s.world.destroy();
    });

    test('two identical runs give bit-identical positions', () {
      List<double> run() {
        final s = _Scene(payloadDensity: 1, payloadAt: Vector2(9, 2))
          ..attach(4);
        s.step(300);
        final p = s.payload.position;
        final out = [p.x, p.y];
        s.world.destroy();
        return out;
      }

      expect(run(), run());
    });
  });
}
