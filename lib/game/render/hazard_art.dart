import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The spike strip: a 1 m seamless tile repeated along the spikes box
/// (docs/08 §4). Visual only.
///
/// Wide boxes point their spikes up (−y in the body's frame); tall boxes
/// (wall spikes) point them left (−x).
final class SpikesArt {
  /// Wraps the tile [frame] of [atlas].
  ///
  /// [filter] recolours the metal, for worlds where plain steel would not
  /// stand out from the background.
  SpikesArt(this.atlas, this.frame, {ColorFilter? filter})
    : _paint = Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = filter;

  /// The atlas the frame comes from.
  final HookItAtlas atlas;

  /// The tile.
  final AtlasFrame frame;

  final Paint _paint;

  /// The recolouring of the metal, or `null` for the plain tile.
  ColorFilter? get filter => _paint.colorFilter;

  /// The spike tile of [atlas], or `null` when there is none. With the
  /// factory atlas as [HookItAtlas.theme] the metal glows hot
  /// ([kFactorySpikesFilter]).
  static SpikesArt? resolve(HookItAtlas? atlas) {
    final f = atlas?.frame(kSpikesFrame);
    if (f == null) return null;
    final factory =
        atlas!.theme?.frame(kFactorySolidTiles.values.first) != null;
    return SpikesArt(atlas, f, filter: factory ? kFactorySpikesFilter : null);
  }

  /// The tile's source rectangle: the trimmed frame less its border.
  Rect get source => frame.src.deflate(kAtlasTrimBorderPx);

  /// The tile's natural length, in metres.
  double get tileLength => source.width / atlas.pxPerMetre;

  /// The destination rectangles of the tiles along a strip of [length]
  /// metres and [height] metres, centred on the origin, spikes up: a whole
  /// number of tiles (at least one), each stretched a little to fit.
  List<Rect> tiles(double length, double height) {
    if (length <= 0 || height <= 0) return const [];
    final count = math.max(1, (length / tileLength).round());
    final step = length / count;
    return [
      for (var i = 0; i < count; i++)
        Rect.fromLTWH(-length / 2 + i * step, -height / 2, step, height),
    ];
  }

  /// Draws the strip filling a box of [width] × [height] metres centred on
  /// the origin.
  void render(Canvas canvas, double width, double height) {
    final wall = height > width;
    if (wall) {
      canvas
        ..save()
        ..rotate(-math.pi / 2);
    }
    final src = source;
    for (final dst in tiles(wall ? height : width, wall ? width : height)) {
      canvas.drawImageRect(atlas.image, src, dst, _paint);
    }
    if (wall) canvas.restore();
  }
}

/// The saw blade scaled from [kSawArtRadius] to [radius] and turned
/// [spin] radians. Visual only.
void renderSaw(Canvas canvas, SpriteArt blade, double radius, double spin) {
  final k = radius / kSawArtRadius;
  canvas
    ..save()
    ..scale(k);
  blade.render(canvas, angle: spin);
  canvas.restore();
}

/// The points of an electric arc from [from] to [to] (metres) at flicker
/// step [step]: kinks about every [kElectricArcStep] metres, pushed
/// sideways by up to [kElectricArcAmplitude] in a pattern fixed by [step].
/// The ends never move. Deterministic: no randomness.
List<Offset> electricArcPoints(Offset from, Offset to, int step) {
  final d = to - from;
  final length = d.distance;
  if (length == 0) return [from, to];
  final n = math.max(2, (length / kElectricArcStep).ceil());
  final normal = Offset(-d.dy / length, d.dx / length);
  return [
    for (var i = 0; i <= n; i++)
      from +
          d * (i / n) +
          normal *
              (i == 0 || i == n
                  ? 0
                  : kElectricArcAmplitude *
                        math.sin(i * 2.399963 + step * 1.913)),
  ];
}

/// The electric barrier: a flickering arc between its two emitters while
/// live, a faint line while off. Visual only.
final class ElectricArt {
  /// Wraps the emitter sprite [node], or draws emitters as dots when
  /// `null`.
  ElectricArt(this.node);

  /// The emitter sprite, or `null`.
  final SpriteArt? node;

  final Paint _core = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kElectricArcWidth
    ..strokeJoin = StrokeJoin.round
    ..color = kElectricArcColor;
  final Paint _glow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kElectricGlowWidth
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = kElectricGlowColor;
  final Paint _off = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = kElectricArcWidth
    ..color = kElectricOffColor;

  /// Draws the barrier from [from] to [to] (metres) at [seconds] of
  /// cosmetic time; [live] picks the arc or the faint line.
  void render(
    Canvas canvas,
    Offset from,
    Offset to, {
    required bool live,
    required double seconds,
  }) {
    if (live) {
      final step = (seconds * kElectricFlickerHz).floor();
      final path = Path()..addPolygon(electricArcPoints(from, to, step), false);
      canvas
        ..drawPath(path, _glow)
        ..drawPath(path, _core);
    } else {
      canvas.drawLine(from, to, _off);
    }
    for (final p in [from, to]) {
      final n = node;
      if (n == null) {
        canvas.drawCircle(p, kElectricGlowWidth / 2, _core);
      } else {
        canvas
          ..save()
          ..translate(p.dx, p.dy);
        n.render(canvas);
        canvas.restore();
      }
    }
  }
}

/// A fire hazard drawn in code: a glow rising from the bottom of [rect]
/// and flame tongues that sway over cosmetic time ([render]). Visual only.
final class FireArt {
  /// Creates the fire art for the box [rect] (metres, body frame).
  FireArt(this.rect)
    : _glow = Paint()
        ..shader = Gradient.linear(rect.bottomCenter, rect.topCenter, const [
          kFireBaseColor,
          kFireTipColor,
        ]);

  /// The fire's box.
  final Rect rect;

  final Paint _glow;
  final Paint _tongue = Paint()..color = kFireTongueColor;

  /// The tongue outlines at [seconds]: deterministic, evenly spaced.
  List<Path> tongues(double seconds) {
    final n = math.max(1, (rect.width * kFireTonguesPerMetre).round());
    final w = rect.width / n;
    return [
      for (var i = 0; i < n; i++)
        () {
          final x = rect.left + w * (i + 0.5);
          final sway = math.sin(seconds * 7 + i * 2.1) * w * 0.25;
          final top =
              rect.bottom -
              rect.height * (0.65 + 0.25 * math.sin(seconds * 5.3 + i * 1.7));
          return Path()
            ..moveTo(x - w * 0.45, rect.bottom)
            ..quadraticBezierTo(
              x - w * 0.4,
              top + rect.height * 0.3,
              x + sway,
              top,
            )
            ..quadraticBezierTo(
              x + w * 0.4,
              top + rect.height * 0.3,
              x + w * 0.45,
              rect.bottom,
            )
            ..close();
        }(),
    ];
  }

  /// Draws the fire at [seconds] of cosmetic time.
  void render(Canvas canvas, double seconds) {
    canvas.drawRect(rect, _glow);
    for (final t in tongues(seconds)) {
      canvas.drawPath(t, _tongue);
    }
  }
}
