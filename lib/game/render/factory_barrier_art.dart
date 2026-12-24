import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hazard_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The factory's electric barrier (WP AO): two emitters facing each other.
///
/// Live, their prongs are open round bright orbs and two jagged arcs jump
/// between them. Off, the prongs are shut over dark orbs and only a row of
/// small dots marks the line. The two states differ in outline, so they
/// read without colour. Drawn with the same inputs as [ElectricArt]. Visual
/// only.
final class FactoryBarrierArt {
  /// Wraps the emitter's two looks.
  FactoryBarrierArt({required this.live, required this.off});

  /// The emitter with open prongs.
  final SpriteArt live;

  /// The emitter with shut prongs.
  final SpriteArt off;

  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final Paint _dot = Paint()..color = kFactoryBarrierOffColor;

  /// The atlas frame name of the [live] or off emitter.
  static String frameName({required bool live}) =>
      '${kFactoryBarrierFrameBase}_0${live ? 0 : 1}';

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// either frame is missing (the hazard keeps [ElectricArt]).
  static FactoryBarrierArt? resolve(HookItAtlas? atlas) {
    SpriteArt? sprite({required bool live}) {
      final name = frameName(live: live);
      return SpriteArt.resolve(atlas?.owner(name), name);
    }

    final live = sprite(live: true);
    final off = sprite(live: false);
    if (live == null || off == null) return null;
    return FactoryBarrierArt(live: live, off: off);
  }

  /// The dots along a barrier from [from] to [to] that is off: evenly
  /// spaced, clear of both emitters.
  static List<Offset> offDots(Offset from, Offset to) {
    final d = to - from;
    final n = (d.distance / kFactoryBarrierOffDotSpacing).round();
    return [for (var i = 1; i < n; i++) from + d * (i / n)];
  }

  /// Draws the barrier from [from] to [to] (metres) at [seconds] of
  /// cosmetic time (0 with reduced motion: the arcs hold still).
  void render(
    Canvas canvas,
    Offset from,
    Offset to, {
    required bool live,
    required double seconds,
  }) {
    final d = to - from;
    final toward = d.distance == 0 ? const Offset(1, 0) : d / d.distance;
    if (live) {
      _renderArcs(canvas, from, to, toward, seconds);
    } else {
      for (final p in offDots(from, to)) {
        canvas.drawCircle(p, kFactoryBarrierOffDotRadius, _dot);
      }
    }
    final node = live ? this.live : off;
    for (final (p, direction) in [
      (from, toward.direction),
      (to, toward.direction + math.pi),
    ]) {
      canvas
        ..save()
        ..translate(p.dx, p.dy);
      node.render(canvas, angle: direction);
      canvas.restore();
    }
  }

  void _renderArcs(
    Canvas canvas,
    Offset from,
    Offset to,
    Offset toward,
    double seconds,
  ) {
    final a = from + toward * kFactoryBarrierOrbOffset;
    final b = to - toward * kFactoryBarrierOrbOffset;
    final step = (seconds * kElectricFlickerHz).floor();
    final main = Path()..addPolygon(electricArcPoints(a, b, step), false);
    // Half a turn out of step, so the two arcs cross each other.
    final second = Path()
      ..addPolygon(electricArcPoints(a, b, step * 2 + 7), false);
    for (final glow in kFactoryBarrierGlow) {
      _stroke
        ..strokeWidth = glow.width
        ..color = glow.color;
      canvas.drawPath(main, _stroke);
      _dot.color = glow.color;
      for (final p in [a, b]) {
        canvas.drawCircle(
          p,
          kFactoryBarrierHaloRadius * (0.5 + glow.width * 1.6),
          _dot,
        );
      }
    }
    _dot.color = kFactoryBarrierOffColor;
    _stroke.color = kElectricArcColor;
    for (final (i, arc) in [main, second].indexed) {
      _stroke.strokeWidth = kFactoryBarrierArcWidths[i];
      canvas.drawPath(arc, _stroke);
    }
  }
}
