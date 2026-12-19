import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/world_constants.dart';

import '../../level_fixtures.dart';

/// Top of the floor slab used by every drop test, in metres.
const double _floorTop = 16;

/// Drop height of the payload's lowest point above [_floorTop], in metres.
const double _dropHeight = 4;

/// Ticks per second of the fixed step.
const int _tps = 60;

/// A payload of [kind] dropped from rest onto a floor of [material].
BuiltLevel _drop(String kind, String material) {
  final spec = kPayloadSpecs[PayloadKind.values.byName(kind)]!;
  final halfHeight = spec.shape == PayloadShape.circle
      ? spec.radius
      : spec.height / 2;
  return BuiltLevel(
    testLevel(
      payloads: [
        {
          'id': 'p1',
          'kind': kind,
          'position': [5, _floorTop - _dropHeight - halfHeight],
        },
      ],
      solids: [
        {
          'id': 'floor',
          'type': 'box',
          'position': [5, _floorTop + 0.5],
          'size': [10, 1],
          'material': material,
        },
      ],
    ),
  );
}

/// The first rebound apex over the drop height (≈ e² of the pair).
double _bounceRatio(String kind, String material) {
  final level = _drop(kind, material);
  addTearDown(level.dispose);
  final body = level.entities.payloads['p1']!.body;
  // Where the body centre sits when it rests on the floor.
  final centreAtRest = body.position.y + _dropHeight;
  var bounced = false;
  var apex = double.infinity;
  for (var i = 0; i < 4 * _tps; i++) {
    level.world.stepOneTick();
    final vy = body.linearVelocity.y;
    if (!bounced && vy < 0) bounced = true;
    if (bounced) {
      apex = math.min(apex, body.position.y);
      if (vy > 0) break;
    }
  }
  if (!bounced) return 0;
  return (centreAtRest - apex) / _dropHeight;
}

/// Seconds until the payload rests (speed under 0.05 m/s for 10 ticks).
double _settleSeconds(String kind, String material) {
  final level = _drop(kind, material);
  addTearDown(level.dispose);
  final body = level.entities.payloads['p1']!.body;
  var still = 0;
  for (var i = 0; i < 20 * _tps; i++) {
    level.world.stepOneTick();
    still = body.linearVelocity.length < 0.05 ? still + 1 : 0;
    if (still >= 10) return (i + 1 - still) / _tps;
  }
  return double.infinity;
}

void main() {
  // Box2D v3 mixes restitution by max (docs/04 §5.1, ADR-0017): a pair
  // bounces like the bouncier of its two surfaces.
  group('restitution pairs', () {
    test('rubber ball bounces moderately off hard surfaces', () {
      for (final m in ['stone', 'wood', 'metal']) {
        final r = _bounceRatio('rubberBall', m);
        expect(r, inInclusiveRange(0.1, 0.3), reason: 'rubber ball on $m');
      }
    });

    test('rubber ball bounces high off a rubber solid', () {
      final onRubber = _bounceRatio('rubberBall', 'rubber');
      final onStone = _bounceRatio('rubberBall', 'stone');
      expect(onRubber, greaterThanOrEqualTo(0.4));
      expect(onRubber, greaterThan(onStone * 2));
    });

    test('a rubber solid makes a wood box bounce (w1_010 bank shot)', () {
      expect(_bounceRatio('woodBox', 'rubber'), greaterThanOrEqualTo(0.35));
    });

    test('a wood box barely bounces off stone', () {
      expect(_bounceRatio('woodBox', 'stone'), lessThan(0.05));
    });

    test('the pair value is the larger of the two surfaces', () {
      final ball = kPayloadSpecs[PayloadKind.rubberBall]!.restitution;
      expect(ball, lessThan(kRubberRestitution));
      expect(ball, greaterThan(kWoodRestitution));
      expect(ball, greaterThan(kStoneRestitution));
    });
  });

  test('a rubber ball dropped 4 m on stone settles within 2.5 s', () {
    expect(_settleSeconds('rubberBall', 'stone'), lessThan(2.5));
  });
}
