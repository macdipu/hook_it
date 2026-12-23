import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';

/// The falling platform's art (WP AH; the `fallingPlatform` contract in
/// progress/TASKS.md): weathered planks on a bark beam with rope-lashed
/// ends, 9-sliced over the platform's rectangle (ends fixed by
/// [kFallingPlatformInsets], deck repeated).
///
/// Two looks: intact, and cracked (planks sunk and turned, split beam) for
/// the time between a payload's first touch and the fall. Drawn in the
/// platform body's frame (origin at its centre, already turned by its
/// angle). Visual only.
final class FallingPlatformArt {
  /// Wraps the [intact] and [cracked] slices.
  FallingPlatformArt({required this.intact, required this.cracked});

  /// The deck as placed.
  final NineSlice intact;

  /// The deck about to give way.
  final NineSlice cracked;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The atlas frame name of look [index] (0 intact, 1 cracked).
  static String frameName(int index) =>
      '${kFallingPlatformFrameBase}_${index.toString().padLeft(2, '0')}';

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// either frame is missing (the component keeps its placeholder).
  static FallingPlatformArt? resolve(HookItAtlas? atlas) {
    NineSlice? slice(int index) {
      final name = frameName(index);
      final owner = atlas?.owner(name);
      final f = owner?.frame(name);
      if (f == null) return null;
      return NineSlice(
        atlas: owner!,
        frame: f,
        insets: kFallingPlatformInsets,
        tile: true,
      );
    }

    final intact = slice(0);
    final cracked = slice(1);
    if (intact == null || cracked == null) return null;
    return FallingPlatformArt(intact: intact, cracked: cracked);
  }

  /// The rectangle a platform of [size] metres fills, centred on the body.
  static Rect rectFor(Size size) => Rect.fromCenter(
    center: Offset.zero,
    width: size.width,
    height: size.height,
  );

  /// Draws a platform of [size] metres centred on the canvas origin;
  /// [cracked] shows it about to fall.
  void render(Canvas canvas, Size size, {bool cracked = false}) =>
      (cracked ? this.cracked : intact).render(canvas, rectFor(size), _paint);
}
