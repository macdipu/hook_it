/// Win and fail types and the win rules contract
/// (docs/03-low-level-design.md §1.5).
library;

import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// Why an attempt failed.
enum FailReason { requiredPayloadDestroyed, outOfBounds }

/// The outcome of the current attempt so far.
@immutable
sealed class WinStatus {
  const WinStatus();
}

/// The attempt is still running.
final class InProgress extends WinStatus {
  /// Creates the status.
  const InProgress();

  @override
  bool operator ==(Object other) => other is InProgress;

  @override
  int get hashCode => (InProgress).hashCode;
}

/// Every delivery settled at the same time; the level is won at [tick].
final class Won extends WinStatus {
  /// Creates the status.
  const Won(this.tick);

  /// The tick at which the last delivery finished settling.
  final int tick;

  @override
  bool operator ==(Object other) => other is Won && other.tick == tick;

  @override
  int get hashCode => Object.hash(Won, tick);
}

/// A required payload was lost.
final class Failed extends WinStatus {
  /// Creates the status.
  const Failed(this.reason, this.payloadId);

  /// Why the attempt failed.
  final FailReason reason;

  /// The payload that was lost.
  final EntityId payloadId;

  @override
  bool operator ==(Object other) =>
      other is Failed && other.reason == reason && other.payloadId == payloadId;

  @override
  int get hashCode => Object.hash(Failed, reason, payloadId);
}

/// One delivery a level requires: a payload (by id or by tag) resting in a
/// target (docs/05-level-format-spec.md §3.11).
@immutable
final class DeliveryRequirement {
  /// Creates a requirement for payload [payloadId] or any payload tagged
  /// [tag] (exactly one of them) to rest in [targetId].
  const DeliveryRequirement({required this.targetId, this.payloadId, this.tag})
    : assert(
        (payloadId == null) != (tag == null),
        'Give exactly one of payloadId or tag',
      );

  /// The target that must hold the payload.
  final EntityId targetId;

  /// The specific payload, or `null` when matching by [tag].
  final EntityId? payloadId;

  /// The payload tag, or `null` when matching by [payloadId].
  final String? tag;
}

/// A payload whose centre is inside a target sensor this tick.
@immutable
final class PayloadInTarget {
  /// Creates the observation.
  const PayloadInTarget({
    required this.payloadId,
    required this.targetId,
    required this.speed,
  });

  /// The payload inside the target.
  final EntityId payloadId;

  /// The target sensor it is inside.
  final EntityId targetId;

  /// The payload's linear speed in m/s (settles below `kSettleSpeed`).
  final double speed;
}

/// The win rules, run once per tick in `postStep` (implemented by
/// `WinEvaluator` in WP A).
abstract interface class WinRules {
  /// Updates the outcome for [tick].
  ///
  /// [inTargets] lists every payload whose centre is inside a target sensor;
  /// [destroyed] and [outOfBounds] list payloads lost this tick.
  WinStatus update(
    int tick, {
    required Iterable<PayloadInTarget> inTargets,
    Set<EntityId> destroyed = const {},
    Set<EntityId> outOfBounds = const {},
  });

  /// Clears all settle timers for a new attempt.
  void reset();
}
