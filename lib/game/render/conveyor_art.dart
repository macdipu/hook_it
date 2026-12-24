import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scroll_strip.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The loop a conveyor belt runs round: a straight top run, half a turn
/// round the right roller, the bottom run and half a turn round the left
/// one. Distances along it start at the left end of the top run and grow
/// clockwise on screen.
final class ConveyorLoop {
  /// The loop that fills [rect] (metres).
  ConveyorLoop(this.rect) : radius = math.min(rect.width, rect.height) / 2;

  /// The conveyor's rectangle.
  final Rect rect;

  /// Radius of the rollers, belt included.
  final double radius;

  /// Length of each straight run.
  double get run => rect.width - 2 * radius;

  /// Length of the whole loop.
  double get length => 2 * run + 2 * math.pi * radius;

  /// How many cleats the belt carries (a whole number round the loop).
  int get cleats => math.max(1, (length / kConveyorCleatPitch).round());

  /// Distance between cleats, close to [kConveyorCleatPitch].
  double get pitch => length / cleats;

  /// Centre of the left roller.
  Offset get left => Offset(rect.left + radius, rect.center.dy);

  /// Centre of the right roller.
  Offset get right => Offset(rect.right - radius, rect.center.dy);

  /// The angles (radians, clockwise from +x) of the cleats on the right
  /// ([onRight]) or left roller when the belt has moved [phase] metres.
  List<double> rollerCleats(double phase, {required bool onRight}) {
    final turn = math.pi * radius;
    final start = onRight ? run : 2 * run + turn;
    final from = onRight ? -math.pi / 2 : math.pi / 2;
    // Cleats sit half a pitch after the strip's start, plus whole pitches.
    final first = (phase + pitch / 2 - start) % pitch;
    return [for (var s = first; s < turn; s += pitch) from + s / radius];
  }
}

/// The conveyor's art (WP AO; the `conveyor` contract in progress/TASKS.md):
/// a cleated belt round two spoked rollers, an iron side panel and a row of
/// direction lamps.
///
/// Three things tell the belt's direction: the bright cleats move with the
/// surface, the rollers turn with it, and the chevron lamps point the way
/// it carries payloads and blink along that way. A stopped belt is
/// still and all its lamps are dark. Visual only: it draws the state it is
/// given.
final class ConveyorArt {
  /// Wraps the parts; [lamps] is the dark and the lit chevron.
  ConveyorArt({
    required this.belt,
    required this.panel,
    required this.roller,
    required this.lamps,
  });

  /// The belt edge strip.
  final ScrollStrip belt;

  /// The side panel between the belt runs.
  final ScrollStrip panel;

  /// The end roller.
  final SpriteArt roller;

  /// The direction lamp: dark, lit.
  final (SpriteArt, SpriteArt) lamps;

  final Paint _cleat = Paint()
    ..style = PaintingStyle.stroke
    ..color = kConveyorCleatColor;

  /// The atlas frame name of the [lit] or dark lamp.
  static String chevronFrame({required bool lit}) =>
      '${kConveyorChevronFrameBase}_0${lit ? 1 : 0}';

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// a frame is missing (the component keeps its placeholder).
  static ConveyorArt? resolve(HookItAtlas? atlas) {
    SpriteArt? sprite(String name) =>
        SpriteArt.resolve(atlas?.owner(name), name);
    final belt = ScrollStrip.resolve(atlas, kConveyorBeltFrame);
    final panel = ScrollStrip.resolve(atlas, kConveyorPanelFrame);
    final roller = sprite(kConveyorRollerFrame);
    final dark = sprite(chevronFrame(lit: false));
    final lit = sprite(chevronFrame(lit: true));
    if (belt == null ||
        panel == null ||
        roller == null ||
        dark == null ||
        lit == null) {
      return null;
    }
    return ConveyorArt(
      belt: belt,
      panel: panel,
      roller: roller,
      lamps: (dark, lit),
    );
  }

  /// The rectangle a conveyor of [size] metres fills, centred on the body.
  static Rect rectFor(Size size) => Rect.fromCenter(
    center: Offset.zero,
    width: size.width,
    height: size.height,
  );

