import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';

/// The anchor glow: it fades in while the anchor is lit (the aim line
/// snaps to it, or the rope is tied to it) and out when it is not, and
/// pulses while it shows ([anchorGlowBrightness]).
///
/// Plain state advanced by frame time; visual only.
final class AnchorGlow {
  double _level = 0;
  double _seconds = 0;

  /// How lit the anchor is, 0..1 (eased towards the last `lit` value).
  double get level => _level;

  /// Seconds the glow has run, for the pulse phase.
  double get seconds => _seconds;

  /// Advances the glow by [dt] seconds, easing towards full when [lit].
  void update(double dt, {required bool lit}) {
    _seconds += dt;
    _level = approach(_level, lit ? 1 : 0, kAnchorGlowFadeRate, dt);
    if (_level < 1e-3) _level = 0;
  }

  /// The halo brightness to draw now, 0..1.
  double brightness({bool reduceMotion = false}) =>
      anchorGlowBrightness(_level, _seconds, reduceMotion: reduceMotion);
}
