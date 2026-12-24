import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

/// The material tile of a solid (docs/14-art-pipeline.md §3: "solids are
/// 9-slice where possible").
///
/// The tile is a 1 m rendered block. Boxes draw it 9-slice: the corners
/// keep their size and the edges and middle repeat about once a metre, so
/// long walls read as courses of planks or blocks instead of one smeared
/// texture. Polygons and circles are clipped to their outline and filled
/// with whole repeated tiles. Visual only.
final class SolidArt {
  /// Wraps [tile], the sprite of [material] in [atlas].
  ///
  /// With [crop], solids thinner than the tile show part of it at its
  /// natural size instead of the whole tile squeezed (factory bricks and
  /// planks).
  SolidArt(
    this.material,
    HookItAtlas atlas,
    AtlasFrame tile, {
    bool crop = false,
  }) : box = NineSlice(
         atlas: atlas,
         frame: tile,
         insets: kSolidTileInsets,
         tile: true,
         crop: crop,
       ),
       fill = NineSlice(
         atlas: atlas,
         frame: tile,
         insets: (left: 0, top: 0, right: 0, bottom: 0),
         tile: true,
         crop: crop,
       );

  /// The solid's material.
  final SolidMaterial material;

  /// The tiled 9-slice used for boxes.
  final NineSlice box;

  /// Whole tiles, repeated, used to fill clipped shapes.
  final NineSlice fill;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;
  final Paint _outline = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kSolidOutlineWidth
    ..color = kSolidOutlineColor;

  /// The atlas frame name of [material], for example
  /// `common_solid_tile_wood`.
  static String frameName(SolidMaterial material) =>
      'common_solid_tile_${material.name}';

  /// The world tile that stands in for [material] when the atlas has a
  /// world [HookItAtlas.theme] with that frame (forest: `wood` → mossy log,
  /// `stone` → grassy earth; [kForestSolidTiles]), or `null`.
  static String? themedFrameName(SolidMaterial material) =>
      kForestSolidTiles[material.name];

  /// The tile of [material]: the world tile from [HookItAtlas.theme] when
  /// it has one ([themedFrameName] in the forest, [kFactorySolidTiles] in
  /// the factory), else the common tile; `null` when
  /// [atlas] is `null` or has neither.
  static SolidArt? resolve(HookItAtlas? atlas, SolidMaterial material) {
    if (atlas == null) return null;
    final themed = themedFrameName(material);
    final theme = atlas.theme;
    final tf = themed == null ? null : theme?.frame(themed);
    if (tf != null) return SolidArt(material, theme!, tf);
    final factory = theme?.frame(kFactorySolidTiles[material.name] ?? '');
    if (factory != null) {
      return SolidArt(material, theme!, factory, crop: true);
    }
    final f = atlas.frame(frameName(material));
    return f == null ? null : SolidArt(material, atlas, f);
  }

  /// Draws a box solid filling [rect] (metres, in the body's frame).
  void renderBox(Canvas canvas, Rect rect) => box.render(canvas, rect, _paint);

  /// Fills [outline] (metres) with repeated tiles and strokes its edge.
  void renderShape(Canvas canvas, Path outline) {
    canvas
      ..save()
      ..clipPath(outline);
    fill.render(canvas, outline.getBounds(), _paint);
    canvas
      ..restore()
      ..drawPath(outline, _outline);
  }
}
