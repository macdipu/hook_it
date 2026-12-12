/// Events the game emits to the app layer (docs/03-low-level-design.md §4.1).
library;

import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:meta/meta.dart';

/// Something the app layer may react to; delivered to `GameplayBloc`.
@immutable
sealed class GameEvent {
  const GameEvent();
}

/// The aim line moved.
final class AimChanged extends GameEvent {
  /// Creates the event.
  const AimChanged(this.angleRad, {this.snapTarget});

  /// The aim angle in radians.
  final double angleRad;

  /// The anchor or payload the aim snapped to, if any.
  final EntityId? snapTarget;
}

/// The rope changed phase.
final class RopeChanged extends GameEvent {
  /// Creates the event.
  const RopeChanged(this.phase);

  /// The new phase.
  final RopePhase phase;
}

/// A fire command counted as a move.
final class MoveMade extends GameEvent {
  /// Creates the event.
  const MoveMade(this.moves);

  /// Moves made in this attempt so far.
  final int moves;
}

/// A gear was collected.
final class GearCollected extends GameEvent {
  /// Creates the event.
  const GearCollected(this.collected, this.total);

  /// Gears collected in this attempt so far.
  final int collected;

  /// Gears in the level.
  final int total;
}

/// A payload was destroyed or left the world.
final class PayloadLost extends GameEvent {
  /// Creates the event.
  const PayloadLost(this.payloadId, this.reason);

  /// The lost payload.
  final EntityId payloadId;

  /// How it was lost.
  final FailReason reason;
}

/// The level was won.
final class LevelWon extends GameEvent {
  /// Creates the event.
  const LevelWon({
    required this.moves,
    required this.gears,
    required this.tick,
  });

  /// Moves used.
  final int moves;

  /// Gears collected.
  final int gears;

  /// The winning tick.
  final int tick;
}

/// The attempt failed (a required payload was lost); auto-reset follows.
final class LevelFailed extends GameEvent {
  /// Creates the event.
  const LevelFailed(this.reason, this.payloadId);

  /// Why it failed.
  final FailReason reason;

  /// The payload that was lost.
  final EntityId payloadId;
}

/// The level was rebuilt for a new attempt.
final class LevelReset extends GameEvent {
  /// Creates the event.
  const LevelReset();
}
