import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart' show Vector2;
import 'package:hook_it/game/fx/timed_effect.dart';

/// What a [BurstEffect] is made of.
enum BurstShape {
  /// Soft puffs, such as dust and smoke.
  puff,

  /// Round sparks.
  spark,

  /// Tumbling paper.
  paper,

  /// Hearts.
  heart,
}

/// Bits flying out from a point, with an optional ring of light.
///
/// Drawn in code and spread by the golden angle, so it looks scattered but is
/// the same every time. Cosmetic: it never touches a body.
class BurstEffect extends TimedEffect {
  /// Creates a burst.
  BurstEffect({
    required super.position,
    required super.duration,
    required this.colors,
    required this.count,
    required this.speed,
    this.shape = BurstShape.spark,
    this.bitSize = 0.1,
    this.gravity = 0,
    this.ring = 0,
    this.direction,
    this.delay = 0,
  });

  /// The barrel's explosion.
  factory BurstEffect.explosion(Vector2 at) => BurstEffect(
    position: at,
    duration: 0.7,
    colors: const [
      Color(0xFFFFF3B0),
      Color(0xFFFFB02E),
      Color(0xFFFF6A1F),
      Color(0xFF5A4A44),
    ],
    count: 26,
    speed: 5.5,
    shape: BurstShape.puff,
    bitSize: 0.42,
    ring: 2.6,
  );

  /// Something small bursting in [color].
  factory BurstEffect.pop(Vector2 at, Color color) => BurstEffect(
    position: at,
    duration: 0.45,
    colors: [color, const Color(0xFFFFFFFF)],
    count: 14,
    speed: 4,
    bitSize: 0.09,
    gravity: 6,
    ring: 0.8,
  );

  /// Dust thrown up off a surface; [away] points out of it (radians).
  factory BurstEffect.dust(Vector2 at, double away, double strength) =>
      BurstEffect(
        position: at,
        duration: 0.4,
        colors: const [Color(0x99E8DCC8), Color(0x77CDBBA0)],
        count: 4 + (strength * 5).round(),
        speed: 1 + 1.4 * strength,
        shape: BurstShape.puff,
        bitSize: 0.13 + 0.09 * strength,
        direction: away,
      );

  /// Drops off a water surface.
  factory BurstEffect.splash(Vector2 at) => BurstEffect(
    position: at,
    duration: 0.6,
    colors: const [Color(0xDDBFE9FF), Color(0xDD6FC3F2)],
    count: 13,
    speed: 4.2,
    bitSize: 0.08,
    gravity: 11,
    direction: -math.pi / 2,
  );

  /// A flash of light only, for players who asked for less motion.
  factory BurstEffect.glow(Vector2 at, Color color, double radius) =>
      BurstEffect(
        position: at,
        duration: 0.35,
        colors: [color],
        count: 0,
        speed: 0,
        ring: radius,
      );

  /// The colours, taking turns.
  final List<Color> colors;

  /// How many bits.
  final int count;

  /// The speed of the fastest bits (m/s).
  final double speed;

  /// What the bits look like.
  final BurstShape shape;

  /// The size of a bit (m).
  final double bitSize;

  /// How fast they fall (m/s²).
  final double gravity;

  /// How wide the ring of light grows (m); 0 for none.
  final double ring;

  /// The middle of the spray (radians), or `null` for all round.
  final double? direction;

  /// Seconds before it starts.
  final double delay;

  static const double _golden = 2.399963;
  static const double _drag = 2.2;

  final Paint _paint = Paint();

  double get _t => math.max(0, elapsed - delay) / duration;

  @override
  bool get finished => elapsed >= duration + delay;

  /// Where bit [i] is after [seconds].
  Offset bitAt(int i, double seconds) {
    final turn = (i * _golden) % (2 * math.pi);
    final way = switch (direction) {
      null => turn,
      final middle => middle + (turn / math.pi - 1) * 1.25,
    };
    final v = speed * (0.45 + 0.55 * ((i * 7) % 11) / 10);
    // Thrown out, then slowed by the air.
    final d = v * (1 - math.exp(-_drag * seconds)) / _drag;
    return Offset(
      math.cos(way) * d,
      math.sin(way) * d + gravity * seconds * seconds / 2,
    );
  }

  @override
  void render(Canvas canvas) {
    if (elapsed < delay) return;
    final t = _t;
    if (t >= 1) return;
    final fade = 1 - t;
    if (ring > 0) {
      final grown = 1 - math.pow(1 - t, 3).toDouble();
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05 + 0.3 * fade * ring / 2.6
        ..color = colors.first.withValues(alpha: 0.7 * fade * fade);
      canvas.drawCircle(Offset.zero, ring * grown, _paint);
      _paint.style = PaintingStyle.fill;
    }
    final seconds = t * duration;
    for (var i = 0; i < count; i++) {
      final color = colors[i % colors.length];
      _paint.color = color.withValues(alpha: color.a * math.min(1, fade * 2));
      final at = bitAt(i, seconds);
      switch (shape) {
        case BurstShape.puff:
          final grown = bitSize * (0.5 + 0.9 * t) * (0.7 + 0.3 * (i % 3) / 2);
          _paint.color = color.withValues(alpha: color.a * fade);
          canvas.drawCircle(at, grown, _paint);
        case BurstShape.spark:
          canvas.drawCircle(at, bitSize * fade, _paint);
        case BurstShape.paper:
          canvas
            ..save()
            ..translate(at.dx, at.dy)
            ..rotate(i + seconds * (4 + i % 5))
            ..scale(1, math.cos(seconds * 9 + i))
            ..drawRect(
              Rect.fromCenter(
                center: Offset.zero,
                width: bitSize * 1.7,
                height: bitSize,
              ),
              _paint,
            )
            ..restore();
        case BurstShape.heart:
          canvas
            ..save()
            ..translate(at.dx, at.dy)
            ..scale(bitSize * (0.7 + 0.5 * (i % 3) / 2))
            ..drawPath(_heart, _paint)
            ..restore();
      }
    }
  }

  static final Path _heart = Path()
    ..moveTo(0, 0.9)
    ..cubicTo(-1.6, -0.2, -0.9, -1.3, 0, -0.5)
    ..cubicTo(0.9, -1.3, 1.6, -0.2, 0, 0.9)
    ..close();
}
