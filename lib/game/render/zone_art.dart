import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// A water zone: a translucent fill that deepens downwards, drifting
/// caustic lines and a wave strip tiled along the top edge that scrolls
/// with time (docs/08 §4). Visual only; the animation is a pure function
/// of the cosmetic time, with no randomness.
final class WaterArt {
  /// Creates the art for the zone [rect] (metres, body frame), using the
  /// atlas [surface] strip or, when it is `null`, a code-drawn wave line.
  WaterArt(this.rect, this.surface)
    : _fill = Paint()
        ..shader = Gradient.linear(rect.topCenter, rect.bottomCenter, const [
          kWaterTopColor,
          kWaterDeepColor,
        ]);

  /// The zone rectangle.
  final Rect rect;

  /// The tiled surface strip, or `null`.
  final SpriteArt? surface;

  final Paint _fill;
  final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kWaterCausticWidth
    ..color = kWaterCausticColor;
  final Paint _foam = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kWaterCausticWidth * 1.5
    ..color = kWaterFoamColor;

  /// The horizontal offset of the surface tiles at [seconds]:
  /// `0 ≤ offset < kWaterSurfaceTileMetres`.
  static double surfaceOffset(double seconds) =>
      (seconds * kWaterSurfaceScrollSpeed) % kWaterSurfaceTileMetres;

  /// The centres (x) of the surface tiles at [seconds], covering the zone
  /// width with one spare tile on each side.
  List<double> tileCentres(double seconds) {
    const tile = kWaterSurfaceTileMetres;
    final start = rect.left - tile + surfaceOffset(seconds);
    return [for (var x = start; x < rect.right + tile; x += tile) x + tile / 2];
  }

  /// A wave line across the zone at height [y], at phase [phase].
  Path wave(double y, double phase) {
    final path = Path();
    const steps = 24;
    for (var i = 0; i <= steps; i++) {
      final x = rect.left + rect.width * i / steps;
      final dy =
          kWaterWaveAmplitude *
          math.sin(2 * math.pi * x / kWaterWaveLength + phase);
      if (i == 0) {
        path.moveTo(x, y + dy);
      } else {
        path.lineTo(x, y + dy);
      }
    }
    return path;
  }

  /// Draws the water at [seconds] of cosmetic time (pass 0 for the static,
  /// reduced-motion look).
  void render(Canvas canvas, double seconds) {
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(rect, _fill);
    for (var i = 1; i <= kWaterCausticLines; i++) {
      final y = rect.top + rect.height * i / (kWaterCausticLines + 1);
      canvas.drawPath(
        wave(y, seconds * kWaterCausticRadPerSecond * (i.isEven ? -1 : 1) + i),
        _line,
      );
    }
    canvas.restore();
    final s = surface;
    if (s == null) {
      canvas.drawPath(
        wave(rect.top, seconds * kWaterCausticRadPerSecond),
        _foam,
      );
      return;
    }
    // The crest may rise above the zone's top edge; clip only the sides.
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(rect.left, rect.top - 1, rect.right, rect.bottom),
      );
    for (final x in tileCentres(seconds)) {
      canvas
        ..save()
        ..translate(x, rect.top);
      s.render(canvas);
      canvas.restore();
    }
    canvas.restore();
  }
}

/// One wind streak: a segment and its opacity (0–1).
typedef WindStreak = ({Offset from, Offset to, double opacity});

/// The streaks of a wind zone [rect] blowing along the unit [direction] at
/// [seconds], drifting at [speed] m/s.
///
/// Each streak has a fixed lane across the wind and a fixed starting
/// point along it (from the golden-ratio sequence, so no randomness); it
/// drifts downwind, wraps round and fades in and out at the ends of its
/// run. With [seconds] 0 the streaks stand still (reduced motion).
List<WindStreak> windStreaks(
  Rect rect,
  Offset direction,
  double seconds,
  double speed,
) {
  final len = direction.distance;
  if (len == 0 || rect.isEmpty) return const [];
  final a = direction / len;
  final b = Offset(-a.dy, a.dx);
  final c = rect.center;
  var minA = double.infinity;
  var maxA = double.negativeInfinity;
  var minB = double.infinity;
  var maxB = double.negativeInfinity;
  for (final p in [
    rect.topLeft,
    rect.topRight,
    rect.bottomLeft,
    rect.bottomRight,
  ]) {
    final d = p - c;
    final pa = d.dx * a.dx + d.dy * a.dy;
    final pb = d.dx * b.dx + d.dy * b.dy;
    minA = math.min(minA, pa);
    maxA = math.max(maxA, pa);
    minB = math.min(minB, pb);
    maxB = math.max(maxB, pb);
  }
  const streak = kWindStreakLength;
  final run = maxA - minA + streak;
  final count = (rect.width * rect.height * kWindStreaksPerSquareMetre)
      .ceil()
      .clamp(1, kWindStreakMax);
  double frac(double v) => v - v.floorToDouble();
  return [
    for (var i = 0; i < count; i++)
      () {
        final s = frac(i * 0.6180339887 + seconds * speed / run);
        final lane = minB + (maxB - minB) * frac(i * 0.7548776662 + 0.25);
        final start = minA - streak + s * run;
        final from = c + a * start + b * lane;
        return (
          from: from,
          to: from + a * streak,
          opacity: math.sin(math.pi * s),
        );
      }(),
  ];
}

/// A wind zone: a faint fill and streaks drifting downwind. Visual only.
final class WindArt {
  /// Creates the art for the zone [rect] blowing along [direction] at
  /// [speed] m/s of streak drift.
  WindArt(this.rect, this.direction, this.speed);

  /// The zone rectangle.
  final Rect rect;

  /// The wind direction (unit vector).
  final Offset direction;

  /// How fast the streaks drift, in m/s.
  final double speed;

  final Paint _fill = Paint()..color = kWindFillColor;
  final Paint _streak = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kWindStreakWidth
    ..strokeCap = StrokeCap.round;

  /// Draws the zone at [seconds] of cosmetic time (0: static).
  void render(Canvas canvas, double seconds) {
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(rect, _fill);
    for (final s in windStreaks(rect, direction, seconds, speed)) {
      _streak.color = kWindStreakColor.withValues(
        alpha: kWindStreakColor.a * s.opacity,
      );
      canvas.drawLine(s.from, s.to, _streak);
    }
    canvas.restore();
  }
}

/// The streak drift speed of a wind of [strength], in m/s.
double windStreakSpeed(double strength) =>
    (strength.abs() * kWindStreakSpeedPerStrength).clamp(
      kWindStreakMinSpeed,
      kWindStreakMaxSpeed,
    );
