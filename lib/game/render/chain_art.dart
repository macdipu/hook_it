import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:meta/meta.dart';

/// One straight piece of a chain solid's drawn strip.
@immutable
final class ChainStrip {
  /// Creates a strip centred on [centre] (metres), [length] metres long,
  /// turned [angle] radians clockwise from +x.
  const ChainStrip(this.centre, this.length, this.angle);

  /// The middle of the segment, in metres.
  final Offset centre;

  /// The segment length, in metres.
  final double length;

  /// The segment direction, in radians clockwise from +x.
  final double angle;

  @override
  bool operator ==(Object other) =>
      other is ChainStrip &&
      other.centre == centre &&
      other.length == length &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(centre, length, angle);

  @override
  String toString() => 'ChainStrip($centre, $length, $angle)';
}

/// The strips of a chain through [points] (metres): one per pair of
/// neighbouring points, skipping pairs that coincide.
List<ChainStrip> chainStrips(List<Offset> points) => [
  for (var i = 1; i < points.length; i++)
    if ((points[i] - points[i - 1]).distance > 1e-9)
      ChainStrip(
        (points[i - 1] + points[i]) / 2,
        (points[i] - points[i - 1]).distance,
        math.atan2(
          points[i].dy - points[i - 1].dy,
          points[i].dx - points[i - 1].dx,
        ),
      ),
];

/// Draws a chain solid with its material tile (docs/14-art-pipeline.md
/// §3): a [width]-metre strip along every segment, the tile 9-slice
/// repeating along its length, with round caps of the same material at
/// every point so bends have no gaps. Visual only.
void renderChainArt(
  Canvas canvas,
  SolidArt art,
  List<Offset> points, {
  double width = kChainSolidWidth,
}) {
  final strips = chainStrips(points);
  if (strips.isEmpty) return;
  for (final p in points) {
    art.renderShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: p, radius: width / 2)),
    );
  }
  for (final s in strips) {
    canvas
      ..save()
      ..translate(s.centre.dx, s.centre.dy)
      ..rotate(s.angle);
    art.renderBox(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: s.length, height: width),
    );
    canvas.restore();
  }
}
