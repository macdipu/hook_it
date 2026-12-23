import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The tip of a branch of [length] metres rooted at [root] and pointing
/// [angle] radians (clockwise on screen, the physics convention).
Offset branchTip(Offset root, double length, double angle) =>
    root + Offset(math.cos(angle), math.sin(angle)) * length;

/// The length of the circular arc from a chord of [chord] metres that
/// turns through [bend] radians (the chord itself when [bend] is 0).
double branchArcLength(double chord, double bend) {
  final half = bend.abs() / 2;
  if (half < 1e-6) return chord;
  return chord * half / math.sin(half);
}

/// [segments] + 1 points along the arc from [root] to [tip] that turns
/// through [bend] radians, evenly spaced by arc length.
///
/// The arc leaves the root at the chord direction less half the bend and
/// reaches the tip at the chord direction plus half the bend, so a branch
/// pulled clockwise by `bend` (from its rest angle) droops like a loaded
/// limb: nearly at rest by the root, most bent by the tip. The first point
/// is [root] and the last is [tip].
List<Offset> branchArcPoints(
  Offset root,
  Offset tip,
  double bend, {
  int segments = kBranchArcSegments,
}) {
  final n = math.max(1, segments);
  final chord = tip - root;
  if (bend.abs() < 1e-6 || chord.distance == 0) {
    return [for (var i = 0; i <= n; i++) Offset.lerp(root, tip, i / n)!];
  }
  final a0 = chord.direction - bend / 2;
  // Radius of the arc with this chord and turn (signed with the bend).
  final r = chord.distance / (2 * math.sin(bend / 2));
  return [
    for (var i = 0; i <= n; i++)
      if (i == n)
        tip
      else
        root +
            Offset(
                  math.sin(a0 + bend * i / n) - math.sin(a0),
                  math.cos(a0) - math.cos(a0 + bend * i / n),
                ) *
                r,
  ];
}

/// The branch's art (WP AH; the `branch` contract in progress/TASKS.md): a
/// bark knot at the root, the limb stretched from the root to the tip and
/// bent along an arc, and a leafy cluster at the tip.
///
/// The limb keeps its thick root end and thin tip end
/// ([kBranchLimbEndInset]) and stretches the bark between them; on a bend
/// it is drawn as [kBranchArcSegments] short pieces. When the branch
/// points left the limb and leaves are mirrored top to bottom, so their
/// lit side stays up. Visual only: it draws whatever pose it is given.
final class BranchArt {
  /// Wraps the three parts.
  BranchArt({required this.limb, required this.root, required this.tip});

  /// The limb sprite (thick end at its left).
  final NineSlice limb;

  /// The knot over the root.
  final SpriteArt root;

  /// The leaves at the tip.
  final SpriteArt tip;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// any of the three frames is missing (the component keeps its
  /// placeholder).
  static BranchArt? resolve(HookItAtlas? atlas) {
    AtlasFrame? frame(String name) => atlas?.owner(name)?.frame(name);
    final limb = frame(kBranchLimbFrame);
    final root = frame(kBranchRootFrame);
    final tip = frame(kBranchTipFrame);
    if (limb == null || root == null || tip == null) return null;
    return BranchArt(
      limb: NineSlice(
        atlas: atlas!.owner(kBranchLimbFrame)!,
        frame: limb,
        insets: (
          left: kBranchLimbEndInset,
          top: 0,
          right: kBranchLimbEndInset,
          bottom: 0,
        ),
      ),
      root: SpriteArt(atlas.owner(kBranchRootFrame)!, root),
      tip: SpriteArt(atlas.owner(kBranchTipFrame)!, tip),
    );
  }

  /// The limb's drawn thickness in metres (its sprite's natural height).
  double get thickness => limb.naturalSize.height;

  /// The source x (atlas pixels) of the limb at arc length [s] of [arc]
  /// metres: the ends keep their size, the middle stretches.
  double sourceXAt(double s, double arc) {
    final src = limb.source;
    final spans = sliceAxis(
      srcStart: src.left,
      srcEnd: src.right,
      insetStart: kBranchLimbEndInset,
      insetEnd: kBranchLimbEndInset,
      dstStart: 0,
      dstEnd: arc,
      pxPerMetre: limb.atlas.pxPerMetre,
    );
    for (final span in spans) {
      if (s <= span.dstEnd || identical(span, spans.last)) {
        final len = span.dstEnd - span.dstStart;
        final t = len <= 0 ? 0.0 : ((s - span.dstStart) / len).clamp(0.0, 1.0);
        return span.srcStart + (span.srcEnd - span.srcStart) * t;
      }
    }
    return src.left;
  }

  /// Draws the branch from [root] to [tip] (metres, in the caller's frame),
  /// bent by [bend] radians: the current angle less the rest angle.
  ///
  /// In a branch body's own frame (origin at the root, +x along the limb)
  /// that is `root: Offset.zero, tip: Offset(length, 0)`.
  void render(
    Canvas canvas, {
    required Offset root,
    required Offset tip,
    double bend = 0,
  }) {
    final chord = tip - root;
    final flip = math.cos(chord.direction) < 0;
    final points = branchArcPoints(root, tip, bend);
    final arc = branchArcLength(chord.distance, bend);
    final n = points.length - 1;
    final src = limb.source;
    final h = thickness;
    for (var i = 0; i < n; i++) {
      final a = points[i];
      final b = points[i + 1];
      final d = b - a;
      if (d.distance == 0) continue;
      final x0 = sourceXAt(arc * i / n, arc);
      final x1 = sourceXAt(arc * (i + 1) / n, arc);
      final mid = (a + b) / 2;
      canvas
        ..save()
        ..translate(mid.dx, mid.dy)
        ..rotate(d.direction);
      if (flip) canvas.scale(1, -1);
      canvas
        ..drawImageRect(
          limb.atlas.image,
          Rect.fromLTRB(x0, src.top, x1, src.bottom),
          Rect.fromCenter(
            center: Offset.zero,
            width: d.distance + kBranchSegmentOverlap,
            height: h,
          ),
          _paint,
        )
        ..restore();
    }
    canvas
      ..save()
      ..translate(root.dx, root.dy);
    this.root.render(canvas);
    canvas
      ..restore()
      ..save()
      ..translate(tip.dx, tip.dy);
    this.tip.render(
      canvas,
      angle: chord.distance == 0 ? 0 : chord.direction + bend / 2,
      flipY: flip,
    );
    canvas.restore();
  }
}
