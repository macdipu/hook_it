/// Shake, hit-stop and squash: small bits of state moved by frame time.
///
/// All of them are cosmetic and repeatable (no randomness). None touches a
/// body: hit-stop holds the clock between two ticks, which the simulation
/// cannot notice (`LevelWorld.holdBefore`).
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/feedback_constants.dart';

/// Shakes the picture after a blow.
final class ScreenShake {
  double _size = 0;
  double _seconds = 0;

  /// How far the picture may be off its place now, in metres.
  double get size => _size;

  /// How far it is off, in metres.
  Offset get offset => _size == 0
      ? Offset.zero
      : Offset(
          math.sin(_seconds * kShakeSpeed) * _size,
          math.sin(_seconds * kShakeSpeed * 1.31 + 1) * _size,
        );

  /// Shakes by [metres], unless it already shakes harder.
  void kick(double metres) {
    if (metres <= _size) return;
    _size = metres;
    _seconds = 0;
  }

  /// Advances by [dt] seconds.
  void update(double dt) {
    if (_size == 0) return;
    _seconds += dt;
    _size *= math.exp(-kShakeDecay * dt);
    if (_size < 0.002) _size = 0;
  }
}

/// Freezes the game for a few frames after a blow.
final class HitStop {
  double _left = 0;
  double _rest = 0;

  /// Whether the clock is held.
  bool get isHolding => _left > 0;

  /// Freezes for [seconds], unless the last freeze was a moment ago.
  void hit(double seconds) {
    if (_rest > 0) return;
    _left = seconds;
    _rest = kHitStopRest;
  }

  /// Advances by [dt] seconds.
  void update(double dt) {
    _left = math.max(0, _left - dt);
    _rest = math.max(0, _rest - dt);
  }
}

/// How a payload is flattened by a hit, wobbling back to its shape.
final class ImpactSquash {
  double _size = 0;
  double _seconds = 0;

  /// The world direction (radians) it is flattened along.
  double get angle => _angle;
  double _angle = 0;

  /// Whether it is out of shape.
  bool get isActive => _size != 0;

  /// The flattening now: positive is squashed, negative stretched.
  double get amount =>
      _size * math.exp(-kSquashDecay * _seconds) * _wobble(_seconds);

  static double _wobble(double s) => math.cos(s * kSquashSpeed);

  /// Scale along [angle].
  double get along => 1 - amount;

  /// Scale across [angle].
  double get across => 1 + amount * kSquashBulge;

  /// Flattens by [size] (a fraction) along [angle] radians.
  void hit(double angle, double size) {
    if (size <= 0 || size < amount.abs()) return;
    _angle = angle;
    _size = size;
    _seconds = 0;
  }

  /// Advances by [dt] seconds.
  void update(double dt) {
    if (_size == 0) return;
    _seconds += dt;
    if (_size * math.exp(-kSquashDecay * _seconds) < 0.004) _size = 0;
  }
}
