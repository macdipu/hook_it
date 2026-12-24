import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The shape of a cog's teeth, in metres: the circle they stand on, and
/// each tooth's width at that circle.
typedef CogShape = ({double rootRadius, double toothWidth});

/// The default tooth shape of a cog of [radius] metres (to the tooth tips)
/// with [teeth] teeth: height [kCogToothHeightFraction] of the radius, less
/// when the teeth are close together, and [kCogToothWidthPerPitch] of the
/// pitch wide.
CogShape cogShape(double radius, int teeth) {
  final n = math.max(1, teeth);
  final height = math.min(
    radius * kCogToothHeightFraction,
    2 * math.pi * radius / n * kCogToothMaxHeightPerPitch,
  );
  final root = radius - height;
  return (
    rootRadius: root,
    toothWidth: 2 * math.pi * root / n * kCogToothWidthPerPitch,
  );
}

/// The cog's art (WP AO; the `cog` contract in progress/TASKS.md): a copper
/// wheel scaled to the root circle, one brass tooth sprite set `teeth` times
/// round it, and a hub cap that does not turn.
///
/// Works for any radius and tooth count. Visual only: it draws the angle it
/// is given.
final class CogArt {
  /// Wraps the three parts.
  CogArt({required this.body, required this.tooth, required this.hub});

  /// The wheel without teeth, root radius [kCogBodyArtRadius].
  final SpriteArt body;

  /// One tooth pointing up, its pivot on the root circle.
  final SpriteArt tooth;

  /// The hub cap.
  final SpriteArt hub;

  /// The art from [atlas] or its world [HookItAtlas.theme], or `null` when
  /// a frame is missing (the component keeps its placeholder).
  static CogArt? resolve(HookItAtlas? atlas) {
    SpriteArt? sprite(String name) =>
        SpriteArt.resolve(atlas?.owner(name), name);
    final body = sprite(kCogBodyFrame);
    final tooth = sprite(kCogToothFrame);
    final hub = sprite(kCogHubFrame);
    if (body == null || tooth == null || hub == null) return null;
    return CogArt(body: body, tooth: tooth, hub: hub);
  }

  /// The angle (radians, clockwise from +x) of the middle of tooth [index]
  /// of [teeth] on a cog turned [angle] radians; tooth 0 is on +x at 0.
  static double toothAngle(int index, int teeth, double angle) =>
      angle + 2 * math.pi * index / teeth;

  /// Draws a cog centred on the canvas origin.
  ///
  /// [radius] is to the tooth tips; [angle] is the cog's turn in radians,
  /// clockwise on screen, on a canvas that is not itself turned. Tooth 0
  /// points along +x at angle 0. Pass the collision shape's own [shape] when
  /// it differs from [cogShape].
  void render(
    Canvas canvas, {
    required double radius,
    required int teeth,
    required double angle,
    CogShape? shape,
  }) {
    final s = shape ?? cogShape(radius, teeth);
    final height = radius - s.rootRadius;
    for (var i = 0; i < teeth; i++) {
      canvas
        ..save()
        // The sprite points up (-y): a quarter turn brings it onto +x.
        ..rotate(toothAngle(i, teeth, angle) + math.pi / 2)
        ..translate(0, -s.rootRadius)
        ..scale(s.toothWidth / kCogToothArtSize, height / kCogToothArtSize);
      tooth.render(canvas);
      canvas.restore();
    }
    canvas
      ..save()
      ..scale(s.rootRadius / kCogBodyArtRadius);
    body.render(canvas, angle: angle);
    hub.render(canvas);
    canvas.restore();
  }
}
