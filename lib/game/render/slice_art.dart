import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';

/// A bar-shaped 9-slice sprite (gate panel, platform, seesaw plank, lever
/// arm) drawn over a rectangle of any length (docs/14-art-pipeline.md §3).
///
/// The sprite is rendered along one axis: [vertical] for the gate,
/// horizontal for the rest. When the rectangle runs the other way the
/// sprite is turned a quarter turn so its ends stay at the rectangle's
/// ends. Visual only.
final class SliceArt {
  /// Wraps [slice], whose long axis is vertical when [vertical].
  SliceArt(this.slice, {this.vertical = false});

  /// The sprite and its fixed borders.
  final NineSlice slice;

  /// Whether the sprite was rendered standing up.
  final bool vertical;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The bar [frame] of [atlas] with [insets], or `null` when [atlas] is
  /// `null` or has no such frame.
  static SliceArt? resolve(
    HookItAtlas? atlas,
    String frame, {
    required SliceInsetsMetres insets,
    bool vertical = false,
    bool tile = false,
  }) {
    final f = atlas?.frame(frame);
    if (f == null) return null;
    return SliceArt(
      NineSlice(atlas: atlas!, frame: f, insets: insets, tile: tile),
      vertical: vertical,
    );
  }

  /// Whether drawing into [rect] turns the sprite a quarter turn.
  bool turnsFor(Rect rect) => vertical != (rect.height > rect.width);

  /// Draws the bar filling [rect] (metres, in the body's frame).
  void render(Canvas canvas, Rect rect) {
    if (!turnsFor(rect)) {
      slice.render(canvas, rect, _paint);
      return;
    }
    final c = rect.center;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(-math.pi / 2);
    slice.render(
      canvas,
      Rect.fromCenter(
        center: Offset.zero,
        width: rect.height,
        height: rect.width,
      ),
      _paint,
    );
    canvas.restore();
  }
}
