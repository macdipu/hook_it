/// Aim angle helpers shared by the launcher and the input router.
///
/// Angles are radians, 0 = +x, positive = clockwise (y points down;
/// docs/04-physics-spec.md §1).
library;

import 'dart:math' as math;

import 'package:flame/components.dart';

/// The angle from [from] toward [to].
double aimAngle(Vector2 from, Vector2 to) =>
    math.atan2(to.y - from.y, to.x - from.x);

/// Clamps [angle] into the arc from [minAngle] clockwise to [maxAngle].
///
/// The arc may cross ±π (for example `minAngle = 2.5`, `maxAngle = -2.5`
/// after normalising). An angle outside the arc snaps to the nearer bound.
/// The result is normalised to `(-π, π]`.
double clampAimAngle(double angle, double minAngle, double maxAngle) {
  const tau = 2 * math.pi;
  final span = _wrap(maxAngle - minAngle);
  if (span == 0 && maxAngle != minAngle) return _normalise(angle);
  final offset = _wrap(angle - minAngle);
  if (offset <= span) return _normalise(minAngle + offset);
  final pastMax = offset - span;
  final beforeMin = tau - offset;
  return _normalise(pastMax <= beforeMin ? minAngle + span : minAngle);
}

/// Wraps [a] into `(-π, π]`.
double _normalise(double a) {
  final w = _wrap(a);
  return w > math.pi ? w - 2 * math.pi : w;
}

/// Whether [angle] lies outside the arc and would be changed by
/// [clampAimAngle].
bool isAimClamped(double angle, double minAngle, double maxAngle) {
  final span = _wrap(maxAngle - minAngle);
  if (span == 0 && maxAngle != minAngle) return false;
  return _wrap(angle - minAngle) > span;
}

/// Wraps [a] into `[0, 2π)`.
double _wrap(double a) {
  const tau = 2 * math.pi;
  final r = a % tau;
  return r < 0 ? r + tau : r;
}
