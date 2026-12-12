import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// An impulse pad (docs/05 §3.6, docs/04 §8).
///
/// A static pad of [kSpringPadWidth] × [kSpringPadHeight] rotated by
/// [SpringDef.angle]. When a payload starts touching it, the world rules
/// apply an impulse of [SpringDef.power] N·s along [normal], then the pad
/// rests for [kSpringCooldownTicks] ticks.
class SpringComponent extends MechanismComponent {
  /// Creates the spring of [def].
  SpringComponent(this.def)
    : angleRad = degToRad(def.angle),
      super(paint: Paint()..color = const Color(0xFF59B86B));

  @override
  final SpringDef def;

  /// The pad angle in radians.
  final double angleRad;

  int? _lastFired;

  /// The pad's outward normal: straight up at angle 0, turned clockwise by
  /// the angle.
  Vector2 get normal => unitVector(angleRad - math.pi / 2);

  /// Whether the pad may fire at [tick] (not cooling down).
  bool canFire(int tick) {
    final last = _lastFired;
    return last == null || tick - last >= kSpringCooldownTicks;
  }

  /// The impulse to apply at [tick], or `null` while cooling down. Starts
  /// the cooldown when it returns an impulse.
  Vector2? fire(int tick) {
    if (!canFire(tick)) return null;
    _lastFired = tick;
    return normal * def.power;
  }

  @override
  Body buildBody() =>
      world.createBody(
        BodyDef(
          position: def.position.vector,
          rotation: Rot.fromAngle(angleRad),
          userData: ref,
        ),
      )..createShape(
        Polygon.box(kSpringPadWidth / 2, kSpringPadHeight / 2),
        partShape(),
      );
}
