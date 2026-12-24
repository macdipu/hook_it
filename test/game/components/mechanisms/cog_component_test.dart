import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/level_constants.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/mechanisms/cog_component.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/rope_state.dart';

import '../../level_fixtures.dart';

/// A 1 m cog at (5, 10) with an optional payload.
LevelDefinition _level({
  double speed = 90,
  int? teeth,
  bool? running,
  String? kind,
  List<double> at = const [5, 8],
  List<Map<String, Object?>> solids = const [],
}) => testLevel(
  payloads: [
    if (kind != null) {'id': 'p1', 'kind': kind, 'position': at},
  ],
  solids: solids,
  mechanisms: [
    {
      'id': 'cog1',
      'kind': 'cog',
      'position': [5, 10],
      'radius': 1,
      'speed': speed,
      'teeth': ?teeth,
      'running': ?running,
    },
  ],
);

CogComponent _cogOf(BuiltLevel l) =>
    l.entities.mechanisms['cog1']! as CogComponent;

/// The signed difference of two angles, in (-π, π].
double _angleError(double a, double b) =>
    math.atan2(math.sin(a - b), math.cos(a - b));

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  test('is a kinematic hub with one convex tooth per tooth', () {
    for (final teeth in [kMinCogTeeth, 8, kMaxCogTeeth]) {
      level = BuiltLevel(_level(teeth: teeth));
      final cog = _cogOf(level);
      expect(cog.body.type, BodyType.kinematic);
      expect(cog.body.shapes, hasLength(teeth + 1));
      var reach = 0.0;
      for (final shape in cog.body.shapes) {
        expect(shape.filter.categoryBits, kCategoryMechanism);
        if (shape.geometry case Polygon(:final points?)) {
          expect(points, hasLength(4));
          for (final p in points) {
            reach = math.max(reach, p.length);
          }
        }
      }
      expect(reach, closeTo(1, 1e-6), reason: 'radius is to the tips');
      if (teeth != kMaxCogTeeth) level.dispose();
    }
  });

  test('its angle is a pure function of the running ticks', () {
    level = BuiltLevel(_level(speed: 200));
    final cog = _cogOf(level);
    for (var i = 1; i <= 1000; i++) {
      level.run(1);
      expect(
        _angleError(cog.body.angle, 200 * math.pi / 180 * i / 60),
        closeTo(0, 1e-3),
        reason: 'tick $i',
      );
    }
    expect(cog.body.position, Vector2(5, 10));
  });

  test('a load does not slow it down', () {
    level = BuiltLevel(_level(kind: 'ironBall'))..run(100);
    final cog = _cogOf(level);
    expect(_angleError(cog.body.angle, cog.angleAt(100)), closeTo(0, 1e-3));
  });

  test('positive speed turns clockwise: a payload on top goes right', () {
    for (final speed in [60.0, -60.0]) {
      final l = BuiltLevel(_level(speed: speed, kind: 'ironBall'))..run(70);
      final x = l.entities.payloads['p1']!.body.position.x;
      expect((x - 5) * speed.sign, greaterThan(0.3), reason: '$speed');
      l.dispose();
    }
    level = BuiltLevel(_level());
  });

  test('stop holds the angle, start and toggle carry on from it', () {
    level = BuiltLevel(_level())..run(20);
    final cog = _cogOf(level)..applyLink(LinkAction.stop);
    level.run(50);
    expect(cog.elapsedTicks, 20);
    expect(cog.body.angularVelocity, 0);
    expect(_angleError(cog.body.angle, cog.angleAt(20)), closeTo(0, 1e-3));
    cog.applyLink(LinkAction.toggle);
    level.run(10);
    expect(_angleError(cog.body.angle, cog.angleAt(30)), closeTo(0, 1e-3));
    cog.applyLink(LinkAction.close);
    expect(cog.running, isTrue, reason: 'open and close are ignored');
  });

  test('running: false waits for start, which wakes a payload on it', () {
    const guides = [
      {
        'id': 'g1',
        'type': 'box',
        'position': [4.4, 8.5],
        'size': [0.3, 1],
      },
      {
        'id': 'g2',
        'type': 'box',
        'position': [6.4, 8.5],
        'size': [0.3, 1],
      },
    ];
    level = BuiltLevel(
      _level(running: false, kind: 'woodBox', at: [5, 8.5], solids: guides),
    )..run(200);
    final cog = _cogOf(level);
    final box = level.entities.payloads['p1']!.body;
    expect(cog.elapsedTicks, 0);
    expect(box.isAwake, isFalse);
    final x = box.position.x;
    cog.applyLink(LinkAction.start);
    level.run(30);
    expect(box.position.x, greaterThan(x + 0.2));
  });

  test('payloads never tunnel into the hub, even at the tip speed limit', () {
    const fast = kMaxCogTipSpeed * 180 / math.pi;
    for (final kind in ['rubberBall', 'ironBall']) {
      for (final speed in [fast, -fast]) {
        final l = BuiltLevel(_level(speed: speed, kind: kind, at: [5.1, 2]));
        final body = l.entities.payloads['p1']!.body;
        final radius = kind == 'ironBall' ? 0.4 : 0.35;
        for (var i = 0; i < 180 && l.rules.isAlive('p1'); i++) {
          l.run(1);
          if (!l.rules.isAlive('p1')) break;
          expect(
            body.position.distanceTo(Vector2(5, 10)),
            greaterThan(_cogOf(l).rootRadius + radius - 0.1),
            reason: '$kind $speed tick $i',
          );
        }
        l.dispose();
      }
    }
    level = BuiltLevel(_level());
  });

  test('is deterministic: two runs are bit-identical', () {
    List<double> trace() {
      final l = BuiltLevel(
        _level(
          kind: 'woodBox',
          at: [4.8, 7],
          solids: const [
            {
              'id': 'floor',
              'type': 'box',
              'position': [5, 11.5],
              'size': [10, 0.6],
            },
          ],
        ),
      );
      final body = l.entities.payloads['p1']!.body;
      final out = <double>[];
      for (var i = 0; i < 240; i++) {
        l.run(1);
        out
          ..add(_cogOf(l).body.angle)
          ..add(body.position.x)
          ..add(body.position.y)
          ..add(body.angle);
      }
      l.dispose();
      return out;
    }

    level = BuiltLevel(_level());
    expect(trace(), trace());
  });

  test('the hook ray treats it as a solid', () {
    level = BuiltLevel(_level());
    final hit =
        HookSweep(level.world.physicsWorld)
                .trace(Vector2(5, 14), -math.pi / 2)
                .result
            as HookHit;
    expect(hit.hit.kind, HitKind.solid);
    expect(hit.body, _cogOf(level).body);
  });
}
