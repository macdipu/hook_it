import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/rope_joint.dart';
import 'package:hook_it/simulation/entity_ref.dart';

/// The two ends and length of a rope, as the visual rope reads them.
abstract interface class RopeEnds {
  /// Whether a rope joint currently exists.
  bool get isAttached;

  /// The launcher or anchor end, in metres; only valid when attached.
  Vector2 get endA;

  /// The payload or handle end, in metres; only valid when attached.
  Vector2 get endB;

  /// The rope's maximum length in metres; 0 when detached.
  double get maxLength;
}

/// Returns the shortest length, in metres, that reeling may leave a rope
/// between [a] (launcher or anchor) and [b] (payload or handle); 0 for no
/// limit.
///
/// `SimulationRules` uses it to stop a rope on a lever handle at the arc
/// the arm can reach (`LeverComponent.minRopeLengthFrom`).
typedef ReelFloor = double Function(Body a, Body b);

/// Lengths within this many metres of [kMinRopeLength] count as reeled in.
const double _lengthEpsilon = 1e-6;

/// Owns the single physics rope (ADR-0003, ADR-0017,
/// docs/03-low-level-design.md §2.5).
///
/// The rope is one [DistanceJoint] built with [ropeJointDef]: a pure
/// maximum-length constraint between the two body origins. Every method that
/// changes the world must run inside a fixed tick (`applyCommands`,
/// `preStep` or `postStep`), never in `update(dt)`.
class RopeController implements RopeEnds {
  /// Creates a controller for ropes in [world].
  ///
  /// [reelFloor], when given, limits how short reeling may make a rope
  /// (see [ReelFloor]).
  RopeController(this.world, {this.reelFloor});

  /// The physics world the rope joint lives in.
  final World world;

  /// The shortest length reeling may leave between two ends, or `null` for
  /// no limit beyond [kMinRopeLength].
  final ReelFloor? reelFloor;

  DistanceJoint? _joint;

  /// Whether the reel is pulling the rope in; [tickReel] reads it.
  bool reeling = false;

  /// The current rope joint, or `null` when detached.
  ///
  /// Destroying either end body destroys the joint too, so this also
  /// returns `null` for a joint Box2D has already freed.
  DistanceJoint? get joint {
    final joint = _joint;
    if (joint != null && !joint.isValid) _joint = null;
    return _joint;
  }

  @override
  bool get isAttached => joint != null;

  @override
  double get maxLength => joint?.maxLength ?? 0;

  /// The launcher or anchor body, or `null` when detached.
  Body? get bodyA => joint?.bodyA;

  /// The payload or handle body, or `null` when detached.
  Body? get bodyB => joint?.bodyB;

  @override
  Vector2 get endA => joint!.bodyA.position;

  @override
  Vector2 get endB => joint!.bodyB.position;

  /// The straight-line distance between the rope ends, or 0 when detached.
  double get currentDistance {
    final j = joint;
    if (j == null) return 0;
    return (j.bodyB.position - j.bodyA.position).length;
  }

  /// Ties [a] (launcher or anchor) to [b] (payload or handle) with the
  /// current distance between them as the maximum length.
  ///
  /// The length is clamped to `[kMinRopeLength, kMaxRopeLength]` by
  /// [ropeJointDef]. Any existing rope is destroyed first, and [reeling]
  /// is cleared.
  DistanceJoint attach(Body a, Body b) {
    detach();
    final distance = (b.position - a.position).length;
    final created = world.createDistanceJoint(
      ropeJointDef(bodyA: a, bodyB: b, maxLength: distance),
    );
    _joint = created;
    return created;
  }

  /// Destroys the rope joint, if any; the payload keeps its velocity.
  void detach() {
    final j = joint;
    if (j != null) j.destroy();
    _joint = null;
    reeling = false;
  }

