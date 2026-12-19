import 'dart:async';
import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/fx/launcher_recoil.dart';
import 'package:hook_it/game/fx/steam_puff_effect.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/launcher_art.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// The fixed launcher (docs/03-low-level-design.md §2.3).
///
/// A static body with no shapes: it is only a rope end, so nothing collides
/// with it and no ray finds it. The turret drawn on top rotates to
/// [aimAngle]; that is visual only. With the common atlas loaded it draws
/// the rendered base and turret ([LauncherArt]), otherwise a placeholder.
///
/// Each accepted fire (the attempt's move count going up, read through
/// [FxProbe]) kicks the turret back along the barrel ([recoil]) and puffs
/// steam at the muzzle ([SteamPuffEffect]); see [onFired]. Both are
/// cosmetic and never touch the body.
class LauncherComponent extends BodyComponent with SceneArtRendering {
  /// Creates a launcher [id] at [position] (metres) that can aim between
  /// [minAngle] and [maxAngle] (radians, clockwise from +x).
  ///
  /// Level files store the limits in degrees; callers convert them.
  LauncherComponent({
    required this.id,
    required Vector2 position,
    this.minAngle = -math.pi,
    this.maxAngle = math.pi,
    double initialAimAngle = -math.pi / 2,
  }) : _position = position.clone(),
       aimAngle = initialAimAngle,
       super(renderBody: false);

  /// The entity id from the level file.
  final EntityId id;

  /// The most counter-clockwise aim angle allowed, in radians.
  final double minAngle;

  /// The most clockwise aim angle allowed, in radians.
  final double maxAngle;

  final Vector2 _position;

  /// The angle the turret is drawn at (visual only), in radians.
  double aimAngle;

  /// The pivot the hook flies from, in metres.
  Vector2 get pivot => _position;

  /// The reference stored as the body's `userData`.
  EntityRef get ref => EntityRef(EntityKind.launcher, id);

  /// Clamps [angle] to this launcher's aim arc.
  double clamp(double angle) => clampAimAngle(angle, minAngle, maxAngle);

  /// Radius of the drawn base, in metres (cosmetic).
  static const double baseRadius = 0.4;

  /// Length of the drawn barrel, in metres (cosmetic).
  static const double barrelLength = 0.7;

  static final Paint _basePaint = Paint()..color = const Color(0xFF4A5560);
  static final Paint _barrelPaint = Paint()
    ..color = const Color(0xFF9AA6B2)
    ..strokeWidth = 0.22
    ..strokeCap = StrokeCap.round;

  /// The base and turret sprites, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  LauncherArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= LauncherArt.resolve(atlas);

  /// The turret's cosmetic recoil.
  final LauncherRecoil recoil = LauncherRecoil();

  int? _seenMoves;

  @override
  void update(double dt) {
    super.update(dt);
    recoil.update(dt);
    final moves = FxProbe.movesOf(this);
    if (moves == null) return;
    final seen = _seenMoves;
    _seenMoves = moves;
    if (seen != null && moves > seen) onFired();
  }

  /// Plays the fire feedback: the turret recoils (skipped with reduced
  /// motion) and a steam puff appears at the muzzle.
  ///
  /// Called when the attempt's move count goes up; visual only.
  void onFired() {
    if (!FxProbe.reduceMotion(this)) recoil.kick();
    final p = parent;
    if (p == null) return;
    final muzzle =
        _position +
        Vector2(math.cos(aimAngle), math.sin(aimAngle)) *
            kLauncherMuzzleDistance;
    unawaited(
      p.addAll([SteamPuffEffect(muzzle: muzzle, barrelAngle: aimAngle)]),
    );
  }

  /// The turret's recoil shift from its rest pose, in metres (pointing
  /// back along the barrel).
  Offset get recoilShift {
    final d = recoil.offset;
    return Offset(-math.cos(aimAngle) * d, -math.sin(aimAngle) * d);
  }

  @override
  Body createBody() =>
      world.createBody(BodyDef(position: _position))..userData = ref;

  @override
  void render(Canvas canvas) {
    final a = art;
    final shift = recoilShift;
    if (a != null) {
      if (shift == Offset.zero) {
        a.render(canvas, aimAngle);
        return;
      }
      a.base.render(canvas);
      canvas
        ..save()
        ..translate(shift.dx, shift.dy);
      a.turret.render(
        canvas,
        angle: aimAngle,
        flipY: LauncherArt.turretFlipped(aimAngle),
      );
      canvas.restore();
      return;
    }
    final tip = Offset(
      math.cos(aimAngle) * barrelLength,
      math.sin(aimAngle) * barrelLength,
    );
    canvas
      ..drawLine(shift, tip + shift, _barrelPaint)
      ..drawCircle(Offset.zero, baseRadius, _basePaint);
  }
}
