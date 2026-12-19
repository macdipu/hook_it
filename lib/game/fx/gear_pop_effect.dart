import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';
import 'package:hook_it/game/fx/timed_effect.dart';
import 'package:hook_it/game/render/fx_sprite_frames.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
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
///
/// The sparkles draw the rendered star frames ([kGearSparkleFrameBase])
/// when the game's atlas has them, twinkling between frames
/// ([twinkleFrameIndex]) and scaled down as they fly out; without them
/// they fall back to code-drawn dots.
class GearPopEffect extends TimedEffect {
  /// Creates a pop at [position] (metres) drawing [art] (or the
  /// placeholder circle in [placeholderColor]) turned [spin] radians.
  GearPopEffect({
    required Vector2 position,
    required this.art,
    required this.spin,
    this.placeholderColor = const Color(0xFFE8C547),
    this.reduceMotion = false,
    FxSpriteFrames? sparkleFrames,
  }) : _sparkleFrames = sparkleFrames,
       _settled = sparkleFrames != null,
       super(duration: kGearPopSeconds, position: position.clone());

  /// The cog sprite, or `null` to draw the placeholder circle.
  final SpriteArt? art;

  /// The cog's cosmetic spin when it was collected, in radians.
  final double spin;

  /// Colour of the placeholder circle.
  final Color placeholderColor;

  /// Whether to skip the swell and the sparkles.
  final bool reduceMotion;

  FxSpriteFrames? _sparkleFrames;
  bool _settled;

  /// The sparkle frames drawn, or `null` while none were found (dots are
  /// drawn then). Unless given to the constructor, they come from the
  /// game's atlas once mounted.
  FxSpriteFrames? get sparkleFrames => _sparkleFrames;

  final Paint _layer = Paint();
  final Paint _fill = Paint();
  final Paint _sparkle = Paint()..color = kGearSparkleColor;
  final Paint _sparkleSprite = Paint()..filterQuality = FilterQuality.low;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _settle();
  }

  @override
  void update(double dt) {
    _settle();
    super.update(dt);
  }

  /// Looks up the sparkle frames once the game's atlas has settled.
  void _settle() {
    if (_settled) return;
    final Object? g = findGame();
    if (g is AtlasProvider) {
      if (g.atlasPending) return;
      _sparkleFrames = FxSpriteFrames.resolve(g.atlas, kGearSparkleFrameBase);
    }
    _settled = true;
  }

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
    final stars = _sparkleFrames;
    final sparkles = gearSparkles(t, turn: spin);
    for (var i = 0; i < sparkles.length; i++) {
      final s = sparkles[i];
      if (s.radius <= 0) continue;
      if (stars == null) {
        canvas.drawCircle(Offset(s.dx, s.dy), s.radius, _sparkle);
        continue;
      }
      final star =
          stars[twinkleFrameIndex(
            t,
            i,
            stars.length,
            steps: kGearSparkleTwinkleSteps,
          )];
      canvas
        ..save()
        ..translate(s.dx, s.dy)
        ..scale(s.radius / kGearSparkleRadius);
      star.atlas.drawFrame(canvas, star.frame, _sparkleSprite);
      canvas.restore();
    }
  }
}