  /// Shortens the rope by one tick of reeling; call from `preStep`.
  ///
  /// Does nothing unless [reeling] and attached. The maximum length drops by
  /// `kReelSpeed * kFixedDt` per tick, never below [kMinRopeLength] or the
  /// [reelFloor] (so a lever arm is never reeled into its joint limit). The
  /// payload is woken so a sleeping body follows the shorter rope.
  ///
  /// A payload heavier than [kMaxReelableMass] can only be dragged, never
  /// lifted (docs/04-physics-spec.md §6). Shortening the length limit would
  /// pull it with unlimited force, so for it the limit only takes in slack
  /// (it never drops below the current distance). Instead the joint's motor
  /// reels at [kReelSpeed] with at most [kMaxReelForce], the weight of a
  /// [kMaxReelableMass] payload: enough to drag a heavy payload over a
  /// floor, never enough to lift it against gravity. The motor runs only
  /// while reeling, and stops at the shortest allowed length.
  ///
  /// A taut rope at [kMinRopeLength] also brakes the payload's motion round
  /// end A, reeling or not (see [kReeledInDamping]), so a payload reeled in
  /// mid-swing settles under the launcher instead of orbiting it.
  void tickReel() {
    final j = joint;
    if (j == null) return;
    _brakeReeledIn(j);
    final dragOnly = j.bodyB.mass > kMaxReelableMass;
    final floor = reelFloor;
    final shortest = math.max(
      kMinRopeLength,
      floor == null ? 0.0 : floor(j.bodyA, j.bodyB),
    );
    final distance = currentDistance;
    _driveReelMotor(j, on: reeling && dragOnly && distance > shortest);
    if (!reeling) return;
    final current = j.maxLength;
    var next = math.max(current - kReelSpeed * kFixedDt, shortest);
    if (dragOnly) next = math.max(next, distance);
    // Reeling never lets rope out.
    if (next >= current) return;
    setRopeMaxLength(j, next);
    j.wakeBodies();
  }

  /// Damps end B's velocity across the rope, relative to end A, by one
  /// tick of [kReeledInDamping] when [j] is a taut rope at [kMinRopeLength].
  ///
  /// Reeling shortens the rope but keeps the payload's angular momentum, so
  /// its speed round end A grows as the rope shortens. At [kMinRopeLength]
  /// that speed is far above what a 0.8 m pendulum needs to loop, and
  /// nothing else removes it. The brake is an impulse at end B's origin
  /// (its centre of mass, ADR-0013), so jointed bodies such as lever arms
  /// are braked through their joints. It never acts along the rope, so
  /// gravity still pulls the payload down under end A.
  void _brakeReeledIn(DistanceJoint j) {
    if (j.maxLength > kMinRopeLength + _lengthEpsilon) return;
    final a = j.bodyA;
    final b = j.bodyB;
    if (b.type != BodyType.dynamic) return;
    final across = b.position - a.position;
    final distance = across.length;
    if (distance < kMinRopeLength - kReeledInTautSlack) return;
    across.scale(1 / distance);
    final relative = b.linearVelocity - a.linearVelocity;
    final tangential = relative - across * relative.dot(across);
    final keep = math.exp(-kReeledInDamping * kFixedDt);
    b.applyLinearImpulse(tangential * (-(1 - keep) * b.mass));
  }

  /// Turns the force-limited reel motor of [j] on or off.
  void _driveReelMotor(DistanceJoint j, {required bool on}) {
    if (j.motorEnabled == on) return;
    if (on) {
      j
        ..motorSpeed = -kReelSpeed
        ..maxMotorForce = kMaxReelForce
        ..wakeBodies();
    }
    j.motorEnabled = on;
  }

  /// Returns the rope-cutting hazard that the straight rope crosses, or
  /// `null` (docs/03-low-level-design.md §2.5).
  ///
  /// Ray casts from end A to end B against [kRopeCutRayMask]. The closest
  /// cutter wins. A cutter shape without an [EntityRef] on the shape or its
  /// body reports `EntityRef(EntityKind.hazard, '')`. Call from `postStep`.
  EntityRef? findCutter() {
    final j = joint;
    if (j == null) return null;
    final a = j.bodyA.position;
    final b = j.bodyB.position;
    final hit = world.castRayClosest(
      a,
      b - a,
      filter: QueryFilter(
        categoryBits: kQueryCategoryBits,
        maskBits: kRopeCutRayMask,
      ),
    );
    if (hit == null) return null;
    return entityRefOf(hit.shape) ?? const EntityRef(EntityKind.hazard, '');
  }
}

/// The [EntityRef] stored on [shape], or else on its body, or `null`.
EntityRef? entityRefOf(Shape shape) {
  final onShape = shape.userData;
  if (onShape is EntityRef) return onShape;
  final onBody = shape.body.userData;
  return onBody is EntityRef ? onBody : null;
}
