import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';
import 'package:hook_it/game/fx/timed_effect.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The pop of a collected gear: the cog swells and shrinks away
/// ([gearPopScale]) while it fades ([gearPopOpacity]) and sparkles fly
/// out ([gearSparkles]), over [kGearPopSeconds]; then the component
/// removes itself.
///
/// It is a stand-in drawn after the gear itself is gone: the gear's body
/// and component are removed on the tick it is collected, exactly as
/// before, so the pop never changes the simulation. With [reduceMotion]
/// the cog only fades: no swell, no sparkles.
class GearPopEffect extends TimedEffect {
  /// Creates a pop at [position] (metres) drawing [art] (or the
  /// placeholder circle in [placeholderColor]) turned [spin] radians.
  GearPopEffect({
    required Vector2 position,
    required this.art,
    required this.spin,
    this.placeholderColor = const Color(0xFFE8C547),
    this.reduceMotion = false,
  }) : super(duration: kGearPopSeconds, position: position.clone());

  /// The cog sprite, or `null` to draw the placeholder circle.
  final SpriteArt? art;

  /// The cog's cosmetic spin when it was collected, in radians.
  final double spin;

  /// Colour of the placeholder circle.
  final Color placeholderColor;

  /// Whether to skip the swell and the sparkles.
  final bool reduceMotion;

  final Paint _layer = Paint();
  final Paint _fill = Paint();
  final Paint _sparkle = Paint()..color = kGearSparkleColor;

  @override
  void render(Canvas canvas) {
    final t = progress;
    final scale = gearPopScale(t, reduceMotion: reduceMotion);
    final opacity = gearPopOpacity(t);
    if (scale > 0 && opacity > 0) {
      final a = art;
      // Half the diagonal covers the sprite at any spin.
      final half = a == null ? kGearRadius : a.worldSize.length / 2;
      final r = half * kGearPopPeakScale;
      _layer.color = Color.fromRGBO(0, 0, 0, opacity);
      canvas
        ..saveLayer(Rect.fromCircle(center: Offset.zero, radius: r), _layer)
        ..scale(scale);
      if (a != null) {
        a.render(canvas, angle: spin);
      } else {
        _fill.color = placeholderColor;
        canvas.drawCircle(Offset.zero, kGearRadius, _fill);
      }
      canvas.restore();
    }
    if (reduceMotion) return;
    for (final s in gearSparkles(t, turn: spin)) {
      if (s.radius <= 0) continue;
      canvas.drawCircle(Offset(s.dx, s.dy), s.radius, _sparkle);
    }
  }
}
