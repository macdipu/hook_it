import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

/// The sprite of a target kind, drawn 9-slice over the target rectangle
/// (docs/05-level-format-spec.md §3.4, docs/08-art-and-audio.md §3).
///
/// [render] fills exactly the rectangle it is given, so drawn at the
/// target's own rect the art never covers what is drawn above it (the
/// accepts markers). Visual only.
final class TargetArt {
  /// Wraps the 9-slice [slice] of [kind].
  TargetArt(this.kind, this.slice);

  /// The target kind.
  final TargetKind kind;

  /// The sprite and its fixed borders.
  final NineSlice slice;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The atlas frame name of [kind], for example `common_target_basket`.
  static String frameName(TargetKind kind) => 'common_target_${kind.name}';

  /// The 9-slice borders of [kind], in metres.
  static SliceInsetsMetres insetsFor(TargetKind kind) => switch (kind) {
    TargetKind.basket => kTargetBasketInsets,
    TargetKind.pad => kTargetPadInsets,
    TargetKind.pipe => kTargetPipeInsets,
  };

  /// The art of [kind] in [atlas], or `null` when [atlas] is `null` or has
  /// no frame for it.
  static TargetArt? resolve(HookItAtlas? atlas, TargetKind kind) {
    final f = atlas?.frame(frameName(kind));
    if (f == null) return null;
    return TargetArt(
      kind,
      NineSlice(atlas: atlas!, frame: f, insets: insetsFor(kind)),
    );
  }

  /// Draws the target filling [rect] (metres, in the target's frame).
  void render(Canvas canvas, Rect rect) => slice.render(canvas, rect, _paint);
}
