/// Read-only visual events: what happened in a fixed tick, for cosmetic
/// effects only (ADR-0018).
library;

import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// Something a visual component may react to, stamped with the fixed
/// [tick] it happened in.
///
/// Visual events are a side channel of `SimulationRules`: nothing in the
/// simulation reads them, so they never change a replay. They are not the
/// app-layer `GameEvent`s that go to `GameplayBloc`.
@immutable
sealed class VisualEvent {
  /// Creates an event for [tick].
  const VisualEvent(this.tick);

  /// The fixed tick the event happened in.
  final int tick;
}

/// A fire was accepted: the hook left the launcher at [angleRad].
///
/// One per move (ADR-0011), whether the shot later hits or misses.
final class HookFired extends VisualEvent {
  /// Creates the event.
  const HookFired(super.tick, this.angleRad);

  /// The flight angle in radians, clockwise from +x.
  final double angleRad;

  @override
  String toString() => 'HookFired($tick, $angleRad)';
}

/// A hook fired from idle caught something: a rope now runs from [endA]
/// (the launcher) to [endB] (a payload or a mechanism handle).
final class HookAttached extends VisualEvent {
  /// Creates the event.
  const HookAttached(super.tick, this.endA, this.endB);

  /// The launcher end.
  final EntityRef endA;

  /// The payload or handle end.
  final EntityRef endB;

  @override
  String toString() => 'HookAttached($tick, $endA, $endB)';
}

/// A hook fired while attached moved the rope: it now runs from [endA]
/// to [endB] instead of from [previousEndA] to [previousEndB].
final class RopeRetargeted extends VisualEvent {
  /// Creates the event.
  const RopeRetargeted(
    super.tick,
    this.endA,
    this.endB, {
    required this.previousEndA,
    required this.previousEndB,
  });

  /// The new launcher or anchor end.
  final EntityRef endA;

  /// The new payload end.
  final EntityRef endB;

  /// The end A before the retarget.
  final EntityRef? previousEndA;

  /// The end B before the retarget.
  final EntityRef? previousEndB;

  @override
  String toString() =>
      'RopeRetargeted($tick, $previousEndA-$previousEndB -> $endA-$endB)';
}

/// The player released the rope that ran from [endA] to [endB].
final class RopeReleased extends VisualEvent {
  /// Creates the event.
  const RopeReleased(super.tick, this.endA, this.endB);

  /// The launcher or anchor end that was let go.
  final EntityRef? endA;

  /// The payload or handle end that was let go.
  final EntityRef? endB;

  @override
  String toString() => 'RopeReleased($tick, $endA, $endB)';
}

/// The rope that ran from [endA] to [endB] was cut (a hazard, an electric
/// barrier, or an end body destroyed).
final class RopeCut extends VisualEvent {
  /// Creates the event.
  const RopeCut(super.tick, this.endA, this.endB);

  /// The launcher or anchor end.
  final EntityRef? endA;

  /// The payload or handle end.
  final EntityRef? endB;

  @override
  String toString() => 'RopeCut($tick, $endA, $endB)';
}

/// A fired hook caught nothing it could hold (a solid, out of range, a
/// bare anchor from idle, or a retarget the rules refuse); the rope, if
/// any, keeps its ends.
final class ShotMissed extends VisualEvent {
  /// Creates the event.
  const ShotMissed(super.tick);

  @override
  String toString() => 'ShotMissed($tick)';
}

/// Gear [gearId] was collected (its body goes on this tick).
final class GearPickedUp extends VisualEvent {
  /// Creates the event.
  const GearPickedUp(super.tick, this.gearId);

  /// The collected gear.
  final EntityId gearId;

  @override
  String toString() => 'GearPickedUp($tick, $gearId)';
}

/// Payload [payloadId] hit [other] at [speed] m/s, at ([x], [y]).
///
/// When two payloads collide there is one event for each.
final class PayloadHit extends VisualEvent {
  /// Creates the event.
  const PayloadHit(
    super.tick,
    this.payloadId,
    this.other, {
    required this.speed,
    required this.x,
    required this.y,
    required this.angleRad,
  });

  /// The payload.
  final EntityId payloadId;

  /// What it hit.
  final EntityRef other;

  /// The closing speed in m/s.
  final double speed;

  /// Where they met, in metres.
  final double x;

  /// See [x].
  final double y;

  /// The direction from the payload into what it hit, in radians.
  final double angleRad;

  @override
  String toString() => 'PayloadHit($tick, $payloadId, $other, $speed m/s)';
}

/// Payload [payloadId] was lost at ([x], [y]).
final class PayloadRemoved extends VisualEvent {
  /// Creates the event.
  const PayloadRemoved(
    super.tick,
    this.payloadId,
    this.how, {
    required this.x,
    required this.y,
  });

  /// The lost payload.
  final EntityId payloadId;

  /// What became of it.
  final PayloadEnd how;

  /// Where it was, in metres.
  final double x;

  /// See [x].
  final double y;

  @override
  String toString() => 'PayloadRemoved($tick, $payloadId, ${how.name})';
}

/// How a payload can be lost.
enum PayloadEnd {
  /// By a hazard or a blast.
  destroyed,

  /// It was a barrel and blew up.
  exploded,

  /// It left the level.
  outOfBounds,
}

/// Mechanism [mechanismId] did something.
final class MechanismActed extends VisualEvent {
  /// Creates the event.
  const MechanismActed(super.tick, this.mechanismId, this.act);

  /// The mechanism.
  final EntityId mechanismId;

  /// What it did.
  final MechanismAct act;

  @override
  String toString() => 'MechanismActed($tick, $mechanismId, ${act.name})';
}

/// What a mechanism can do.
enum MechanismAct {
  /// A lever tipped over.
  lever,

  /// A pressure plate went down or up.
  button,

  /// A linked machine (gate, platform, conveyor, cog) was switched.
  machine,

  /// A spring pad fired.
  spring,

  /// A platform or a branch gave way.
  gaveWay,
}

/// The attempt was decided.
final class AttemptEnded extends VisualEvent {
  /// Creates the event.
  const AttemptEnded(super.tick, {required this.won});

  /// Whether the player won.
  final bool won;

  @override
  String toString() => 'AttemptEnded($tick, won: $won)';
}
