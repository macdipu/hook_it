import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';

void main() {
  const pi = math.pi;

  group('aimAngle', () {
    test('is 0 to the right and positive clockwise (y down)', () {
      expect(aimAngle(Vector2.zero(), Vector2(1, 0)), 0);
      expect(aimAngle(Vector2.zero(), Vector2(0, 1)), closeTo(pi / 2, 1e-12));
      expect(aimAngle(Vector2.zero(), Vector2(0, -1)), closeTo(-pi / 2, 1e-12));
    });
  });

  group('clampAimAngle', () {
    test('keeps angles inside the arc', () {
      expect(clampAimAngle(-1, -2.5, -0.5), closeTo(-1, 1e-12));
    });

    test('snaps to the nearer bound', () {
      expect(clampAimAngle(0, -2.5, -0.5), closeTo(-0.5, 1e-12));
      expect(clampAimAngle(-3, -2.5, -0.5), closeTo(-2.5, 1e-12));
      // Below the launcher: 1.2 is 1.7 rad past -0.5 but 2.58 rad before
      // -2.5; 2.2 is 2.7 rad past -0.5 but 1.58 rad before -2.5.
      expect(clampAimAngle(1.2, -2.5, -0.5), closeTo(-0.5, 1e-12));
      expect(clampAimAngle(2.2, -2.5, -0.5), closeTo(-2.5, 1e-12));
    });

    test('handles an arc that crosses ±π', () {
      // From 2.5 clockwise through π to -2.5 (aiming left).
      expect(clampAimAngle(pi, 2.5, -2.5), closeTo(pi, 1e-12));
      expect(clampAimAngle(-2.8, 2.5, -2.5), closeTo(-2.8, 1e-12));
      expect(clampAimAngle(-2, 2.5, -2.5), closeTo(-2.5, 1e-12));
      expect(clampAimAngle(2, 2.5, -2.5), closeTo(2.5, 1e-12));
    });

    test('a full circle never clamps', () {
      expect(clampAimAngle(3, -pi, pi), closeTo(3, 1e-12));
      expect(isAimClamped(3, -pi, pi), isFalse);
    });

    test('isAimClamped reports angles outside the arc', () {
      expect(isAimClamped(-1, -2.5, -0.5), isFalse);
      expect(isAimClamped(0, -2.5, -0.5), isTrue);
    });
  });
}
