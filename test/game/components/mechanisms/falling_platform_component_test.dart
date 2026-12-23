import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/mechanisms/falling_platform_component.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/rope_state.dart';

import '../../level_fixtures.dart';

const Map<String, Object?> _floor = {
  'id': 'floor',
  'type': 'box',
  'position': [5, 17.5],
  'size': [10, 0.6],
};

/// A rubber ball 0.1 m above a 3 m falling platform at y = 10, with a
/// floor below.
LevelDefinition _level({double fallDelay = 0.5, double ballX = 5}) => testLevel(
  payloads: [
    {
      'id': 'p1',
      'kind': 'rubberBall',
      'position': [ballX, 9.4],
    },
  ],
  solids: [_floor],
  mechanisms: [
    {
      'id': 'fp1',
      'kind': 'fallingPlatform',
      'position': [5, 10],
      'size': [3, 0.3],
      'fallDelay': fallDelay,
    },
  ],
);

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  FallingPlatformComponent platformOf(BuiltLevel l) =>
      l.entities.mechanisms['fp1']! as FallingPlatformComponent;

  test('builds a static solid mechanism box at its position', () {
    level = BuiltLevel(_level());
    final platform = platformOf(level);
    expect(platform.body.type, BodyType.static);
    expect(platform.body.position, Vector2(5, 10));
    final filter = platform.body.shapes.single.filter;
    expect(filter.categoryBits, kCategoryMechanism);
    expect(filter.maskBits, kMaskMechanism);
    expect(platform.delayTicks, 30);
    expect(platform.isTouched, isFalse);
    expect(platform.isFalling, isFalse);
  });

  test('falls exactly round(fallDelay × 60) ticks after the first touch', () {
    level = BuiltLevel(_level());
    final platform = platformOf(level);
    int? fellAt;
    for (var i = 0; i < 120 && fellAt == null; i++) {
      final report = level.run(1).single;
      if (report.fallingPlatforms.contains('fp1')) {
        fellAt = report.tick;
        expect(platform.body.type, BodyType.dynamic);
      } else {
        expect(platform.body.type, BodyType.static, reason: 'tick $i');
      }
    }
    expect(platform.touchedTick, isNotNull);
    expect(fellAt, platform.touchedTick! + 30);
    expect(platform.fellTick, fellAt);
    expect(platform.body.shapes.single.filter.maskBits, kMaskFallingPlatform);
  });

  test('a fallDelay of 0 falls in the tick of the touch', () {
    level = BuiltLevel(_level(fallDelay: 0));
    final platform = platformOf(level);
    level.run(60);
    expect(platform.fellTick, platform.touchedTick);
  });

  test('never falls while no payload touches it', () {
    level = BuiltLevel(_level(ballX: 9));
    final platform = platformOf(level);
    level.run(180);
    expect(platform.isTouched, isFalse);
    expect(platform.body.type, BodyType.static);
    expect(platform.body.position, Vector2(5, 10));
  });

  test('drops through the floor and leaves without failing; the ball '
      'lands', () {
    level = BuiltLevel(_level());
    final platform = platformOf(level);
    final body = platform.body;
    final reports = level.run(400);
    expect(platform.isGone, isTrue);
    expect(body.isValid, isFalse);
    expect(level.entities.bodyOf(platform.ref), isNull);
    expect(reports.expand((r) => r.outOfBounds), isEmpty);
    expect(level.rules.isAlive('p1'), isTrue);
    final ball = level.entities.payloads['p1']!.body;
    expect(ball.position.y, closeTo(17.2 - 0.35, 0.05));
  });

  test('is deterministic: two runs are bit-identical', () {
    List<double> trace() {
      final l = BuiltLevel(_level());
      final platform = platformOf(l);
      final ball = l.entities.payloads['p1']!.body;
      final out = <double>[];
      for (var i = 0; i < 150; i++) {
        l.run(1);
        out
          ..add(platform.centre.y)
          ..add(platform.currentAngle)
          ..add(ball.position.x)
          ..add(ball.position.y);
      }
      l.dispose();
      return out;
    }

    level = BuiltLevel(_level());
    expect(trace(), trace());
  });

  test('a rebuilt level (reset) starts static and untouched again', () {
    level = BuiltLevel(_level())..run(200);
    expect(platformOf(level).isFalling, isTrue);
    level.dispose();
    level = BuiltLevel(_level());
    final fresh = platformOf(level);
    expect(fresh.body.type, BodyType.static);
    expect(fresh.isTouched, isFalse);
  });

  test('the hook ray treats it as a solid', () {
    level = BuiltLevel(_level(ballX: 9));
    final platform = platformOf(level);
    final trace = HookSweep(level.world.physicsWorld)
        .trace(Vector2(5, 14), -math.pi / 2);
    final hit = trace.result as HookHit;
    expect(hit.hit.kind, HitKind.solid);
    expect(hit.body, platform.body);
    expect(hit.point.y, closeTo(10.15, 1e-3));
  });
}
