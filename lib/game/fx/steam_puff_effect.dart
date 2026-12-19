import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';
import 'package:hook_it/game/fx/timed_effect.dart';

/// The steam puff at the launcher muzzle when the hook fires
/// (docs/08-art-and-audio.md §3: "steam puff").
///
/// Three soft blobs that swell, drift out along the barrel and rise
/// ([puffFrame]) over [kSteamPuffSeconds], then the component removes
/// itself. Its local +x is the barrel direction. Drawn procedurally; there
/// is no puff sprite in the atlas. Visual only.
class SteamPuffEffect extends TimedEffect {
  /// Creates a puff at [muzzle] (metres) facing [barrelAngle] radians
  /// (clockwise from +x).
  SteamPuffEffect({required Vector2 muzzle, required double barrelAngle})
    : super(
        duration: kSteamPuffSeconds,
        position: muzzle.clone(),
        angle: barrelAngle,
      );

  /// Blob offsets (along the barrel as a share of the drift, sideways as
  /// a share of the radius) and sizes (share of the radius). Fixed, so
  /// the puff looks the same every time.
  static const List<(double, double, double)> blobs = [
    (0.2, 0, 0.8),
    (0.6, -0.35, 1),
    (1, 0.3, 0.7),
  ];

  final Paint _paint = Paint();

  @override
  void render(Canvas canvas) {
    final f = puffFrame(progress);
    if (f.opacity <= 0) return;
    _paint.color = kSteamPuffColor.withValues(
      alpha: kSteamPuffColor.a * f.opacity,
    );
    // World up (0, -rise) seen in the turned local frame.
    final up = Offset(-f.rise * math.sin(angle), -f.rise * math.cos(angle));
    for (final (along, side, size) in blobs) {
      canvas.drawCircle(
        Offset(f.drift * along, side * f.radius) + up,
        f.radius * size,
        _paint,
      );
    }
  }
}
