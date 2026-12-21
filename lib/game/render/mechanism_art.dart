import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/render/fx_sprite_frames.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/game/render/slice_art.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The lever's art: a bracket fixed at the pivot, the arm 9-sliced from the
/// pivot to the handle tip and the knob at the tip (docs/08 §3).
///
/// Drawn in the arm body's frame, whose origin is the handle tip and whose
/// +x points from the pivot to the tip. The bracket and knob are turned
/// back by the arm angle so their lighting stays upright. Visual only.
final class LeverArt {
  /// Wraps the three parts.
  LeverArt({required this.base, required this.arm, required this.handle});

  /// The pivot bracket.
  final SpriteArt base;

  /// The arm bar.
  final SliceArt arm;

  /// The handle knob.
  final SpriteArt handle;

  /// The lever art of [atlas], or `null` when [atlas] is `null` or lacks
  /// any of the three frames.
  static LeverArt? resolve(HookItAtlas? atlas) {
    final base = SpriteArt.resolve(atlas, kLeverBaseFrame);
    final handle = SpriteArt.resolve(atlas, kLeverHandleFrame);
    final arm = SliceArt.resolve(
      atlas,
      kLeverArmFrame,
      insets: kLeverArmInsets,
    );
    if (base == null || handle == null || arm == null) return null;
    return LeverArt(base: base, arm: arm, handle: handle);
  }

  /// The arm's rectangle for an arm of [length] metres, in the arm body's
  /// frame: from just behind the pivot to the tip, [kLeverArmThickness]
  /// thick plus its visible top face.
  Rect armRect(double length) {
    final h = arm.slice.naturalSize.height;
    return Rect.fromLTRB(-length - kLeverArmOverhang, -h / 2, 0, h / 2);
  }

  /// Draws the lever with an arm of [length] metres turned [angle] radians
  /// (the arm body's angle, already applied to [canvas]).
  void render(Canvas canvas, {required double length, required double angle}) {
    canvas
      ..save()
      ..translate(-length, 0)
      ..rotate(-angle);
    base.render(canvas);
    canvas.restore();
    arm.render(canvas, armRect(length));
    canvas
      ..save()
      ..rotate(-angle);
    handle.render(canvas);
    canvas.restore();
  }
}

/// The pressure plate's two frames (up, pressed), 9-sliced across the
/// button's width and standing on the bottom edge of its sensor rectangle.
/// Visual only.
final class ButtonArt {
  /// Wraps the [up] and [down] frames.
  ButtonArt(this.up, this.down);

  /// The plate at rest.
  final NineSlice up;

  /// The plate pressed.
  final NineSlice down;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The button art of [atlas], or `null` without both frames.
  static ButtonArt? resolve(HookItAtlas? atlas) {
    final frames = FxSpriteFrames.resolve(atlas, kButtonFrameBase);
    if (frames == null || frames.length < 2) return null;
    NineSlice slice(SpriteArt s) =>
        NineSlice(atlas: s.atlas, frame: s.frame, insets: kButtonInsets);
    return ButtonArt(slice(frames[0]), slice(frames[1]));
  }

  /// Where the plate is drawn for a sensor [rect]: its full width, the
  /// sprite's own height, resting on the rect's bottom edge.
  Rect plateRect(Rect rect, {required bool pressed}) {
    final s = pressed ? down : up;
    final h = s.naturalSize.height;
    return Rect.fromLTRB(rect.left, rect.bottom - h, rect.right, rect.bottom);
  }

  /// Draws the plate for the sensor [rect].
  void render(Canvas canvas, Rect rect, {required bool pressed}) =>
      (pressed ? down : up).render(
        canvas,
        plateRect(rect, pressed: pressed),
        _paint,
      );
}

/// The seesaw: the plank 9-sliced over its rectangle and the fulcrum fixed
/// below the pivot. Visual only.
final class SeesawArt {
  /// Wraps the [plank] and the [pivot] fulcrum.
  SeesawArt(this.plank, this.pivot);

  /// The plank bar.
  final SliceArt plank;

  /// The fulcrum, its apex at the pivot.
  final SpriteArt pivot;

  /// The seesaw art of [atlas], or `null` without both frames.
  static SeesawArt? resolve(HookItAtlas? atlas) {
    final plank = SliceArt.resolve(
      atlas,
      kSeesawPlankFrame,
      insets: kSeesawPlankInsets,
      tile: true,
    );
    final pivot = SpriteArt.resolve(atlas, kSeesawPivotFrame);
    if (plank == null || pivot == null) return null;
    return SeesawArt(plank, pivot);
  }

  /// Draws the seesaw in the plank body's frame: the fulcrum at
  /// [localPivot], turned back by the plank [angle] so it stays upright,
  /// then the plank filling [rect].
  void render(
    Canvas canvas,
    Rect rect, {
    required Offset localPivot,
    required double angle,
  }) {
    canvas
      ..save()
      ..translate(localPivot.dx, localPivot.dy)
      ..rotate(-angle);
    pivot.render(canvas);
    canvas.restore();
    plank.render(canvas, rect);
  }
}

/// The spring pad's compression clip (`_00` rest … last fully compressed).
/// Visual only.
final class SpringArt {
  /// Wraps [frames].
  SpringArt(this.frames);

  /// The clip, rest first.
  final FxSpriteFrames frames;

  /// The spring art of [atlas], or `null` without a `_00` frame.
  static SpringArt? resolve(HookItAtlas? atlas) {
    final frames = FxSpriteFrames.resolve(atlas, kSpringFrameBase);
    return frames == null ? null : SpringArt(frames);
  }

  /// Draws the frame for [secondsSinceFire] (`null`: never fired) at the
  /// body origin.
  void render(Canvas canvas, double? secondsSinceFire) =>
      frames[springFrameIndex(secondsSinceFire, frames.length)].render(canvas);
}

/// The spring clip frame [secondsSinceFire] seconds after the pad fired:
/// fully compressed (the last of [count] frames) at once, easing back to
/// rest (frame 0) over [kSpringBounceSeconds]. `null` or later shows rest.
int springFrameIndex(double? secondsSinceFire, int count) {
  assert(count > 0, 'count must be positive');
  final s = secondsSinceFire;
  if (s == null || s < 0 || s >= kSpringBounceSeconds || count == 1) return 0;
  final t = s / kSpringBounceSeconds;
  return count - 1 - clipFrameIndex(t, count);
}
