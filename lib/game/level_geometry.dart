/// Conversions from level-file values to physics values.
library;

import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/levels/model/vec2.dart';

/// Converts [degrees] (level files) to radians (physics).
///
/// Both use the same orientation: 0 is +x and positive is clockwise on
/// screen, because +y points down (docs/04-physics-spec.md §1).
double degToRad(double degrees) => degrees * math.pi / 180;

/// Level-file vectors as physics vectors.
extension Vec2ToVector2 on Vec2 {
  /// A new [Vector2] with the same coordinates, in metres.
  Vector2 get vector => Vector2(x, y);
}

/// The unit vector of [angleRad] (0 = +x, positive = clockwise).
Vector2 unitVector(double angleRad) =>
    Vector2(math.cos(angleRad), math.sin(angleRad));
