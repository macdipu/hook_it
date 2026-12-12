import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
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
class LeverComponent extends MechanismComponent {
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
    final lower = restAngle < triggerAngle ? restAngle : triggerAngle;
    final upper = restAngle < triggerAngle ? triggerAngle : restAngle;
    _joint = world.physicsWorld.createRevoluteJoint(
      RevoluteJointDef(
        bodyA: pivotBody,
        bodyB: arm,
        localAnchorB: Vector2(-length, 0),
        enableLimit: true,
        lowerAngle: lower,
        upperAngle: upper,
        enableMotor: true,
        maxMotorTorque: kLeverHoldTorque,
      ),
    );
    return arm;
  }
}
