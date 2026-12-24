import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:meta/meta.dart';

/// One piece of a 9-slice axis: a source interval (atlas pixels) drawn into
/// a destination interval (metres).
@immutable
final class SliceSpan {
  /// Creates a span.
  const SliceSpan(this.srcStart, this.srcEnd, this.dstStart, this.dstEnd);

  /// Start of the source interval, in atlas pixels.
  final double srcStart;

  /// End of the source interval, in atlas pixels.
  final double srcEnd;

  /// Start of the destination interval, in metres.
  final double dstStart;

  /// End of the destination interval, in metres.
  final double dstEnd;

  @override
  bool operator ==(Object other) =>
      other is SliceSpan &&
      other.srcStart == srcStart &&
      other.srcEnd == srcEnd &&
      other.dstStart == dstStart &&
      other.dstEnd == dstEnd;

  @override
  int get hashCode => Object.hash(srcStart, srcEnd, dstStart, dstEnd);

  @override
  String toString() => 'SliceSpan($srcStart..$srcEnd -> $dstStart..$dstEnd)';
}

/// Splits one axis of a 9-slice into spans.
///
/// The source runs from [srcStart] to [srcEnd] atlas pixels, with fixed
/// ends of [insetStart] and [insetEnd] metres; [pxPerMetre] converts
/// between the two. The ends keep their metre size in the destination
/// [dstStart]..[dstEnd], unless together they are longer than it: then both
/// shrink in proportion and there is no middle. The middle stretches to
/// fill the rest when [tile] is `false`; when it is `true` the middle is
/// repeated a whole number of times (at least once), each copy stretched a
/// little so they fit exactly. With [crop], a middle shorter than one copy
/// shows only the start of it at its natural size instead of squeezing the
/// whole copy in, so bricks and planks keep their proportions on thin
/// solids.
List<SliceSpan> sliceAxis({
  required double srcStart,
  required double srcEnd,
  required double insetStart,
  required double insetEnd,
  required double dstStart,
  required double dstEnd,
  required double pxPerMetre,
  bool tile = false,
  bool crop = false,
}) {
  final dstLen = dstEnd - dstStart;
  final srcLen = srcEnd - srcStart;
  if (dstLen <= 0 || srcLen <= 0 || pxPerMetre <= 0) return const [];
  // Source insets can never cross each other.
  final srcInStart = (insetStart * pxPerMetre).clamp(0.0, srcLen / 2);
  final srcInEnd = (insetEnd * pxPerMetre).clamp(0.0, srcLen / 2);
  var dInStart = srcInStart / pxPerMetre;
  var dInEnd = srcInEnd / pxPerMetre;
  final ends = dInStart + dInEnd;
  if (ends >= dstLen) {
    final k = ends == 0 ? 0.0 : dstLen / ends;
    dInStart *= k;
    dInEnd *= k;
  }
  final spans = <SliceSpan>[];
  if (dInStart > 0) {
    spans.add(
      SliceSpan(srcStart, srcStart + srcInStart, dstStart, dstStart + dInStart),
    );
  }
  final midSrcStart = srcStart + srcInStart;
  final midSrcEnd = srcEnd - srcInEnd;
  final midDstStart = dstStart + dInStart;
  final midDstEnd = dstEnd - dInEnd;
  final midDst = midDstEnd - midDstStart;
  if (midDst > 1e-9 && midSrcEnd > midSrcStart) {
    final natural = (midSrcEnd - midSrcStart) / pxPerMetre;
    final cropped = tile && crop && midDst < natural;
    final count = tile ? (midDst / natural).round().clamp(1, 1 << 16) : 1;
    final step = midDst / count;
    for (var i = 0; i < count; i++) {
      spans.add(
        SliceSpan(
          midSrcStart,
          cropped ? midSrcStart + midDst * pxPerMetre : midSrcEnd,
          midDstStart + i * step,
          i == count - 1 ? midDstEnd : midDstStart + (i + 1) * step,
        ),
      );
    }
  }
  if (dInEnd > 0) {
    spans.add(SliceSpan(midSrcEnd, srcEnd, dstEnd - dInEnd, dstEnd));
  }
  return spans;
}

/// A 9-slice sprite: one atlas frame whose corners keep their size while
/// its edges and middle stretch or repeat to fill a rectangle.
///
/// The source is the frame's trimmed rectangle less the packer's
/// [kAtlasTrimBorderPx], so the silhouette fills the destination exactly.
/// Visual only.
final class NineSlice {
  /// Creates a 9-slice of [frame] in [atlas] with fixed borders of
  /// [insets] metres; [tile] repeats the middle instead of stretching it.
  NineSlice({
    required this.atlas,
    required this.frame,
    required this.insets,
    this.tile = false,
    this.crop = false,
  });

  /// The atlas the frame comes from.
  final HookItAtlas atlas;

  /// The sprite.
  final AtlasFrame frame;

  /// The fixed borders, in metres of the sprite.
  final SliceInsetsMetres insets;

  /// Whether the edges and middle repeat (`true`) or stretch.
  final bool tile;

  /// Whether a repeated middle shorter than one copy is cut short instead
  /// of squeezed ([sliceAxis]).
  final bool crop;

  /// The source rectangle in the atlas: the trimmed frame less its
  /// transparent border.
  Rect get source => frame.src.deflate(kAtlasTrimBorderPx);

  /// The silhouette's natural size in metres.
  Size get naturalSize =>
      Size(source.width / atlas.pxPerMetre, source.height / atlas.pxPerMetre);

  /// The source → destination rectangle pairs that fill [dest].
  List<(Rect, Rect)> pieces(Rect dest) {
    final src = source;
    final ppm = atlas.pxPerMetre;
    final xs = sliceAxis(
      srcStart: src.left,
      srcEnd: src.right,
      insetStart: insets.left,
      insetEnd: insets.right,
      dstStart: dest.left,
      dstEnd: dest.right,
      pxPerMetre: ppm,
      tile: tile,
      crop: crop,
    );
    final ys = sliceAxis(
      srcStart: src.top,
      srcEnd: src.bottom,
      insetStart: insets.top,
      insetEnd: insets.bottom,
      dstStart: dest.top,
      dstEnd: dest.bottom,
      pxPerMetre: ppm,
      tile: tile,
      crop: crop,
    );
    return [
      for (final y in ys)
        for (final x in xs)
          (
            Rect.fromLTRB(x.srcStart, y.srcStart, x.srcEnd, y.srcEnd),
            Rect.fromLTRB(x.dstStart, y.dstStart, x.dstEnd, y.dstEnd),
          ),
    ];
  }

  /// Draws the sprite filling [dest] (metres) with [paint].
  void render(Canvas canvas, Rect dest, Paint paint) {
    for (final (src, dst) in pieces(dest)) {
      canvas.drawImageRect(atlas.image, src, dst, paint);
    }
  }
}
