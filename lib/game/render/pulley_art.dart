import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/game/render/scroll_strip.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The fixed parts of a pulley: where its trays start and where its two
/// sheaves hang. All in metres, in the level's frame (y down).
final class PulleyRig {
  /// Places the sheaves for trays that start centred on [startA] and
  /// [startB].
  ///
  /// Each sheave is set so its cable falls straight onto its tray's centre.
  /// Both hang at one height, above the highest point either tray reaches
  /// (moving up by [travelA] and [travelB]) with room for the sling, but
  /// never above [kPulleyWheelMinY].
  factory PulleyRig({
    required Offset startA,
    required Offset startB,
    required Size sizeA,
    required Size sizeB,
    required double travelA,
    required double travelB,
  }) {
    final gap = (startB.dx - startA.dx).abs();
    // Side by side the sheaves never overlap, however close the trays are.
    final r = gap == 0
        ? kPulleyWheelRadius
        : math.min(kPulleyWheelRadius, gap / 4);
    final top = math.min(
      startA.dy - sizeA.height / 2 - travelA,
      startB.dy - sizeB.height / 2 - travelB,
    );
    final y = math.max(
      kPulleyWheelMinY,
      top - kPulleySlingHeight - kPulleyWheelClearance - r,
    );
    final side = startA.dx <= startB.dx ? 1.0 : -1.0;
    return PulleyRig._(
      startA: startA,
      startB: startB,
      sizeA: sizeA,
      sizeB: sizeB,
      wheelRadius: r,
      wheelA: Offset(startA.dx + side * r, y),
      wheelB: Offset(startB.dx - side * r, y),
      side: side,
    );
  }

  const PulleyRig._({
    required this.startA,
    required this.startB,
    required this.sizeA,
    required this.sizeB,
    required this.wheelRadius,
    required this.wheelA,
    required this.wheelB,
    required this.side,
  });

  /// Tray A's centre at the start.
  final Offset startA;

  /// Tray B's centre at the start.
  final Offset startB;

  /// Tray A's size.
  final Size sizeA;

  /// Tray B's size.
  final Size sizeB;

  /// Radius of both sheaves.
  final double wheelRadius;

  /// Axle of the sheave above tray A.
  final Offset wheelA;

  /// Axle of the sheave above tray B.
  final Offset wheelB;

  /// 1 when A is on the left, -1 when it is on the right.
  final double side;

  /// The turn of sheave A (radians, clockwise) when tray A is [down] metres
  /// below its start: its cable runs down on the outer side.
  double angleA(double down) => -side * down / wheelRadius;

  /// The turn of sheave B when tray B is [down] metres below its start.
  double angleB(double down) => side * down / wheelRadius;
}

/// The pulley's art (WP AO; the `pulley` contract in progress/TASKS.md): two
/// copper trays, each hung by a sling from a steel cable that runs up, over
/// two spoked sheaves and down to the other tray.
///
/// The cable's twist and the sheaves move with the trays, so a pulley at
/// rest is still. Visual only: it draws the tray positions it is given.
final class PulleyArt {
  /// Wraps the parts.
  PulleyArt({
    required this.platform,
    required this.wheel,
    required this.mount,
    required this.cable,
  });

  /// The tray.
  final NineSlice platform;

  /// The sheave.
  final SpriteArt wheel;

  /// The fixed strap over the sheave.
  final SpriteArt mount;

  /// The cable strip.
  final ScrollStrip cable;

  final Paint _paint = Paint()..filterQuality = FilterQuality.low;
  final Paint _line = Paint()..style = PaintingStyle.stroke;
  final Paint _fill = Paint();

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// a frame is missing (the component keeps its placeholder).
  static PulleyArt? resolve(HookItAtlas? atlas) {
    SpriteArt? sprite(String name) =>
        SpriteArt.resolve(atlas?.owner(name), name);
    final platform = sprite(kPulleyPlatformFrame);
    final wheel = sprite(kPulleyWheelFrame);
    final mount = sprite(kPulleyMountFrame);
    final cable = ScrollStrip.resolve(atlas, kPulleyCableFrame);
    if (platform == null || wheel == null || mount == null || cable == null) {
      return null;
    }
    return PulleyArt(
      platform: NineSlice(
        atlas: platform.atlas,
        frame: platform.frame,
        insets: kPulleyPlatformInsets,
        tile: true,
      ),
      wheel: wheel,
      mount: mount,
      cable: cable,
    );
  }

  /// Draws the pulley of [rig] with its trays centred on [centreA] and
  /// [centreB] now, on a canvas in the level's frame (metres).
  void render(
    Canvas canvas,
    PulleyRig rig, {
    required Offset centreA,
    required Offset centreB,
  }) {
    final downA = centreA.dy - rig.startA.dy;
    final downB = centreB.dy - rig.startB.dy;
    final r = rig.wheelRadius;
    final up = Offset(0, -r);
    // The cable between the sheaves, moving towards A as A sinks.
    cable.renderAlong(
      canvas,
      rig.wheelB + up,
      rig.wheelA + up,
      width: kPulleyCableWidth,
      phase: downA,
    );
    _side(canvas, rig.wheelA, centreA, rig.sizeA, downA, rig.angleA(downA), r);
    _side(canvas, rig.wheelB, centreB, rig.sizeB, downB, rig.angleB(downB), r);
  }

  void _side(
    Canvas canvas,
    Offset axle,
    Offset centre,
    Size size,
    double down,
    double angle,
    double r,
  ) {
    final top = centre.dy - size.height / 2;
    // The sling flattens if a tray comes close under its sheave.
    final sling = math.min(kPulleySlingHeight, math.max(0, top - axle.dy - r));
    final ring = Offset(centre.dx, top - sling);
    cable.renderAlong(
      canvas,
      Offset(centre.dx, axle.dy),
      ring,
      width: kPulleyCableWidth,
      phase: down,
    );
    final half = math.max(0, size.width / 2 - kPulleySlingInset);
    for (final dx in [-half, half]) {
      cable.renderAlong(
        canvas,
        ring,
        Offset(centre.dx + dx, top + kPulleyCableWidth / 2),
        width: kPulleyCableWidth,
      );
    }
    _fill.color = kPulleyOutlineColor;
    canvas.drawCircle(ring, kPulleyCableWidth * 1.3, _fill);
    _fill.color = kPulleyRingColor;
    canvas
      ..drawCircle(ring, kPulleyCableWidth, _fill)
      ..save()
      ..translate(axle.dx, axle.dy)
      ..scale(r / kPulleyWheelRadius);
    wheel.render(canvas, angle: angle);
    canvas.restore();
    // The cable's quarter turn over the sheave, from its top to the outside.
    final box = Rect.fromCircle(center: axle, radius: r);
    final outer = centre.dx < axle.dx ? math.pi : 0.0;
    final sweep = centre.dx < axle.dx ? math.pi / 2 : -math.pi / 2;
    for (final (width, color) in const [
      (kPulleyCableWidth, kPulleyOutlineColor),
      (kPulleyCableWidth * 0.6, kPulleyCableColor),
    ]) {
      _line
        ..strokeWidth = width
        ..color = color;
      canvas.drawArc(box, outer, sweep, false, _line);
    }
    canvas
      ..save()
      ..translate(axle.dx, axle.dy)
      ..scale(r / kPulleyWheelRadius);
    mount.render(canvas);
    canvas.restore();
    platform.render(
      canvas,
      Rect.fromCenter(center: centre, width: size.width, height: size.height),
      _paint,
    );
  }
}
