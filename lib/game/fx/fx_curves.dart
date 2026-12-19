/// Timing curves of the feedback effects (docs/08-art-and-audio.md §6).
///
/// Pure functions of normalised time `t` (0 at the start of an effect, 1
/// at its end), so they can be tested without a game. Visual only.
library;

import 'dart:math' as math;

import 'package:hook_it/core/constants/render_constants.dart';

/// Cubic ease-out of [t], clamped to 0..1: fast start, gentle finish.
double easeOutCubic(double t) {
  final u = 1 - t.clamp(0.0, 1.0);
  return 1 - u * u * u;
}

/// Quadratic ease-in of [t], clamped to 0..1: gentle start, fast finish.
double easeInQuad(double t) {
  final c = t.clamp(0.0, 1.0);
  return c * c;
}

/// How far the launcher turret is pushed back at [t], as a share of
/// [kLauncherRecoilDistance].
///
/// 0 at the start, 1 at the end of the kick
/// ([kLauncherRecoilKickFraction]), then eased back to 0 at `t = 1`. 0
/// outside 0..1.
double recoilFraction(double t) {
  if (t <= 0 || t >= 1) return 0;
  const k = kLauncherRecoilKickFraction;
  if (t < k) return easeOutCubic(t / k);
  return 1 - easeOutCubic((t - k) / (1 - k));
}

/// The look of a steam puff at one moment ([puffFrame]).
typedef PuffFrame = ({
  double radius,
  double opacity,
  double drift,
  double rise,
});

/// The steam puff at [t]: it swells from [kSteamPuffStartRadius] to
/// [kSteamPuffEndRadius], drifts out along the barrel and up, and fades
/// to nothing at `t = 1`.
PuffFrame puffFrame(double t) {
  final c = t.clamp(0.0, 1.0);
  final e = easeOutCubic(c);
  final fade = 1 - c;
  return (
    radius:
        kSteamPuffStartRadius +
        (kSteamPuffEndRadius - kSteamPuffStartRadius) * e,
    opacity: fade * fade,
    drift: kSteamPuffDrift * e,
    rise: kSteamPuffRise * c,
  );
}

/// Moves [current] towards [target] at [rate] per second over [dt]
/// seconds (exponential approach; frame-rate independent).
double approach(double current, double target, double rate, double dt) =>
    target + (current - target) * math.exp(-rate * dt);

/// The anchor glow brightness (0..1) for a glow [level] (0..1, how lit the
/// anchor is) at [seconds] since the anchor was created.
///
/// The glow pulses between [kAnchorGlowPulseMin] and 1 every
/// [kAnchorGlowPeriodSeconds]. With [reduceMotion] it holds steady at the
/// middle of that range instead of pulsing.
double anchorGlowBrightness(
  double level,
  double seconds, {
  bool reduceMotion = false,
}) {
  final l = level.clamp(0.0, 1.0);
  const min = kAnchorGlowPulseMin;
  if (reduceMotion) return l * (min + 1) / 2;
  final wave =
      0.5 + 0.5 * math.sin(2 * math.pi * seconds / kAnchorGlowPeriodSeconds);
  return l * (min + (1 - min) * wave);
}

/// The scale of a collected gear at [t]: it grows to [kGearPopPeakScale]
/// by [kGearPopGrowFraction], then shrinks to 0 at `t = 1`.
///
/// With [reduceMotion] it stays at 1 (the gear only fades).
double gearPopScale(double t, {bool reduceMotion = false}) {
  if (reduceMotion) return 1;
  final c = t.clamp(0.0, 1.0);
  const k = kGearPopGrowFraction;
  if (c < k) return 1 + (kGearPopPeakScale - 1) * easeOutCubic(c / k);
  return kGearPopPeakScale * (1 - easeInQuad((c - k) / (1 - k)));
}

/// The opacity of a collected gear at [t]: opaque for the first half,
/// then fading linearly to 0 at `t = 1`.
double gearPopOpacity(double t) {
  final c = t.clamp(0.0, 1.0);
  return c < 0.5 ? 1 : (1 - c) / 0.5;
}

/// One sparkle of a collected gear: its offset from the gear centre in
/// metres and its radius.
typedef Sparkle = ({double dx, double dy, double radius});

/// The [kGearSparkleCount] sparkles at [t], evenly spaced round the gear
/// and turned by [turn] radians, flying out to [kGearSparkleReach] and
/// shrinking to nothing. Deterministic: no randomness.
List<Sparkle> gearSparkles(double t, {double turn = 0}) {
  final c = t.clamp(0.0, 1.0);
  final reach = kGearSparkleReach * easeOutCubic(c);
  final radius = kGearSparkleRadius * (1 - c);
  return [
    for (var i = 0; i < kGearSparkleCount; i++)
      (
        dx: math.cos(turn + i * 2 * math.pi / kGearSparkleCount) * reach,
        dy: math.sin(turn + i * 2 * math.pi / kGearSparkleCount) * reach,
        radius: radius,
      ),
  ];
}
