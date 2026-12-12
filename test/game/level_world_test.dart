import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/tick_rules.dart';

class _RecordingRules implements TickRules {
  final calls = <String>[];

  @override
  void applyCommands(int tick) => calls.add('commands:$tick');

  @override
  void preStep(int tick) => calls.add('pre:$tick');

  @override
  void postStep(int tick) => calls.add('post:$tick');
}

void main() {
  setUpAll(initializeForge2D);

  group('LevelWorld', () {
    late _RecordingRules rules;
    late LevelWorld world;

    setUp(() {
      rules = _RecordingRules();
      world = LevelWorld(rules: rules);
    });

    tearDown(() => world.destroyPhysics());

    test('runs commands, preStep, physics, postStep in order per tick', () {
      world
        ..stepOneTick()
        ..stepOneTick();
      expect(rules.calls, [
        'commands:0',
        'pre:0',
        'post:0',
        'commands:1',
        'pre:1',
        'post:1',
      ]);
      expect(world.clock.tick, 2);
    });

    test('update runs whole fixed ticks only, from the accumulator', () {
      world.update(kFixedDt * 2.5);
      expect(world.clock.tick, 2);
      world.update(kFixedDt * 0.6); // 0.5 + 0.6 > 1 tick, clear of rounding
      expect(world.clock.tick, 3);
    });

    test('update caps a long frame at kMaxStepsPerFrame', () {
      world.update(1);
      expect(world.clock.tick, kMaxStepsPerFrame);
    });

    test('debugTicksPerFrame overrides real time (0 pauses)', () {
      world
        ..debugTicksPerFrame = 0
        ..update(1);
      expect(world.clock.tick, 0);
      world
        ..debugTicksPerFrame = 3
        ..update(0);
      expect(world.clock.tick, 3);
    });

    test('physics advances by kFixedDt per tick with +y gravity', () {
      final body = world.physicsWorld.createBody(
        BodyDef(type: BodyType.dynamic, position: Vector2(5, 5)),
      )..createShape(Circle(radius: 0.3));
      for (var i = 0; i < kTicksPerSecond; i++) {
        world.stepOneTick();
      }
      // One second of free fall at 10 m/s²: v ≈ 10, falling down (+y).
      expect(body.linearVelocity.y, closeTo(kGravity, 0.2));
      expect(body.position.y, greaterThan(5));
    });
  });
}
