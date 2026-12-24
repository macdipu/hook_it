import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/factory_background.dart';
import 'package:hook_it/game/render/world_theme.dart';

/// The golden-ratio fraction, for evenly spread, repeatable positions.
const double _phi = 0.6180339887498949;

/// The outline of one treetop layer over a level [width] metres wide: a row
/// of rounded crowns [bumpWidth] wide and up to [height] tall standing on
/// [baseline] (metres from the top), filled down to [bottom].
///
/// Crown heights come from fixed sines of the crown index (no randomness);
/// [sway] shifts the crown tops sideways by that many metres, so the same
/// arguments always give the same path.
Path forestTreeline({
  required double width,
  required double baseline,
  required double bottom,
  required double height,
  required double bumpWidth,
  double sway = 0,
}) {
  final path = Path()..moveTo(-bumpWidth, bottom);
  final count = (width / bumpWidth).ceil() + 2;
  path.lineTo(-bumpWidth, baseline);
  for (var i = -1; i < count; i++) {
    final x0 = i * bumpWidth;
    final crown =
        height * (0.55 + 0.3 * math.sin(i * 2.3 + 0.7) * math.sin(i * 0.9));
    final top = baseline - crown.clamp(height * 0.25, height);
    path.cubicTo(
      x0 + bumpWidth * 0.05 + sway,
      top,
      x0 + bumpWidth * 0.95 + sway,
      top,
      x0 + bumpWidth,
      baseline,
    );
  }
  return path
    ..lineTo(count * bumpWidth, bottom)
    ..close();
}

/// Where firefly [index] of [count] is at [seconds], in a level of [size]
/// metres, and how bright it glows (0–1).
///
/// Home points are spread over the lower two thirds by golden-ratio
/// sequences; each drifts on a small loop and pulses out of phase with its
/// neighbours. Deterministic: same arguments, same answer.
({Offset position, double glow}) fireflyAt(
  int index,
  int count,
  Size size,
  double seconds,
) {
  final u = (index * _phi + 0.11) % 1;
  final v = ((index + 0.5) / math.max(1, count) * 0.97 + 0.31 * index) % 1;
  final home = Offset(u * size.width, size.height * (0.33 + 0.62 * v));
  final w = kForestFireflyRadPerSecond * (0.7 + 0.6 * ((index * _phi) % 1));
  final p = index * 2.399963; // golden angle
  final drift = Offset(
    math.cos(seconds * w + p),
    math.sin(seconds * w * 1.3 + p),
  );
  final glow = 0.5 + 0.5 * math.sin(seconds * w * 2.1 + p * 1.7);
  return (position: home + drift * kForestFireflyDrift, glow: glow);
}

/// How many fireflies a level of [size] metres shows.
int fireflyCount(Size size) => math.min(
  kForestFireflyMax,
  (size.width * size.height * kForestFirefliesPerSquareMetre).round(),
);

/// The theme background drawn behind a level (docs/08-art-and-audio.md §4).
///
/// Forest: a warm sky over sunlit green, the sun's glow, golden light
/// shafts, three swaying layers of treetops and drifting fireflies.
/// Factory: see [FactoryBackground]. The workshop draws nothing (World 1
/// keeps its plain backdrop).
///
/// Cosmetic only: a plain component with no body. It never reads or
/// changes physics; its clock is its own (the frame `dt`) and the motion
/// is a pure function of it. With [reduceMotion] returning `true` the
/// clock is held at 0, so the picture is still.
class ThemeBackground extends PositionComponent {
  /// Creates the background of [theme] for a level of [levelSize] metres.
  ThemeBackground({
    required this.theme,
    required Vector2 levelSize,
    bool Function()? reduceMotion,
  }) : reduceMotion = reduceMotion ?? _never,
       super(size: levelSize, priority: kThemeBackgroundPriority);

  static bool _never() => false;

  /// The theme drawn.
  final WorldTheme theme;

  /// Whether motion is reduced (read every frame).
  final bool Function() reduceMotion;

