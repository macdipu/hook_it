import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';

/// Joint definition for the physics rope: a pure maximum-length constraint
/// (ADR-0017). Box2D v3 has no RopeJoint, so this is a distance joint with
/// the spring on at 0 Hz (no spring force) and the limit range
/// `[0, maxLength]`: slack when closer, taut at [maxLength].
///
/// Both ends attach at the body origins (payload centre of mass, ADR-0013).
DistanceJointDef ropeJointDef({
  required Body bodyA,
  required Body bodyB,
  required double maxLength,
}) {
  final length = maxLength.clamp(kMinRopeLength, kMaxRopeLength);
  return DistanceJointDef(
    bodyA: bodyA,
    bodyB: bodyB,
    length: length,
    enableSpring: true,
    enableLimit: true,
    maxLength: length,
    collideConnected: true,
  );
}

/// Shortens or lengthens a rope made by [ropeJointDef] to [maxLength].
void setRopeMaxLength(DistanceJoint rope, double maxLength) {
  rope
    ..setLengthRange(min: 0, max: maxLength)
    ..length = maxLength;
}
