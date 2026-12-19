import 'dart:math' as math;
import 'dart:ui';

import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/sprite_art.dart';

/// The launcher sprites: a fixed base and a turret that turns to the aim
/// angle (docs/08-art-and-audio.md §3).
///
/// Both pivot on the launcher pivot, the hook origin. The turret is
/// rendered pointing along +x (aim angle 0). Visual only.
final class LauncherArt {
  /// Wraps the [base] and [turret] sprites.
  LauncherArt(this.base, this.turret);

  /// Atlas name of the base sprite.
  static const String baseFrame = 'common_launcher_base';

  /// Atlas name of the turret sprite.
  static const String turretFrame = 'common_launcher_turret';

  /// The fixed base.
  final SpriteArt base;

  /// The turret, pointing along +x.
  final SpriteArt turret;

  /// Both sprites from [atlas], or `null` when either is missing, so the
  /// caller draws its placeholder.
  static LauncherArt? resolve(HookItAtlas? atlas) {
    final b = SpriteArt.resolve(atlas, baseFrame);
    final t = SpriteArt.resolve(atlas, turretFrame);
    return b == null || t == null ? null : LauncherArt(b, t);
  }

  /// Whether the turret is mirrored at [aimAngle]: when it points left,
  /// so its lit top stays on top instead of turning upside down.
  static bool turretFlipped(double aimAngle) => math.cos(aimAngle) < 0;

  /// Draws the base, then the turret turned to [aimAngle] (radians,
  /// clockwise from +x), with the pivot at the canvas origin.
  void render(Canvas canvas, double aimAngle) {
    base.render(canvas);
    turret.render(canvas, angle: aimAngle, flipY: turretFlipped(aimAngle));
  }
}
