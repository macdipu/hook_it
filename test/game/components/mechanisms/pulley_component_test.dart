import 'dart:math' as math;
import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/mechanisms/pulley_component.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/rope_state.dart';

import '../../level_fixtures.dart';

const double _startY = 8;

/// A pulley with platform A at x = 3 and B at x = 7, both starting at
/// y = 8, and one payload per `(kind, x, y)`.
LevelDefinition _level(
  List<(String, double, double)> payloads, {
  double ratio = 1,
  double travel = 2,
  List<Map<String, Object?>> solids = const [],
}) => testLevel(
  payloads: [
    for (final (i, (kind, x, y)) in payloads.indexed)
      {
        'id': 'p$i',
        'kind': kind,
        'position': [x, y],
      },
  ],
  solids: solids,
  mechanisms: [
    {
      'id': 'pu1',
      'kind': 'pulley',
      'platformA': {
        'position': [3, _startY],
        'size': [1.6, 0.25],
      },
      'platformB': {
        'position': [7, _startY],
        'size': [1.6, 0.25],
      },
      'ratio': ratio,
      'travel': travel,
    },
  ],
);

PulleyComponent _pulleyOf(BuiltLevel l) =>
    l.entities.mechanisms['pu1']! as PulleyComponent;

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  double dA() => _pulleyOf(level).centreA.y - _startY;
  double dB() => _pulleyOf(level).centreB.y - _startY;

  /// Runs [ticks], checking the coupling, the rails, the travel and the
  /// speed limit after every one.
  void runChecked(
    int ticks, {
    double ratio = 1,
    double travel = 2,
    double tolerance = 0.012,
  }) {
    final pulley = _pulleyOf(level);
    for (var i = 0; i < ticks; i++) {
      level.run(1);
      expect(dB(), closeTo(-ratio * dA(), tolerance), reason: 'tick $i');
      expect(dA().abs(), lessThan(travel + 0.005), reason: 'tick $i');
      expect(pulley.centreA.x, closeTo(3, 1e-3));
      expect(pulley.centreB.x, closeTo(7, 1e-3));
      expect(pulley.platformA.angle, 0);
      expect(pulley.platformB.angle, 0);
    }
  }

  test('platforms are solid mechanism boxes that touch payloads only', () {
    level = BuiltLevel(_level(const []));
    final pulley = _pulleyOf(level);
    for (final body in [pulley.platformA, pulley.platformB]) {
      expect(body.type, BodyType.dynamic);
      final filter = body.shapes.single.filter;
      expect(filter.categoryBits, kCategoryMechanism);
      expect(filter.maskBits, kMaskPulleyPlatform);
    }
  });

  test('stays exactly put when unloaded', () {
    level = BuiltLevel(_level(const []))..run(600);
    expect(dA(), 0);
    expect(dB(), 0);
  });

  test('stays put when balanced', () {
    level = BuiltLevel(
      _level(const [('woodBox', 3, 7.475), ('woodBox', 7, 7.475)]),
    )..run(600);
    expect(dA(), closeTo(0, 0.005));
    expect(dB(), closeTo(0, 0.005));
  });

  test('the heavier side sinks to the travel limit and lifts the other', () {
    level = BuiltLevel(
      _level(const [('ironBall', 3, 7.4), ('woodBox', 7, 7.4)]),
    );
    runChecked(240);
    expect(dA(), closeTo(2, 0.005));
    expect(dB(), closeTo(-2, 0.005));
    final box = level.entities.payloads['p1']!.body;
    expect(box.position.x, closeTo(7, 0.05));
    expect(box.position.y, closeTo(6 - 0.125 - 0.4, 0.02));
    expect(_pulleyOf(level).platformA.isAwake, isFalse, reason: 'settled');
  });

  test('a load on B sinks B', () {
    level = BuiltLevel(_level(const [('woodBox', 7, 7.4)]));
    runChecked(240);
    expect(dA(), closeTo(-2, 0.005));
  });

  test('holds the faster platform at the speed limit', () {
    for (final ratio in [0.5, 1.0, 2.0]) {
      final l = BuiltLevel(
        _level(const [('ironBall', 3, 7.4)], ratio: ratio, travel: 1),
      );
      final speeds = <double>[];
      for (var i = 0; i < 30; i++) {
        l.run(1);
        speeds.add(_pulleyOf(l).speed.abs() * math.max(1, ratio));
      }
      l.dispose();
      // The brake reacts one tick late, so the entry may overshoot.
      expect(speeds.reduce(math.max), lessThan(kPulleyMaxSpeed + 0.4));
      expect(speeds.last, closeTo(kPulleyMaxSpeed, 0.02), reason: '$ratio');
    }
    level = BuiltLevel(_level(const []));
  });

  test('ratio scales B and the lever arm', () {
    // 38 N on A against (38 + 4) N × 0.5 on B: A sinks although it is
    // lighter.
    level = BuiltLevel(
      _level(const [
        ('ironBall', 3, 7.4),
        ('ironBall', 7, 7.4),
        ('woodBox', 7, 6.5),
      ], ratio: 0.5),
    );
    runChecked(240, ratio: 0.5);
    expect(dA(), closeTo(2, 0.005));
    expect(dB(), closeTo(-1, 0.005));
  });

  test('ratio 2 respects the travel of A', () {
    level = BuiltLevel(
      _level(
        const [('ironBall', 3, 7.4), ('woodBox', 7, 7.4)],
        ratio: 2,
        travel: 1,
      ),
    );
    runChecked(240, ratio: 2, travel: 1, tolerance: 0.02);
    expect(dB(), closeTo(-2, 0.01));
  });

  test('a hard drop never pulls the platforms apart for good', () {
    level = BuiltLevel(
      _level(const [('ironBall', 3, 3.5), ('woodBox', 7, 7.4)]),
    );
    runChecked(120, tolerance: 0.05);
    level.run(180);
    expect(dA() + dB(), closeTo(0, 0.002));
    expect(dA(), closeTo(2, 0.005));
  });

  test('a wall beside the rail never jams a platform', () {
    level = BuiltLevel(
      _level(
        const [('woodBox', 3, 7.4)],
        solids: const [
          {
            'id': 'wall',
            'type': 'box',
            'position': [2.1, 9],
            'size': [0.3, 6],
          },
        ],
      ),
    );
    runChecked(240);
    expect(dA(), closeTo(2, 0.005));
  });

  test('is deterministic: two runs are bit-identical', () {
    List<double> trace() {
      final l = BuiltLevel(
        _level(const [('ironBall', 3.3, 5), ('woodBox', 6.8, 7.4)]),
      );
      final out = <double>[];
      for (var i = 0; i < 240; i++) {
        l.run(1);
        for (final body in [
          _pulleyOf(l).platformA,
          _pulleyOf(l).platformB,
          l.entities.payloads['p0']!.body,
          l.entities.payloads['p1']!.body,
        ]) {
          out
            ..add(body.position.x)
            ..add(body.position.y)
            ..add(body.angle);
        }
      }
      l.dispose();
      return out;
    }

    level = BuiltLevel(_level(const []));
    expect(trace(), trace());
  });

  test('the hook ray treats both platforms as solids', () {
    level = BuiltLevel(_level(const []));
    for (final x in [3.0, 7.0]) {
      final hit =
          HookSweep(level.world.physicsWorld)
                  .trace(Vector2(x, 14), -math.pi / 2)
                  .result
              as HookHit;
      expect(hit.hit.kind, HitKind.solid);
      expect(hit.point.y, closeTo(_startY + 0.125, 1e-3));
    }
  });

  test('draws its placeholder', () {
    level = BuiltLevel(_level(const []));
    final recorder = PictureRecorder();
    _pulleyOf(level).render(Canvas(recorder));
    expect(recorder.endRecording().approximateBytesUsed, greaterThan(0));
  });
}
