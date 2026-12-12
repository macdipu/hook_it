/// Tick-stamped player commands (ADR-0007, docs/03-low-level-design.md §1.2).
library;

import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:meta/meta.dart';

/// Rounds [angleRad] to the [kAngleQuantum] grid, so live play and replays
/// apply exactly the same angle.
double quantiseAngle(double angleRad) =>
    (angleRad / kAngleQuantum).round() * kAngleQuantum;

/// A player action, applied at the start of [tick] before physics steps.
///
/// Gestures are always scheduled for the next tick (`current + 1`).
@immutable
sealed class GameCommand {
  const GameCommand(this.tick);

  /// The tick at which the command is applied.
  final int tick;
}

/// Moves the aim line; cosmetic, so it is never recorded in the command log.
final class AimCommand extends GameCommand {
  /// Creates an aim at [angleRad], applied at [tick].
  const AimCommand(super.tick, this.angleRad);

  /// The aim angle in radians (0 = +x, positive = clockwise).
  final double angleRad;

  @override
  bool operator ==(Object other) =>
      other is AimCommand && other.tick == tick && other.angleRad == angleRad;

  @override
  int get hashCode => Object.hash(AimCommand, tick, angleRad);

  @override
  String toString() => 'Aim(t$tick, $angleRad)';
}

/// Fires the hook; one move (ADR-0011).
final class FireCommand extends GameCommand {
  /// Creates a fire command at [tick]; [angleRad] must already be quantised
  /// with [quantiseAngle].
  const FireCommand(super.tick, this.angleRad);

  /// The fire angle in radians, quantised to [kAngleQuantum].
  final double angleRad;

  @override
  bool operator ==(Object other) =>
      other is FireCommand && other.tick == tick && other.angleRad == angleRad;

  @override
  int get hashCode => Object.hash(FireCommand, tick, angleRad);

  @override
  String toString() => 'Fire(t$tick, $angleRad)';
}

/// Releases the rope; the payload keeps its velocity.
final class ReleaseCommand extends GameCommand {
  /// Creates a release at [tick].
  const ReleaseCommand(super.tick);

  @override
  bool operator ==(Object other) =>
      other is ReleaseCommand && other.tick == tick;

  @override
  int get hashCode => Object.hash(ReleaseCommand, tick);

  @override
  String toString() => 'Release(t$tick)';
}

/// Starts reeling the rope in.
final class ReelStartCommand extends GameCommand {
  /// Creates a reel start at [tick].
  const ReelStartCommand(super.tick);

  @override
  bool operator ==(Object other) =>
      other is ReelStartCommand && other.tick == tick;

  @override
  int get hashCode => Object.hash(ReelStartCommand, tick);

  @override
  String toString() => 'ReelStart(t$tick)';
}

/// Stops reeling.
final class ReelStopCommand extends GameCommand {
  /// Creates a reel stop at [tick].
  const ReelStopCommand(super.tick);

  @override
  bool operator ==(Object other) =>
      other is ReelStopCommand && other.tick == tick;

  @override
  int get hashCode => Object.hash(ReelStopCommand, tick);

  @override
  String toString() => 'ReelStop(t$tick)';
}
