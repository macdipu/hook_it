import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The numbered frames of a feedback-effect clip in the atlas, such as the
/// steam puff (`common_fx_steam_puff_00` … `_05`) or the gear sparkle
/// (`common_fx_sparkle_00`, `_01`); see `tool/art/README.md`.
///
/// Visual only. Effects that find no frames draw their code-drawn
/// fallback instead.
final class FxSpriteFrames {
  /// Wraps [frames], in clip order; there must be at least one.
  FxSpriteFrames(List<SpriteArt> frames)
    : assert(frames.isNotEmpty, 'an effect clip needs a frame'),
      frames = List.unmodifiable(frames);

  /// The most frames [resolve] looks for (two-digit frame numbers).
  static const int maxFrames = 100;

  /// The frames, in clip order.
  final List<SpriteArt> frames;

  /// How many frames the clip has.
  int get length => frames.length;

  /// Frame [index] of the clip; [index] must be in `0..length - 1`.
  SpriteArt operator [](int index) => frames[index];

  /// The atlas name of frame [index] of the clip [base]:
  /// `<base>_<index, two digits>`.
  static String frameName(String base, int index) =>
      '${base}_${index.toString().padLeft(2, '0')}';

  /// The frames `<base>_00`, `<base>_01`, … of [atlas], up to the first
  /// missing number; `null` when [atlas] is `null` or has no `<base>_00`.
  static FxSpriteFrames? resolve(HookItAtlas? atlas, String base) {
    if (atlas == null) return null;
    final found = <SpriteArt>[];
    for (var i = 0; i < maxFrames; i++) {
      final art = SpriteArt.resolve(atlas, frameName(base, i));
      if (art == null) break;
      found.add(art);
    }
    return found.isEmpty ? null : FxSpriteFrames(found);
  }
}

/// The frame of a [count]-frame clip shown at normalised time [t] (0..1,
/// clamped) when the clip plays once over the effect: each frame gets an
/// equal share of the time, and `t = 1` shows the last frame.
int clipFrameIndex(double t, int count) {
  assert(count > 0, 'count must be positive');
  final i = (t.clamp(0.0, 1.0) * count).floor();
  return i < count ? i : count - 1;
}

/// The frame of a [count]-frame twinkle shown by sparkle number [sparkle]
/// at normalised time [t] (0..1, clamped), when the frames change [steps]
/// times over the effect.
///
/// Neighbouring sparkles start one frame apart, so they never all twinkle
/// together. Deterministic: no randomness.
int twinkleFrameIndex(double t, int sparkle, int count, {required int steps}) {
  assert(count > 0 && steps > 0, 'count and steps must be positive');
  final step = clipFrameIndex(t, steps);
  return (step + sparkle) % count;
}
