import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/mechanism_art.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A lever: hook its handle and reel to flip it (docs/05 §3.6).
///
/// The arm is a dynamic body whose **origin is the handle tip**, so a rope
/// attached to it (rope joints use body origins) pulls at the tip. It turns
/// on a revolute joint around [LeverDef.position], limited to the range
/// between the rest and trigger angles. It ignores gravity and a weak motor
/// with zero speed holds it in place until the rope pulls. The handle is a
/// small circle in [kCategoryHandle] (ray cast only); the arm is a
/// mechanism part.
///
/// Angles are radians, 0 = +x, positive = clockwise.
///
/// With the common atlas loaded it draws [LeverArt] (bracket, arm, knob);
/// otherwise the flat placeholder. Drawing never touches the bodies.
class LeverComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the lever of [def].
  LeverComponent(this.def)
    : restAngle = degToRad(def.restAngle),
      triggerAngle = degToRad(def.triggerAngle),
      super(paint: Paint()..color = const Color(0xFFC0843A));

  @override
  final LeverDef def;

  /// The rest angle of the arm, in radians.
  final double restAngle;

  /// The angle that fires the links, in radians.
  final double triggerAngle;

  /// The reference of the hookable handle.
  EntityRef get handleRef => EntityRef(EntityKind.handle, def.id);

  late RevoluteJoint _joint;

  /// The arm angle in radians (equal to [restAngle] at the start).
  double get jointAngle => _joint.isValid ? _joint.angle : restAngle;

  /// Whether the links have fired; they fire only once.
  bool get fired => _fired;
  bool _fired = false;

  /// Whether the arm is within [kLeverTriggerTolerance] of, or past,
  /// [triggerAngle].
  bool get atTrigger {
    final towards = triggerAngle >= restAngle ? 1.0 : -1.0;
    return (jointAngle - triggerAngle) * towards >= -kLeverTriggerTolerance;
  }

  /// Returns the links to fire if the lever reached its trigger for the
  /// first time; otherwise an empty list.
  List<LinkDef> takeTriggeredLinks() {
    if (_fired || !atTrigger) return const [];
    _fired = true;
    return def.links;
  }

  /// The lower joint limit in radians: the smaller of the two angles.
  double get lowerAngle => math.min(restAngle, triggerAngle);

  /// The upper joint limit in radians: the larger of the two angles.
  double get upperAngle => math.max(restAngle, triggerAngle);

  /// The shortest rope, in metres, from [end] to the handle tip that the
  /// arm can satisfy without being pulled past its joint limits.
  ///
  /// The tip moves on a circle of radius [LeverDef.handleLength] around
  /// the pivot, between [lowerAngle] and [upperAngle]. This returns the
  /// distance from [end] to the closest point of that arc. Reeling a rope
  /// below it would drive the arm into a limit with the whole reel force,
  /// and Box2D's soft limits give way: the arm overshoots and spins loose.
  /// The rope controller never reels shorter than this (docs/04 §8.1).
  double minRopeLengthFrom(Vector2 end) {
    final pivot = def.position.vector;
    final length = def.handleLength;
    final offset = end - pivot;
    final toEnd = math.atan2(offset.y, offset.x);
    // The end's direction, unwrapped into [lowerAngle, lowerAngle + 2π).
    final unwrapped = lowerAngle + (toEnd - lowerAngle) % (2 * math.pi);
    if (unwrapped <= upperAngle) return (offset.length - length).abs();
    final atLower = pivot + unitVector(lowerAngle) * length;
    final atUpper = pivot + unitVector(upperAngle) * length;
    return math.min(end.distanceTo(atLower), end.distanceTo(atUpper));
  }

  // ---- Rendering (visual only) ----

  /// The lever art, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  LeverArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= LeverArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    a.render(canvas, length: def.handleLength, angle: body.angle);
  }

  @override
  Body buildBody() {
    final pivot = def.position.vector;
    final length = def.handleLength;
    final pivotBody = createExtraBody(BodyDef(position: pivot, userData: ref));
    final arm =
        world.createBody(
            BodyDef(
              type: BodyType.dynamic,
              position: pivot + unitVector(restAngle) * length,
              rotation: Rot.fromAngle(restAngle),
              gravityScale: 0,
              userData: handleRef,
            ),
          )
          ..createShape(
            Polygon.offsetBox(
              length / 2,
              kLeverArmThickness / 2,
              center: Vector2(-length / 2, 0),
            ),
            partShape(),
          )
          ..createShape(
            Circle(radius: kLeverHandleRadius),
            ShapeDef(
              density: 0,
              filter: Filter(
                categoryBits: kCategoryHandle,
                maskBits: kMaskHandle,
              ),
              userData: handleRef,
            ),
          );
    _joint = world.physicsWorld.createRevoluteJoint(
      RevoluteJointDef(
        bodyA: pivotBody,
        bodyB: arm,
        localAnchorB: Vector2(-length, 0),
        enableLimit: true,
        lowerAngle: lowerAngle,
        upperAngle: upperAngle,
        enableMotor: true,
        maxMotorTorque: kLeverHoldTorque,
      ),
    );
    return arm;
  }
}
