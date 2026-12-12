import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// The fixed launcher (docs/03-low-level-design.md §2.3).
///
/// A static body with no shapes: it is only a rope end, so nothing collides
/// with it and no ray finds it. The turret drawn on top rotates to
/// [aimAngle]; that is visual only.
class LauncherComponent extends BodyComponent {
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

  @override
  Body createBody() =>
      world.createBody(BodyDef(position: _position))..userData = ref;

  @override
  void render(Canvas canvas) {
    final tip = Offset(
      math.cos(aimAngle) * barrelLength,
      math.sin(aimAngle) * barrelLength,
    );
    canvas
      ..drawLine(Offset.zero, tip, _barrelPaint)
      ..drawCircle(Offset.zero, baseRadius, _basePaint);
  }
}