  /// The x of each direction lamp on a run from [left] to [right]: evenly
  /// spaced, at least [spacing] apart, none when the run is too short.
  static List<double> chevronCentres(
    double left,
    double right,
    double spacing,
  ) {
    final n = ((right - left) / spacing).floor();
    final step = n == 0 ? 0.0 : (right - left) / n;
    return [for (var i = 0; i < n; i++) left + step * (i + 0.5)];
  }

  /// Whether lamp [index] (counted from the left) is lit when the belt has
  /// moved [phase] metres with lamps [step] metres apart: all but one in
  /// [kConveyorChevronChase], the gap stepping along with the belt.
  static bool chevronLit(int index, double phase, double step) =>
      (index - (phase / step).floor()) % kConveyorChevronChase != 0;

  /// Draws a conveyor of [size] metres centred on the canvas origin.
  ///
  /// - [phase]: how far the surface has moved in metres since the level
  ///   started, positive to the right (+x): the sum of `speed × dt` over
  ///   the ticks it ran.
  /// - [speed]: the belt's signed speed (m/s); only its sign is used, for
  ///   the way the lamps point.
  /// - [running]: whether the belt is on; off means dark lamps.
  /// - [reduceMotion]: holds the picture still, with every lamp lit while
  ///   the belt runs.
  void render(
    Canvas canvas,
    Size size, {
    required double phase,
    required double speed,
    required bool running,
    bool reduceMotion = false,
  }) {
    final loop = ConveyorLoop(rectFor(size));
    final rect = loop.rect;
    final moved = reduceMotion ? 0.0 : phase;
    final r = loop.radius;
    final run = loop.run;
    final band = 2 * r * kConveyorBeltFraction;
    if (run > 0) {
      final x0 = loop.left.dx;
      final x1 = loop.right.dx;
      // A hair of overlap under the belt, so no gap shows.
      panel.render(
        canvas,
        Rect.fromLTRB(x0, rect.top + band * 0.8, x1, rect.bottom - band * 0.8),
        0,
      );
      final stretch = loop.pitch / kConveyorCleatPitch;
      belt
        ..render(
          canvas,
          Rect.fromLTRB(x0, rect.top, x1, rect.top + band),
          moved,
          stretch: stretch,
        )
        ..render(
          canvas,
          Rect.fromLTRB(x0, rect.bottom - band, x1, rect.bottom),
          2 * run + math.pi * r - moved,
          stretch: stretch,
        );
    }
    for (final (centre, onRight) in [(loop.left, false), (loop.right, true)]) {
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..save()
        ..scale(r / kConveyorRollerArtRadius);
      roller.render(canvas, angle: moved / r);
      canvas.restore();
      final width = band / 2;
      _cleat.strokeWidth = width;
      final sweep = kConveyorCleatWidth / r;
      for (final a in loop.rollerCleats(moved, onRight: onRight)) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r - width / 2),
          a - sweep / 2,
          sweep,
          false,
          _cleat,
        );
      }
      canvas.restore();
    }
    _renderLamps(canvas, loop, moved, speed, running, reduceMotion);
  }

  void _renderLamps(
    Canvas canvas,
    ConveyorLoop loop,
    double phase,
    double speed,
    bool running,
    bool reduceMotion,
  ) {
    final (dark, lit) = lamps;
    final h = 2 * loop.radius * kConveyorChevronFraction;
    final natural =
        (dark.frame.h - 2 * kAtlasTrimBorderPx) / dark.atlas.pxPerMetre;
    final k = h / natural;
    final xs = chevronCentres(
      loop.left.dx + loop.radius,
      loop.right.dx - loop.radius,
      math.max(kConveyorChevronSpacing, h * 1.4),
    );
    if (xs.isEmpty) return;
    final step = xs.length > 1 ? xs[1] - xs[0] : kConveyorChevronSpacing;
    for (final (i, x) in xs.indexed) {
      final on = running && (reduceMotion || chevronLit(i, phase, step));
      canvas
        ..save()
        ..translate(x, loop.rect.center.dy)
        ..scale(speed < 0 ? -k : k, k);
      (on ? lit : dark).render(canvas);
      canvas.restore();
    }
  }
}
