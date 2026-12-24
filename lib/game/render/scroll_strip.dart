import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

/// One piece of a scrolled strip: `length` metres of the strip starting at
/// `src` (metres into the 1 m strip) drawn from `dst` (metres along the
/// run).
typedef ScrollPiece = ({double src, double dst, double length});

/// Length of a periodic strip sprite, in metres.
const double kScrollStripLength = 1;

/// Cuts a run of [length] metres into pieces of an endless 1 m strip that
/// has moved [phase] metres towards the end of the run (negative: back).
///
/// The point `x` of the run shows the strip at `(x - phase) mod 1`. The
/// pieces are in order and meet exactly.
List<ScrollPiece> scrollPieces(double length, double phase) {
  if (length <= 0) return const [];
  final pieces = <ScrollPiece>[];
  // Dart's % is never negative for a positive divisor.
  var src = -phase % kScrollStripLength;
  if (kScrollStripLength - src < 1e-9) src = 0;
  var dst = 0.0;
  while (length - dst > 1e-9) {
    final room = kScrollStripLength - src;
    final len = room < length - dst ? room : length - dst;
    pieces.add((src: src, dst: dst, length: len));
    dst += len;
    src = 0;
  }
  return pieces;
}

/// A strip sprite, exactly 1 m long and periodic, laid along a straight run
/// and scrolled: conveyor belts and pulley cables. Visual only.
final class ScrollStrip {
  /// Wraps [frame] of [atlas], whose pivot is the middle of the strip.
  ScrollStrip(this.atlas, this.frame);

  /// The atlas the frame comes from.
  final HookItAtlas atlas;

  /// The strip.
  final AtlasFrame frame;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The strip [name] in [atlas] or its world [HookItAtlas.theme], or
  /// `null` when neither has it.
  static ScrollStrip? resolve(HookItAtlas? atlas, String name) {
    final owner = atlas?.owner(name);
    final f = owner?.frame(name);
    return f == null ? null : ScrollStrip(owner!, f);
  }

  /// The strip's pixels: 1 m about the pivot along x, the trimmed height.
  Rect get source {
    final half = kScrollStripLength * atlas.pxPerMetre / 2;
    final cx = frame.x + frame.pivotX - frame.offsetX;
    final trimmed = frame.src.deflate(kAtlasTrimBorderPx);
    return Rect.fromLTRB(cx - half, trimmed.top, cx + half, trimmed.bottom);
  }

  /// Draws the strip along +x over [rect], moved [phase] metres to the
  /// right. [stretch] scales the strip along x (1 = as rendered); [phase]
  /// is in metres of [rect] either way.
  void render(Canvas canvas, Rect rect, double phase, {double stretch = 1}) {
    final src = source;
    final ppm = atlas.pxPerMetre;
    final pieces = scrollPieces(rect.width / stretch, phase / stretch);
    for (final (i, p) in pieces.indexed) {
      // Each piece reaches a little under the next, so no hairline shows.
      final lap = i == pieces.length - 1 ? 0.0 : kScrollStripOverlap;
      canvas.drawImageRect(
        atlas.image,
        Rect.fromLTRB(
          src.left + p.src * ppm,
          src.top,
          src.left + (p.src + p.length) * ppm,
          src.bottom,
        ),
        Rect.fromLTWH(
          rect.left + p.dst * stretch,
          rect.top,
          p.length * stretch + lap,
          rect.height,
        ),
        _paint,
      );
    }
  }

  /// Draws the strip [width] metres thick from [from] to [to], moved
  /// [phase] metres towards [to].
  void renderAlong(
    Canvas canvas,
    Offset from,
    Offset to, {
    required double width,
    double phase = 0,
  }) {
    final d = to - from;
    if (d.distance == 0) return;
    canvas
      ..save()
      ..translate(from.dx, from.dy)
      ..rotate(d.direction);
    render(canvas, Rect.fromLTWH(0, -width / 2, d.distance, width), phase);
    canvas.restore();
  }
}
