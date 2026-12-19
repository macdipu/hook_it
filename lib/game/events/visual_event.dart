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
