import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

/// A small stand-in for WP A's `RopeStateMachine`, for the sandbox only.
///
/// Follows the transition table in docs/03-low-level-design.md §1.4 closely
/// enough to feel the core loop. Replace with the real state machine once
/// it is merged.
class DebugRopeRules implements RopeRules {
  /// Creates rules for a rope fired from [launcher].
  DebugRopeRules(this.launcher);

  /// The launcher end of every new tether.
  final EntityRef launcher;

  RopeState _state = RopeState.idle;

  @override
  RopeState get state => _state;

  RopeTransition _go(RopeState to, [List<RopeEffect> effects = const []]) {
    final t = RopeTransition(_state, to, effects);
    _state = to;
    return t;
  }

  @override
  RopeTransition onCommand(GameCommand command) {
    final s = _state;
    switch (command) {
      case FireCommand(:final angleRad):
        if (s.phase == RopePhase.idle) {
          return _go(const RopeState(phase: RopePhase.firing), [
            SpawnHook(angleRad),
            const CountMove(),
          ]);
        }
        if (s.phase == RopePhase.tethered) {
          return _go(s.copyWith(phase: RopePhase.retargeting), [
            SpawnHook(angleRad),
            const CountMove(),
          ]);
        }
      case ReleaseCommand():
        if (s.isAttached && s.phase != RopePhase.retargeting) {
          return _go(RopeState.idle, [const DestroyJoint()]);
        }
      case ReelStartCommand():
        if (s.isAttached) return _go(s.copyWith(reeling: true));
      case ReelStopCommand():
        if (s.isAttached) return _go(s.copyWith(reeling: false));
      case AimCommand():
        break;
    }
    return RopeTransition.none(s);
  }

  @override
  RopeTransition onHookHit(HitInfo hit) {
    final s = _state;
    final id = hit.id;
    if (s.phase == RopePhase.firing) {
      return switch (hit.kind) {
        HitKind.payload => _tether(RopePhase.tethered, EntityKind.payload, id!),
        HitKind.handle => _tether(RopePhase.mechanism, EntityKind.handle, id!),
        HitKind.anchor => _go(RopeState.idle, [
          const DespawnHook(),
          const PlaySfx('clink'),
        ]),
        HitKind.solid => _go(RopeState.idle, [
          const DespawnHook(),
          const PlaySfx('miss'),
        ]),
      };
    }
    if (s.phase == RopePhase.retargeting) {
      final back = s.copyWith(phase: RopePhase.tethered);
      if (hit.kind == HitKind.anchor) {
        final anchor = EntityRef(EntityKind.anchor, id!);
        return _go(
          RopeState(phase: RopePhase.anchored, endA: anchor, endB: s.endB),
          [
            const DespawnHook(),
            const DestroyJoint(),
            CreateJoint(anchor, s.endB!),
          ],
        );
      }
      if (hit.kind == HitKind.payload && id != s.endB?.id) {
        final payload = EntityRef(EntityKind.payload, id!);
        return _go(
          RopeState(phase: RopePhase.tethered, endA: launcher, endB: payload),
          [
            const DespawnHook(),
            const DestroyJoint(),
            CreateJoint(launcher, payload),
          ],
        );
      }
      return _go(back, [const DespawnHook()]);
    }
    return RopeTransition.none(s);
  }

  RopeTransition _tether(RopePhase phase, EntityKind kind, EntityId id) {
    final end = EntityRef(kind, id);
    return _go(RopeState(phase: phase, endA: launcher, endB: end), [
      const DespawnHook(),
      CreateJoint(launcher, end),
    ]);
  }

  @override
  RopeTransition onHookMissed() {
    final s = _state;
    if (s.phase == RopePhase.firing) {
      return _go(RopeState.idle, [const DespawnHook(), const PlaySfx('miss')]);
    }
    if (s.phase == RopePhase.retargeting) {
      return _go(s.copyWith(phase: RopePhase.tethered), [const DespawnHook()]);
    }
    return RopeTransition.none(s);
  }

  @override
  RopeTransition onRopeCut(CutReason reason) {
    final s = _state;
    if (!s.isAttached) return RopeTransition.none(s);
    return _go(RopeState.idle, [
      if (s.phase == RopePhase.retargeting) const DespawnHook(),
      const DestroyJoint(),
      const PlaySfx('snap'),
    ]);
  }

  @override
  void reset() => _state = RopeState.idle;
}
