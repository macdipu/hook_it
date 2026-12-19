import 'dart:math' as math;

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';

/// The anchor ring's spin when a rope is tied to it
/// (docs/08-art-and-audio.md §6): [kAnchorSpinTurns] clockwise turns over
/// [kAnchorSpinSeconds], eased out, started by [start].
///
/// Plain state advanced by frame time; visual only.
final class AnchorSpin {
  double _elapsed = kAnchorSpinSeconds;

  /// Whether the ring is still spinning.
  bool get active => _elapsed < kAnchorSpinSeconds;

  /// The ring's turn from its rest pose now, in radians (0 at rest).
  double get angle => anchorSpinAngle(_elapsed / kAnchorSpinSeconds);

  /// Starts (or restarts) the spin.
  void start() => _elapsed = 0;

  /// Advances the spin by [dt] seconds.
  void update(double dt) {
    if (active) _elapsed += dt;
  }
}

/// The anchor ring's turn at normalised time [t], in radians: eased out
/// from 0 to [kAnchorSpinTurns] full turns, and 0 (at rest) outside
/// `0 < t < 1`.
double anchorSpinAngle(double t) {
  if (t <= 0 || t >= 1) return 0;
  return 2 * math.pi * kAnchorSpinTurns * easeOutCubic(t);
}
