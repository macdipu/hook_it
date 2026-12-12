/// The win rules: settle timers and fail checks
/// (docs/03-low-level-design.md §1.5).
library;

import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/win_status.dart';

/// A payload and the target it rests in.
typedef _Pair = (EntityId payloadId, EntityId targetId);

/// Decides each tick whether the attempt is won, failed or still running.
///
/// A [DeliveryRequirement] is satisfied when a matching payload (by id, or
/// by a tag in [payloadTags]) has been inside the requirement's target with
/// a speed below [settleSpeed] for [settleTicks] consecutive ticks. The level
/// is [Won] on the first tick when every requirement is satisfied at once,
/// each by a different payload. Leaving the target, speeding up, or missing
/// from one tick's observations restarts that payload/target timer.
///
/// The attempt is [Failed] as soon as a payload in [requiredPayloads] is
/// destroyed or leaves the world. Destruction is reported before
/// out-of-bounds, and the lowest payload id first when several are lost in
/// the same tick. Fail checks run before win checks.
///
/// Once [Won] or [Failed], [update] keeps returning that status until
/// [reset]. With no requirements the level can never be won.
final class WinEvaluator implements WinRules {
  /// Creates an evaluator for [requirements].
  WinEvaluator(
    List<DeliveryRequirement> requirements, {
    required Set<EntityId> requiredPayloads,
    Map<EntityId, Set<String>> payloadTags = const {},
    this.settleTicks = kSettleTicks,
    this.settleSpeed = kSettleSpeed,
  }) : assert(settleTicks > 0, 'settleTicks must be positive'),
       requirements = List.unmodifiable(requirements),
       requiredPayloads = Set.unmodifiable(requiredPayloads),
       payloadTags = Map.unmodifiable(payloadTags);

  /// The deliveries that must all be settled at the same time.
  final List<DeliveryRequirement> requirements;

  /// The payloads whose loss fails the attempt.
  final Set<EntityId> requiredPayloads;

  /// The tags of each payload, for tag-based requirements.
  final Map<EntityId, Set<String>> payloadTags;

  /// The consecutive slow ticks a payload needs inside a target.
  final int settleTicks;

  /// The speed (m/s) a payload must stay below to count as settling.
  final double settleSpeed;

  /// Consecutive slow ticks per payload/target pair, as of the last update.
  Map<_Pair, int> _settled = {};

  WinStatus _status = const InProgress();

  /// The status returned by the last [update].
  WinStatus get status => _status;

  @override
  WinStatus update(
    int tick, {
    required Iterable<PayloadInTarget> inTargets,
    Set<EntityId> destroyed = const {},
    Set<EntityId> outOfBounds = const {},
  }) {
    if (_status is! InProgress) return _status;

    final failure =
        _firstLost(destroyed, FailReason.requiredPayloadDestroyed) ??
        _firstLost(outOfBounds, FailReason.outOfBounds);
    if (failure != null) {
      _settled = {};
      return _status = failure;
    }

    _settled = _advanceTimers(inTargets, {...destroyed, ...outOfBounds});
    if (_allSatisfied()) _status = Won(tick);
    return _status;
  }

  @override
  void reset() {
    _settled = {};
    _status = const InProgress();
  }

  Failed? _firstLost(Set<EntityId> lost, FailReason reason) {
    final ids = lost.where(requiredPayloads.contains).toList()..sort();
    return ids.isEmpty ? null : Failed(reason, ids.first);
  }

  /// Returns the new timers: one more tick for every pair seen slow this
  /// tick, and no entry for anything else.
  Map<_Pair, int> _advanceTimers(
    Iterable<PayloadInTarget> inTargets,
    Set<EntityId> lost,
  ) {
    final slow = <_Pair, bool>{};
    for (final PayloadInTarget(:payloadId, :targetId, :speed) in inTargets) {
      if (lost.contains(payloadId)) continue;
      final pair = (payloadId, targetId);
      slow[pair] = (slow[pair] ?? true) && speed < settleSpeed;
    }
    return {
      for (final MapEntry(key: pair, value: isSlow) in slow.entries)
        if (isSlow) pair: (_settled[pair] ?? 0) + 1,
    };
  }

  /// Whether every requirement can be given its own settled payload.
  bool _allSatisfied() {
    if (requirements.isEmpty) return false;
    final candidates = [
      for (final requirement in requirements)
        [
          for (final MapEntry(key: (payloadId, targetId), value: ticks)
              in _settled.entries)
            if (ticks >= settleTicks &&
                targetId == requirement.targetId &&
                _matches(requirement, payloadId))
              payloadId,
        ]..sort(),
    ];
    return _matchAll(candidates);
  }

  bool _matches(DeliveryRequirement requirement, EntityId payloadId) {
    final id = requirement.payloadId;
    if (id != null) return id == payloadId;
    return payloadTags[payloadId]?.contains(requirement.tag) ?? false;
  }

  /// Whether each requirement can be matched to a distinct payload from its
  /// [candidates] (bipartite matching by augmenting paths).
  static bool _matchAll(List<List<EntityId>> candidates) {
    final owner = <EntityId, int>{};

    bool assign(int requirement, Set<EntityId> visited) {
      for (final payload in candidates[requirement]) {
        if (!visited.add(payload)) continue;
        final current = owner[payload];
        if (current == null || assign(current, visited)) {
          owner[payload] = requirement;
          return true;
        }
      }
      return false;
    }

    for (var i = 0; i < candidates.length; i++) {
      if (!assign(i, {})) return false;
    }
    return true;
  }
}
