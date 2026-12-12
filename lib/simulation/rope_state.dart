/// Rope state types and the rope rules contract (ADR-0003,
/// docs/03-low-level-design.md §1.4).
library;

import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// The phase of the single rope.
enum RopePhase { idle, firing, retargeting, tethered, anchored, mechanism }

/// What the hook projectile hit.
enum HitKind { payload, anchor, handle, solid }

/// Why an attached rope was cut.
enum CutReason { hazard, payloadDestroyed, electricBarrier }

/// A hook hit reported by the hook projectile (ADR-0013).
@immutable
final class HitInfo {
  /// Creates a hit of [kind]; [id] is null only for [HitKind.solid].
  const HitInfo(this.kind, [this.id]);

  /// What was hit.
  final HitKind kind;

  /// The entity that was hit, or `null` for a solid.
  final EntityId? id;

  @override
  bool operator ==(Object other) =>
      other is HitInfo && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'Hit(${kind.name}${id == null ? '' : ':$id'})';
}

/// The state of the rope: its phase and what its two ends are attached to.
@immutable
final class RopeState {
  /// Creates a rope state.
  const RopeState({
    required this.phase,
    this.endA,
    this.endB,
    this.reeling = false,
  });

  /// The rope with nothing attached.
  static const idle = RopeState(phase: RopePhase.idle);

  /// The current phase.
  final RopePhase phase;

  /// The launcher or anchor end, when attached.
  final EntityRef? endA;

  /// The payload or mechanism-handle end, when attached.
  final EntityRef? endB;

  /// Whether the reel is pulling the rope in.
  final bool reeling;

  /// Whether the rope is attached at both ends.
  bool get isAttached =>
      phase == RopePhase.tethered ||
      phase == RopePhase.anchored ||
      phase == RopePhase.mechanism ||
      phase == RopePhase.retargeting;

  /// Returns a copy with the given fields replaced.
  RopeState copyWith({
    RopePhase? phase,
    EntityRef? endA,
    EntityRef? endB,
    bool? reeling,
  }) => RopeState(
    phase: phase ?? this.phase,
    endA: endA ?? this.endA,
    endB: endB ?? this.endB,
    reeling: reeling ?? this.reeling,
  );

  @override
  bool operator ==(Object other) =>
      other is RopeState &&
      other.phase == phase &&
      other.endA == endA &&
      other.endB == endB &&
      other.reeling == reeling;

  @override
  int get hashCode => Object.hash(phase, endA, endB, reeling);

  @override
  String toString() => 'Rope(${phase.name}, $endA-$endB, reeling: $reeling)';
}

/// A side effect the rope controller applies after a transition. Effects
/// run in list order.
@immutable
sealed class RopeEffect {
  const RopeEffect();
}

/// Spawns the hook projectile at the launcher, flying at [angleRad].
final class SpawnHook extends RopeEffect {
  /// Creates the effect.
  const SpawnHook(this.angleRad);

  /// The flight angle in radians.
  final double angleRad;

  @override
  bool operator ==(Object other) =>
      other is SpawnHook && other.angleRad == angleRad;

  @override
  int get hashCode => Object.hash(SpawnHook, angleRad);
}

/// Removes the hook projectile.
final class DespawnHook extends RopeEffect {
  /// Creates the effect.
  const DespawnHook();

  @override
  bool operator ==(Object other) => other is DespawnHook;

  @override
  int get hashCode => (DespawnHook).hashCode;
}

/// Creates the rope joint between [endA] and [endB], with the current
/// distance between them as its maximum length.
final class CreateJoint extends RopeEffect {
  /// Creates the effect.
  const CreateJoint(this.endA, this.endB);

  /// The launcher or anchor end.
  final EntityRef endA;

  /// The payload or handle end.
  final EntityRef endB;

  @override
  bool operator ==(Object other) =>
      other is CreateJoint && other.endA == endA && other.endB == endB;

  @override
  int get hashCode => Object.hash(CreateJoint, endA, endB);
}

/// Destroys the current rope joint.
final class DestroyJoint extends RopeEffect {
  /// Creates the effect.
  const DestroyJoint();

  @override
  bool operator ==(Object other) => other is DestroyJoint;

  @override
  int get hashCode => (DestroyJoint).hashCode;
}

/// Counts one move (every fire, hit or miss; ADR-0011).
final class CountMove extends RopeEffect {
  /// Creates the effect.
  const CountMove();

  @override
  bool operator ==(Object other) => other is CountMove;

  @override
  int get hashCode => (CountMove).hashCode;
}

/// Plays the sound effect [key] (for example `clink`, `miss`, `snap`).
final class PlaySfx extends RopeEffect {
  /// Creates the effect.
  const PlaySfx(this.key);

  /// The sound key.
  final String key;

  @override
  bool operator ==(Object other) => other is PlaySfx && other.key == key;

  @override
  int get hashCode => Object.hash(PlaySfx, key);
}

/// The result of feeding one event to the rope rules.
@immutable
final class RopeTransition {
  /// Creates a transition from [from] to [to] with [effects].
  const RopeTransition(this.from, this.to, [this.effects = const []]);

  /// A transition that changes nothing (an ignored event).
  const RopeTransition.none(RopeState state) : this(state, state);

  /// The state before the event.
  final RopeState from;

  /// The state after the event.
  final RopeState to;

  /// The side effects to apply, in order.
  final List<RopeEffect> effects;

  /// Whether the event changed nothing.
  bool get isNone => from == to && effects.isEmpty;

  @override
  String toString() => 'RopeTransition($from -> $to, $effects)';
}

/// The rope rules: pure transitions, one per event (implemented by
/// `RopeStateMachine` in WP A). Side effects are applied by the caller.
abstract interface class RopeRules {
  /// The current rope state.
  RopeState get state;

  /// Handles a fire, release or reel [command]; aim commands are ignored.
  RopeTransition onCommand(GameCommand command);

  /// Handles the hook projectile hitting something.
  RopeTransition onHookHit(HitInfo hit);

  /// Handles the hook reaching maximum range without a hit.
  RopeTransition onHookMissed();

  /// Handles the attached rope being cut.
  RopeTransition onRopeCut(CutReason reason);

  /// Returns to [RopeState.idle] for a new attempt.
  void reset();
}
