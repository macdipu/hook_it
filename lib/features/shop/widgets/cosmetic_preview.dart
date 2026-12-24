import 'dart:math' as math;

import 'package:flame/extensions.dart' show Vector2;
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/game/fx/delivery_effect.dart';
import 'package:material_ui/material_ui.dart';

/// A picture of a shop item.
class CosmeticPreview extends StatelessWidget {
  /// Creates the picture of [item].
  const CosmeticPreview(this.item, {super.key});

  /// The item.
  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final tint = item.colors.firstOrNull;
    return ExcludeSemantics(
      child: switch (item.slot) {
        CosmeticSlot.hook => _Model('hook', tint: tint),
        CosmeticSlot.launcher => _Model('launcher_turret', tint: tint),
        CosmeticSlot.outfit => _Model(item.isFree ? 'hookie' : item.id),
        CosmeticSlot.rope => CustomPaint(
          painter: _RopePainter(item.colors),
          child: const SizedBox.expand(),
        ),
        CosmeticSlot.deliveryEffect => CustomPaint(
          painter: _EffectPainter(item.id),
          child: const SizedBox.expand(),
        ),
      },
    );
  }
}

class _Model extends StatelessWidget {
  const _Model(this.name, {this.tint});

  final String name;
  final Color? tint;

  /// The icons keep a wide margin; this crops most of it.
  static const _zoom = 1.35;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Transform.scale(
      scale: _zoom,
      child: Image.asset(
        UiArt.icon(name),
        color: tint,
        colorBlendMode: tint == null ? null : BlendMode.modulate,
      ),
    ),
  );
}

/// A length of twisted rope.
class _RopePainter extends CustomPainter {
  const _RopePainter(this.colors);

  final List<Color> colors;

  static const _links = 18;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double t) => Offset(
      size.width * (0.12 + 0.76 * t),
      size.height * (0.5 + 0.2 * math.sin(t * 2 * math.pi)),
    );
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.shortestSide * 0.13;
    canvas.drawLine(at(0), at(0), paint..color = colors.first);
    for (var i = 0; i < _links; i++) {
      canvas.drawLine(
        at(i / _links),
        at((i + 0.8) / _links),
        paint..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_RopePainter old) => old.colors != colors;
}

/// The real effect, stopped halfway.
class _EffectPainter extends CustomPainter {
  const _EffectPainter(this.id);

  final String id;

  /// Metres across the picture.
  static const _view = 4.6;
  static const _moment = 0.24;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height * 0.72)
      ..scale(size.shortestSide / _view);
    for (final burst in deliveryEffect(id, Vector2.zero())) {
      burst.update(burst.delay + _moment);
      canvas
        ..save()
        ..translate(burst.position.x, burst.position.y);
      burst.render(canvas);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_EffectPainter old) => old.id != id;
}
