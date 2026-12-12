import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/hook/rope_joint.dart';

void main() {
  setUpAll(initializeForge2D);

  group('ropeJointDef', () {
    late World world;
    late Body a;
    late Body b;

    setUp(() {
      world = World();
      a = world.createBody(BodyDef(position: Vector2.zero()));
      b = world.createBody(
        BodyDef(type: BodyType.dynamic, position: Vector2(0, 3)),
      )..createShape(Circle(radius: 0.3));
    });

    tearDown(() => world.destroy());

    test('is a max-length limit with a zero-stiffness spring', () {
      final def = ropeJointDef(bodyA: a, bodyB: b, maxLength: 5);
      expect(def.enableSpring, isTrue);
      expect(def.hertz, 0);
      expect(def.enableLimit, isTrue);
      expect(def.minLength, 0);
      expect(def.maxLength, 5);
      expect(def.length, 5);
    });

    test('clamps to the rope length range', () {
      expect(
        ropeJointDef(bodyA: a, bodyB: b, maxLength: 99).maxLength,
        kMaxRopeLength,
      );
      expect(
        ropeJointDef(bodyA: a, bodyB: b, maxLength: 0.1).maxLength,
        kMinRopeLength,
      );
    });

    test('setRopeMaxLength updates the limit', () {
      final rope = world.createDistanceJoint(
        ropeJointDef(bodyA: a, bodyB: b, maxLength: 5),
      );
      setRopeMaxLength(rope, 2);
      expect(rope.maxLength, closeTo(2, 1e-6));
      expect(rope.length, closeTo(2, 1e-6));
    });
  });
}