  double _seconds = 0;

  /// The cosmetic clock, in seconds (0 while motion is reduced).
  double get seconds => _seconds;

  final Paint _fill = Paint();
  final FactoryBackground _factory = FactoryBackground();
  Picture? _still;
  Size? _stillSize;

  @override
  void update(double dt) {
    super.update(dt);
    _seconds = reduceMotion() ? 0 : _seconds + dt;
  }

  @override
  void render(Canvas canvas) {
    switch (theme) {
      case WorldTheme.forest:
        renderForest(canvas, size.toSize(), _seconds);
      case WorldTheme.factory:
        _factory.render(canvas, size.toSize(), _seconds);
      case WorldTheme.workshop:
        break;
    }
  }

  @override
  void onRemove() {
    _still?.dispose();
    _still = null;
    _factory.dispose();
    super.onRemove();
  }

  /// Draws the forest background for a level of [size] metres at
  /// [seconds] on the cosmetic clock.
  ///
  /// The still part (sky, sun, light shafts) is recorded once per size.
  void renderForest(Canvas canvas, Size size, double seconds) {
    if (_still == null || _stillSize != size) {
      _still?.dispose();
      final recorder = PictureRecorder();
      _renderSky(Canvas(recorder), size);
      _still = recorder.endRecording();
      _stillSize = size;
    }
    canvas.drawPicture(_still!);
    for (final (i, layer) in kForestTreelines.indexed) {
      final sway =
          layer.sway * math.sin(seconds * kForestSwayRadPerSecond + i * 1.7);
      _fill.color = layer.color;
      canvas.drawPath(
        forestTreeline(
          width: size.width,
          baseline: size.height * layer.baseline,
          bottom: size.height,
          height: layer.height,
          bumpWidth: layer.width,
          sway: sway,
        ),
        _fill,
      );
    }
    _renderFireflies(canvas, size, seconds);
  }

  static void _renderSky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        kForestSkyColors,
        kForestSkyStops,
      );
    canvas.drawRect(rect, paint);
    final sun = Offset(
      size.width * kForestSunCentre.dx,
      size.height * kForestSunCentre.dy,
    );
    paint.shader = Gradient.radial(sun, size.width * kForestSunRadius, [
      kForestSunColor,
      kForestSunColor.withValues(alpha: 0),
    ]);
    canvas.drawRect(rect, paint);
    final drop = size.height;
    final lean = kForestShaftLean * drop;
    for (var i = 0; i < kForestLightShafts; i++) {
      final x = sun.dx - (i + 0.5) * size.width / (kForestLightShafts + 1);
      final w = kForestShaftWidth * (0.7 + 0.6 * ((i * _phi) % 1));
      final shaft = Path()
        ..moveTo(x - w / 2, 0)
        ..lineTo(x + w / 2, 0)
        ..lineTo(x + w / 2 + lean, drop)
        ..lineTo(x - w / 2 + lean, drop)
        ..close();
      paint.shader = Gradient.linear(Offset(x, 0), Offset(x + lean, drop), [
        kForestShaftColor,
        kForestShaftColor.withValues(alpha: 0),
      ]);
      canvas.drawPath(shaft, paint);
    }
  }

  /// Fireflies: a faint halo, a brighter ring and a core, all scaled by
  /// the glow (plain circles, no per-frame shaders).
  void _renderFireflies(Canvas canvas, Size size, double seconds) {
    final count = fireflyCount(size);
    for (var i = 0; i < count; i++) {
      final f = fireflyAt(i, count, size, seconds);
      final r = kForestFireflyRadius * (0.6 + 0.4 * f.glow);
      for (final (scale, alpha) in const [
        (2.5, 0.12),
        (1.3, 0.3),
        (0.4, 1.0),
      ]) {
        _fill.color = kForestFireflyColor.withValues(
          alpha: alpha * (0.35 + 0.65 * f.glow),
        );
        canvas.drawCircle(f.position, r * scale, _fill);
      }
    }
  }
}
