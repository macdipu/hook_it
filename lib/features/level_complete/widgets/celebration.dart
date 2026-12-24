import 'dart:math' as math;

import 'package:hook_it/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Golden rays behind the result; they open out once.
class CelebrationRays extends StatelessWidget {
  /// Creates the rays.
  const CelebrationRays({required this.animate, super.key});

  /// Whether they turn as they open.
  final bool animate;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: animate ? 0 : 1, end: 1),
    duration: animate ? const Duration(milliseconds: 1400) : Duration.zero,
    curve: Curves.easeOutCubic,
    builder: (context, t, _) => CustomPaint(painter: _RaysPainter(t)),
  );
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.t);

  final double t;

  static const _count = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * 0.3);
    final radius = size.longestSide * t;
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x66FFD45A), Color(0x00FFD45A)],
      ).createShader(Rect.fromCircle(center: centre, radius: radius + 1));
    const step = 2 * math.pi / _count;
    for (var i = 0; i < _count; i++) {
      final a = i * step + t * 0.5;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(
            centre.dx + math.cos(a) * radius,
            centre.dy + math.sin(a) * radius,
          )
          ..lineTo(
            centre.dx + math.cos(a + step / 2) * radius,
            centre.dy + math.sin(a + step / 2) * radius,
          )
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.t != t;
}

/// One burst of paper confetti. Leave it out under reduce motion.
class Confetti extends StatefulWidget {
  /// Creates the burst.
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ConfettiPainter(_controller));
}

class _Flake {
  _Flake(math.Random r)
    : side = r.nextBool() ? 0 : 1,
      vx = 0.15 + r.nextDouble() * 0.75,
      vy = -0.7 - r.nextDouble() * 0.75,
      size = 6 + r.nextDouble() * 7,
      spin = (r.nextDouble() - 0.5) * 16,
      color = _colors[r.nextInt(_colors.length)];

  static const List<Color> _colors = [
    HookItColors.gold,
    HookItColors.orange,
    HookItColors.green,
    HookItColors.teal,
    Color(0xFFFF5FA2),
  ];

  final int side;
  final double vx;
  final double vy;
  final double size;
  final double spin;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static final List<_Flake> _flakes = () {
    final random = math.Random(3);
    return [for (var i = 0; i < 90; i++) _Flake(random)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 3.2;
    final fade = (1 - (animation.value - 0.75) / 0.25).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final paint = Paint();
    for (final f in _flakes) {
      // Shot from both sides, slowed by the air, then falling.
      final reach = f.vx * (1 - math.exp(-t * 1.6)) / 1.1;
      final x = f.side == 0 ? reach : 1 - reach;
      final y = 0.72 + f.vy * (1 - math.exp(-t * 1.8)) + 0.16 * t * t;
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(f.spin * t)
        ..scale(1, math.cos(f.spin * t * 0.7))
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: f.size,
            height: f.size * 0.6,
          ),
          paint..color = f.color.withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.animation != animation;
}
