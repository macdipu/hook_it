import 'dart:convert';
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:meta/meta.dart';

/// One packed sprite of a `hook_it_atlas/1` atlas (docs/14-art-pipeline.md,
/// `tool/art/README.md`).
///
/// All values are atlas pixels. The trimmed rectangle [x], [y], [w], [h]
/// sits at [offsetX], [offsetY] inside the untrimmed [sourceW] ×
/// [sourceH] canvas; [pivotX], [pivotY] is the physics centre in that
/// canvas.
@immutable
final class AtlasFrame {
  /// Creates a frame.
  const AtlasFrame({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.offsetX,
    required this.offsetY,
    required this.sourceW,
    required this.sourceH,
    required this.pivotX,
    required this.pivotY,
    this.pass = '',
    this.blend = 'srcOver',
  });

  /// Left edge of the trimmed rectangle in the atlas image.
  final double x;

  /// Top edge of the trimmed rectangle in the atlas image.
  final double y;

  /// Width of the trimmed rectangle.
  final double w;

  /// Height of the trimmed rectangle.
  final double h;

  /// Left edge of the trimmed rectangle in the untrimmed canvas.
  final double offsetX;

  /// Top edge of the trimmed rectangle in the untrimmed canvas.
  final double offsetY;

  /// Width of the untrimmed canvas.
  final double sourceW;

  /// Height of the untrimmed canvas.
  final double sourceH;

  /// Pivot x in the untrimmed canvas.
  final double pivotX;

  /// Pivot y in the untrimmed canvas.
  final double pivotY;

  /// The render pass: `lit`, `albedo`, `shading` or `shadow`.
  final String pass;

  /// The blend mode name: `srcOver` or `hardLight`.
  final String blend;

  /// The rectangle to copy from the atlas image.
  Rect get src => Rect.fromLTWH(x, y, w, h);

  /// Where the trimmed rectangle goes, in metres, relative to the pivot,
  /// for an atlas of [pxPerMetre].
  Rect destRelativeToPivot(double pxPerMetre) => Rect.fromLTWH(
    (offsetX - pivotX) / pxPerMetre,
    (offsetY - pivotY) / pxPerMetre,
    w / pxPerMetre,
    h / pxPerMetre,
  );

  /// The untrimmed sprite width in metres (ADR-0005).
  double widthMetres(double pxPerMetre) => sourceW / pxPerMetre;

  /// The untrimmed sprite height in metres (ADR-0005).
  double heightMetres(double pxPerMetre) => sourceH / pxPerMetre;

  /// The [BlendMode] named by [blend]; unknown names draw normally.
  BlendMode get blendMode =>
      blend == 'hardLight' ? BlendMode.hardLight : BlendMode.srcOver;
}

/// A parsed `hook_it_atlas/1` JSON file: the frames and the image metadata.
@immutable
final class AtlasData {
  /// Creates atlas data.
  const AtlasData({
    required this.tier,
    required this.pxPerMetre,
    required this.image,
    required this.frames,
  });

  /// Parses the atlas JSON in [source].
  ///
  /// Throws a [FormatException] when [source] is not JSON, `meta.format`
  /// is not [kAtlasFormat], or a required field is missing or has the
  /// wrong type.
  factory AtlasData.parse(String source) {
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('Atlas is not JSON: ${e.message}');
    }
    if (root case {
      'frames': final Map<String, Object?> rawFrames,
      'meta': {
        'format': final String format,
        'tier': final String tier,
        'pxPerMetre': final num pxPerMetre,
        'image': final String image,
      },
    }) {
      if (format != kAtlasFormat) {
        throw FormatException('Unsupported atlas format "$format"');
      }
      if (pxPerMetre <= 0) {
        throw FormatException('Bad pxPerMetre $pxPerMetre');
      }
      return AtlasData(
        tier: tier,
        pxPerMetre: pxPerMetre.toDouble(),
        image: image,
        frames: {
          for (final MapEntry(:key, :value) in rawFrames.entries)
            key: _parseFrame(key, value),
        },
      );
    }
    throw const FormatException(
      'Atlas needs "frames" and "meta" {format, tier, pxPerMetre, image}',
    );
  }

  /// The tier name from `meta.tier`.
  final String tier;

  /// Atlas pixels per metre (`meta.pxPerMetre`).
  final double pxPerMetre;

  /// The image file name, next to the JSON (`meta.image`).
  final String image;

  /// The frames by name.
  final Map<String, AtlasFrame> frames;

  static AtlasFrame _parseFrame(String name, Object? raw) {
    if (raw case {
      'x': final num x,
      'y': final num y,
      'w': final num w,
      'h': final num h,
      'offsetX': final num offsetX,
      'offsetY': final num offsetY,
      'sourceW': final num sourceW,
      'sourceH': final num sourceH,
      'pivotX': final num pivotX,
      'pivotY': final num pivotY,
    }) {
      final map = raw as Map<String, Object?>;
      final pass = map['pass'];
      final blend = map['blend'];
      return AtlasFrame(
        x: x.toDouble(),
        y: y.toDouble(),
        w: w.toDouble(),
        h: h.toDouble(),
        offsetX: offsetX.toDouble(),
        offsetY: offsetY.toDouble(),
        sourceW: sourceW.toDouble(),
        sourceH: sourceH.toDouble(),
        pivotX: pivotX.toDouble(),
        pivotY: pivotY.toDouble(),
        pass: pass is String ? pass : '',
        blend: blend is String ? blend : 'srcOver',
      );
    }
    throw FormatException('Atlas frame "$name" is missing a field');
  }
}
