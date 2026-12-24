import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';

/// The outline of a row of factory sheds across a level [width] metres
/// wide: sawtooth roofs [saw] metres tall on walls that start at [roof]
/// (metres from the top), each [shed] metres wide, filled down to [bottom].
/// A chimney [chimney] metres tall stands on every other shed.
Path factorySkyline({
  required double width,
  required double roof,
  required double bottom,
  required double shed,
  required double saw,
  required double chimney,
}) {
  final path = Path()..moveTo(-shed, bottom);
  final count = (width / shed).ceil() + 1;
  for (var i = -1; i < count; i++) {
    final x = i * shed;
    path
      ..lineTo(x, roof)
      ..lineTo(x, roof - saw)
      ..lineTo(x + shed, roof);
  }
  path
    ..lineTo(count * shed, bottom)
    ..close();
  for (final top in factoryChimneys(
    width: width,
    roof: roof,
    shed: shed,
    chimney: chimney,
  )) {
    final w = shed * 0.09;
    path
      ..addPolygon([
        top + Offset(-w, 0),
        top + Offset(w, 0),
        Offset(top.dx + w * 1.4, roof),
        Offset(top.dx - w * 1.4, roof),
      ], true)
      ..addRect(Rect.fromCenter(center: top, width: w * 2.8, height: w));
  }
  return path;
}

/// The mouths of the chimneys of a [factorySkyline], left to right. Heights
/// alternate a little (no randomness).
List<Offset> factoryChimneys({
  required double width,
  required double roof,
  required double shed,
  required double chimney,
}) => [
  for (var i = 0; (i + 0.75) * shed < width; i += 2)
    Offset(
      (i + 0.75) * shed,
      roof - chimney * (0.8 + 0.2 * math.sin(i * 1.7 + 0.6)),
    ),
];

/// Steam puff [index] of a chimney at [seconds]: how far it is from the
/// mouth (metres), its radius (metres) and its opacity (0–1).
///
/// Puffs leave the mouth one after another, rise, drift right, swell and
/// thin out, then start again. Deterministic: same arguments, same answer.
({Offset offset, double radius, double opacity}) factorySteamPuff(
  int index,
  double seconds,
) {
  final t = (seconds / kFactorySteamSeconds + index / kFactorySteamPuffs) % 1;
  final wobble = math.sin(index * 2.399963 + t * 5);
  return (
    offset: Offset(
      0.9 * t * t + 0.22 * t * wobble,
      -kFactorySteamRise * t * (1 - 0.3 * t),
    ),
    radius: lerpDouble(kFactorySteamStartRadius, kFactorySteamEndRadius, t)!,
    opacity: math.min(1, t * 8) * (1 - t),
  );
}

/// A cog silhouette of [radius] metres with [teeth] square teeth and six
/// round holes, centred on the origin.
Path factoryCogSilhouette(double radius, int teeth) {
  final root = radius * 0.86;
  final path = Path()..fillType = PathFillType.evenOdd;
  final pitch = 2 * math.pi / teeth;
  final points = <Offset>[
    for (var i = 0; i < teeth; i++)
      for (final (a, r) in [
        (-0.27, root),
        (-0.19, radius),
        (0.19, radius),
        (0.27, root),
      ])
        Offset.fromDirection((i + a) * pitch, r),
  ];
  path.addPolygon(points, true);
  for (var i = 0; i < 6; i++) {
    path.addOval(
      Rect.fromCircle(
        center: Offset.fromDirection(i * math.pi / 3, radius * 0.52),
        radius: radius * 0.18,
      ),
    );
  }
  return path
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: radius * 0.12));
}

/// The factory background (docs/08-art-and-audio.md §4): steel haze over a
/// furnace glow, two rows of sheds with smoking chimneys, large cogs
/// turning, pumping pistons and pipes. Cool and pale, so the copper and
/// brass of the level stand out.
///
/// Everything is a pure function of the size and the cosmetic clock; at 0
/// seconds (reduced motion) the picture is still. The parts that never move
/// are recorded once per size.
final class FactoryBackground {
  final Paint _fill = Paint();

