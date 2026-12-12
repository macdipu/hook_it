import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/render_math.dart';

void main() {
  const step = 2 * math.pi / 32;

  group('rotationFrameIndex', () {
    test('picks the nearest of 32 frames', () {
      expect(rotationFrameIndex(0, 32), 0);
      expect(rotationFrameIndex(step, 32), 1);
      expect(rotationFrameIndex(step * 0.49, 32), 0);
      expect(rotationFrameIndex(step * 0.51, 32), 1);
      expect(rotationFrameIndex(math.pi, 32), 16);
    });

    test('wraps negative angles (counter-clockwise)', () {
      expect(rotationFrameIndex(-step, 32), 31);
      expect(rotationFrameIndex(-math.pi / 2, 32), 24);
      expect(rotationFrameIndex(-step * 0.4, 32), 0);
    });

    test('wraps past a full turn', () {
      expect(rotationFrameIndex(2 * math.pi, 32), 0);
      expect(rotationFrameIndex(2 * math.pi - step * 0.4, 32), 0);
      expect(rotationFrameIndex(4 * math.pi + 3 * step, 32), 3);
      expect(rotationFrameIndex(-6 * math.pi - 2 * step, 32), 30);
    });

    test('is 0 for no frames or a non-finite angle', () {
      expect(rotationFrameIndex(1, 0), 0);
      expect(rotationFrameIndex(double.nan, 32), 0);
    });

    test('frame angle is index × 2π / count', () {
      expect(rotationFrameAngle(8, 32), closeTo(math.pi / 2, 1e-12));
    });
  });

  group('shortestAngleDelta', () {
    test('takes the short way round', () {
      expect(shortestAngleDelta(0, 0.5), closeTo(0.5, 1e-12));
      expect(shortestAngleDelta(3, -3), closeTo(2 * math.pi - 6, 1e-12));
      expect(shortestAngleDelta(-3, 3), closeTo(6 - 2 * math.pi, 1e-12));
    });
  });

  group('snapshotBlend', () {
    test('draws one tick behind, blended by alpha', () {
      // Snapshots at ticks 4 and 5; clock about to run tick 5.
      expect(
        snapshotBlend(prevTick: 4, currTick: 5, clockTick: 5, alpha: 0),
        0,
      );
      expect(
        snapshotBlend(prevTick: 4, currTick: 5, clockTick: 5, alpha: 0.25),
        0.25,
      );
    });

    test('spreads over a multi-tick gap and clamps', () {
      expect(
        snapshotBlend(prevTick: 2, currTick: 4, clockTick: 4, alpha: 0),
        0.5,
      );
      expect(
        snapshotBlend(prevTick: 2, currTick: 4, clockTick: 9, alpha: 0),
        1,
      );
      expect(
        snapshotBlend(prevTick: 2, currTick: 4, clockTick: 0, alpha: 0),
        0,
      );
    });

    test('is 1 when both snapshots are the same tick', () {
      expect(
        snapshotBlend(prevTick: 3, currTick: 3, clockTick: 3, alpha: 0.5),
        1,
      );
    });
  });
}
