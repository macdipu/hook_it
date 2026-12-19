import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';
import 'package:hook_it/game/fx/timed_effect.dart';
import 'package:hook_it/game/render/fx_sprite_frames.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

/// The steam puff at the launcher muzzle when the hook fires
/// (docs/08-art-and-audio.md §3: "steam puff").
///
/// The puff swells, drifts out along the barrel and rises ([puffFrame])
/// over [kSteamPuffSeconds], then the component removes itself. Its local
/// +x is the barrel direction. Visual only.
///
/// It draws the rendered steam clip ([kSteamPuffFrameBase], modelled at
/// the end size [kSteamPuffEndRadius]) when the game's atlas has it: the
/// frame comes from the effect's progress ([clipFrameIndex]), the sprite
/// is scaled with the puff radius and faded with its opacity. Without
/// the frames it falls back to three code-drawn soft blobs ([blobs]).
class SteamPuffEffect extends TimedEffect {
  /// Creates a puff at [muzzle] (metres) facing [barrelAngle] radians
  /// (clockwise from +x).
  ///
  /// The steam frames come from the game's atlas once mounted, unless
  /// [frames] is given.
  SteamPuffEffect({
    required Vector2 muzzle,
    required double barrelAngle,
    FxSpriteFrames? frames,
  }) : _frames = frames,
       _settled = frames != null,
       super(
         duration: kSteamPuffSeconds,
         position: muzzle.clone(),
         angle: barrelAngle,
       );

  /// Blob offsets of the fallback (along the barrel as a share of the
  /// drift, sideways as a share of the radius) and sizes (share of the
  /// radius). Fixed, so the puff looks the same every time.
  static const List<(double, double, double)> blobs = [
    (0.2, 0, 0.8),
    (0.6, -0.35, 1),
    (1, 0.3, 0.7),
  ];

  FxSpriteFrames? _frames;
  bool _settled;

  /// The steam frames drawn, or `null` while none were found (the
  /// fallback blobs are drawn then).
  FxSpriteFrames? get frames => _frames;

  final Paint _paint = Paint();
  final Paint _sprite = Paint()..filterQuality = FilterQuality.low;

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

  /// Looks up the frames once the game's atlas has settled.
  void _settle() {
    if (_settled) return;
    final Object? g = findGame();
    if (g is AtlasProvider) {
      if (g.atlasPending) return;
      _frames = FxSpriteFrames.resolve(g.atlas, kSteamPuffFrameBase);
    }
    _settled = true;
  }

  @override
  void render(Canvas canvas) {
    final f = puffFrame(progress);
    if (f.opacity <= 0) return;
    // World up (0, -rise) seen in the turned local frame.
    final up = Offset(-f.rise * math.sin(angle), -f.rise * math.cos(angle));
    final clip = _frames;
    if (clip != null) {
      final art = clip[clipFrameIndex(progress, clip.length)];
      _sprite.color = Color.fromRGBO(255, 255, 255, f.opacity);
      canvas
        ..save()
        ..translate(up.dx, up.dy)
        ..scale(f.radius / kSteamPuffEndRadius);
      // Keep the lit top of the steam up when the barrel points left.
      if (math.cos(angle) < 0) canvas.scale(1, -1);
      art.atlas.drawFrame(canvas, art.frame, _sprite);
      canvas.restore();
      return;
    }
    _paint.color = kSteamPuffColor.withValues(
      alpha: kSteamPuffColor.a * f.opacity,
    );
    for (final (along, side, size) in blobs) {
      canvas.drawCircle(
        Offset(f.drift * along, side * f.radius) + up,
        f.radius * size,
        _paint,
      );
    }
  }
}