  /// A soft puff of radius 1 about the origin; the paint's own alpha fades
  /// it, so one shader serves every puff.
  final Paint _steam = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [
        kFactorySteamColor,
        kFactorySteamColor.withValues(alpha: kFactorySteamColor.a * 0.6),
        kFactorySteamColor.withValues(alpha: 0),
      ],
      const [0, 0.5, 1],
    );
  final List<Path> _cogs = [
    for (final c in kFactoryBackCogs) factoryCogSilhouette(c.radius, c.teeth),
  ];
  Picture? _far;
  Picture? _near;
  Size? _size;

  /// Draws the background of a level of [size] metres at [seconds].
  void render(Canvas canvas, Size size, double seconds) {
    if (_size != size) {
      dispose();
      _far = _record((c) => _renderFar(c, size));
      _near = _record((c) => _renderNear(c, size));
      _size = size;
    }
    canvas.drawPicture(_far!);
    _renderCogs(canvas, size, seconds);
    _renderSteam(canvas, size, seconds, kFactorySkylines.first);
    canvas.drawPicture(_near!);
    _renderPistons(canvas, size, seconds);
    _renderSteam(canvas, size, seconds + 4, kFactorySkylines.last);
  }

  /// Frees the recorded pictures; [render] makes them again when needed.
  void dispose() {
    _far?.dispose();
    _near?.dispose();
    _far = _near = null;
    _size = null;
  }

  static Picture _record(void Function(Canvas canvas) paint) {
    final recorder = PictureRecorder();
    paint(Canvas(recorder));
    return recorder.endRecording();
  }

  static Path _skyline(
    Size size,
    ({double roof, double shed, double saw, double chimney, Color color}) s,
  ) => factorySkyline(
    width: size.width,
    roof: size.height * s.roof,
    bottom: size.height,
    shed: s.shed,
    saw: s.saw,
    chimney: s.chimney,
  );

  void _renderFar(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          kFactorySkyColors,
          kFactorySkyStops,
        ),
    );
    final far = kFactorySkylines.first;
    canvas.drawPath(_skyline(size, far), Paint()..color = far.color);
  }

  void _renderNear(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final near = kFactorySkylines.last;
    canvas.drawPath(_skyline(size, near), Paint()..color = near.color);
    // Lit windows, two rows of three panes in each shed.
    final window = Paint()..color = kFactoryWindowColor;
    final roof = size.height * near.roof;
    for (var x = 0.0; x < size.width; x += near.shed) {
      for (var row = 0; row < 2; row++) {
        for (var i = 0; i < 3; i++) {
          // One pane in five is dark; a fixed pattern, not random.
          if ((x / near.shed).round() * 6 + row * 3 + i case final n
              when n % 5 == 2) {
            continue;
          }
          canvas.drawRect(
            Rect.fromLTWH(
              x + near.shed * (0.16 + 0.25 * i),
              roof + 0.5 + row * 0.75,
              near.shed * 0.18,
              0.5,
            ),
            window,
          );
        }
      }
    }
    final glow = Offset(size.width * 0.5, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = Gradient.radial(glow, size.width * kFactoryFurnaceRadius, [
          kFactoryFurnaceColor,
          kFactoryFurnaceColor.withValues(alpha: 0),
        ]),
    );
    _renderPipes(canvas, size);
  }

  /// Two pipes along the floor and one up each side, with flanges.
  static void _renderPipes(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (final (from, to, width) in [
      (Offset(0, h * 0.9), Offset(w, h * 0.9), 0.34),
      (Offset(0, h * 0.94), Offset(w, h * 0.94), 0.22),
      (Offset(w * 0.12, h * 0.56), Offset(w * 0.12, h * 0.9), 0.26),
      (Offset(w * 0.7, h * 0.7), Offset(w * 0.7, h * 0.9), 0.3),
    ]) {
      final d = to - from;
      final along = d / d.distance;
      final across = Offset(-along.dy, along.dx);
      final pipe = Paint()
        ..color = kFactoryPipeColor
        ..strokeWidth = width;
      canvas
        ..drawLine(from, to, pipe)
        ..drawLine(
          from - across * width * 0.2,
          to - across * width * 0.2,
          Paint()
            ..color = kFactoryPipeLightColor
            ..strokeWidth = width * 0.18,
        );
      pipe.strokeWidth = width * 1.4;
      for (var s = 0.6; s < d.distance; s += 2.2) {
        canvas.drawLine(from + along * s, from + along * (s + 0.16), pipe);
      }
    }
  }

  void _renderCogs(Canvas canvas, Size size, double seconds) {
    _fill.color = kFactoryBackCogColor;
    for (final (i, c) in kFactoryBackCogs.indexed) {
      canvas
        ..save()
        ..translate(size.width * c.centre.dx, size.height * c.centre.dy)
        ..rotate(c.direction * seconds * kFactoryBackCogRimSpeed / c.radius)
        ..drawPath(_cogs[i], _fill)
        ..restore();
    }
  }

  void _renderPistons(Canvas canvas, Size size, double seconds) {
    final floor = size.height * 0.89;
    for (final p in kFactoryPistons) {
      final x = size.width * p.x;
      final lift =
          kFactoryPistonStroke *
          (0.5 +
              0.5 * math.sin(seconds * kFactoryPistonRadPerSecond + p.phase));
      final head = floor - 1.7 - lift;
      _fill.color = kFactoryPipeLightColor;
      canvas.drawRect(Rect.fromLTRB(x - 0.07, head, x + 0.07, floor), _fill);
      _fill.color = kFactoryPipeColor;
      canvas
        ..drawRRect(
          RRect.fromLTRBR(
            x - 0.32,
            head - 0.24,
            x + 0.32,
            head,
            const Radius.circular(0.06),
          ),
          _fill,
        )
        ..drawRect(
          Rect.fromLTRB(x - 0.24, floor - 1.1, x + 0.24, floor),
          _fill,
        );
    }
  }

  void _renderSteam(
    Canvas canvas,
    Size size,
    double seconds,
    ({double roof, double shed, double saw, double chimney, Color color}) s,
  ) {
    final mouths = factoryChimneys(
      width: size.width,
      roof: size.height * s.roof,
      shed: s.shed,
      chimney: s.chimney,
    );
    for (final (c, mouth) in mouths.indexed) {
      for (var i = 0; i < kFactorySteamPuffs; i++) {
        // Chimneys are out of step with each other.
        final puff = factorySteamPuff(i, seconds + c * 1.3);
        final at = mouth + puff.offset;
        _steam.color = Color.from(
          alpha: puff.opacity,
          red: 1,
          green: 1,
          blue: 1,
        );
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..scale(puff.radius)
          ..drawCircle(Offset.zero, 1, _steam)
          ..restore();
      }
    }
  }
}
