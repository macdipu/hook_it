import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

/// One static atlas sprite drawn about its pivot: a scene prop such as the
/// anchor ring or the gear collectible (docs/14-art-pipeline.md §3).
///
/// Visual only: it draws at a pose the caller passes in.
final class SpriteArt {
  /// Wraps [frame] of [atlas].
  SpriteArt(this.atlas, this.frame);

  /// The atlas the frame comes from.
  final HookItAtlas atlas;

  /// The sprite.
  final AtlasFrame frame;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The sprite [name] in [atlas], or `null` when [atlas] is `null` or has
  /// no such frame.
  static SpriteArt? resolve(HookItAtlas? atlas, String name) {
    final f = atlas?.frame(name);
    return f == null ? null : SpriteArt(atlas!, f);
  }

  /// The untrimmed sprite size in metres (ADR-0005).
  Vector2 get worldSize => Vector2(
    frame.widthMetres(atlas.pxPerMetre),
    frame.heightMetres(atlas.pxPerMetre),
  );

  /// Draws the sprite with its pivot at the canvas origin, turned [angle]
  /// radians clockwise, mirrored top to bottom first when [flipY] is
  /// `true`.
  void render(Canvas canvas, {double angle = 0, bool flipY = false}) {
    if (angle == 0 && !flipY) {
      atlas.drawFrame(canvas, frame, _paint);
      return;
    }
    canvas
      ..save()
      ..rotate(angle);
    if (flipY) canvas.scale(1, -1);
    atlas.drawFrame(canvas, frame, _paint);
    canvas.restore();
  }
}
