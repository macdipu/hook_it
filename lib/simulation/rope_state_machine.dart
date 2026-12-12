/// The rope rules as a pure state machine (ADR-0003,
/// docs/03-low-level-design.md §1.4).
library;

import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

/// The sound played when the hook hits an anchor with nothing to carry.
const String kSfxClink = 'clink';

/// The sound played when a hook fired from idle hits a solid or flies out
/// of range.
const String kSfxMiss = 'miss';

/// The sound played when an attached rope is cut.
const String kSfxSnap = 'snap';

/// The rope rules of docs/03-low-level-design.md §1.4, as pure transitions.
///
/// Every method returns a [RopeTransition] and updates [state]; it never
/// touches the physics world. The caller (the rope controller) applies the
/// returned effects in order. Events that do not apply to the current phase
/// return [RopeTransition.none].
///
/// Every accepted fire emits [CountMove] then [SpawnHook], whether it later
/// hits or misses (ADR-0011).
///
/// Decisions beyond the table in the docs:
///
/// * **Fire while attached.** Firing from `tethered`, `anchored` or
///   `mechanism` goes to `retargeting`; the rope keeps its ends while the
///   hook flies, and the phase to return to on a miss is remembered.
/// * **Retarget results.** Hitting an anchor from `tethered` or `anchored`
///   moves end A to that anchor (`anchored`); from `mechanism` it counts as
///   a miss, and so does hitting the anchor the rope already hangs from.
///   Hitting a payload other than the one held, from any attached phase,
///   releases the current end and tethers the new payload to the launcher.
///   Anything else (the held payload, a handle, a solid, out of range) is a
///   miss: the hook despawns and the previous phase is restored.
/// * **Fire while a hook is in flight** (`firing` or `retargeting`) is
///   ignored, as is every hook event outside those two phases.
/// * **Hook despawn.** Every hook hit despawns the hook projectile
///   ([DespawnHook]) before any joint effect.
/// * **Reeling** can change in `tethered`, `anchored`, `mechanism` and
///   `retargeting`, survives a retarget miss, and resets to `false` when the
///   rope retargets successfully, is released or is cut.
final class RopeStateMachine implements RopeRules {
  /// Creates the machine in [RopeState.idle], with ropes starting at
  /// [launcher].
  RopeStateMachine({
    this.launcher = const EntityRef(EntityKind.launcher, 'launcher'),
  });

  /// The launcher, end A of every rope that is not hung from an anchor.
  final EntityRef launcher;

  RopeState _state = RopeState.idle;

  /// The phase to restore when a retargeting hook misses.
  RopePhase _returnPhase = RopePhase.tethered;

  @override
  RopeState get state => _state;

  @override
  RopeTransition onCommand(GameCommand command) => switch (command) {
    AimCommand() => RopeTransition.none(_state),
    FireCommand(:final angleRad) => _fire(angleRad),
    ReleaseCommand() => _release(),
    ReelStartCommand() => _reel(reeling: true),
    ReelStopCommand() => _reel(reeling: false),
  };

  @override
  RopeTransition onHookHit(HitInfo hit) => switch (_state.phase) {
    RopePhase.firing => _firingHit(hit),
    RopePhase.retargeting => _retargetHit(hit),
    RopePhase.idle ||
    RopePhase.tethered ||
    RopePhase.anchored ||
    RopePhase.mechanism => RopeTransition.none(_state),
  };

  @override
  RopeTransition onHookMissed() => switch (_state.phase) {
    RopePhase.firing => _toIdle(const [DespawnHook(), PlaySfx(kSfxMiss)]),
    RopePhase.retargeting => _retargetMiss(),
    RopePhase.idle ||
    RopePhase.tethered ||
    RopePhase.anchored ||
    RopePhase.mechanism => RopeTransition.none(_state),
  };

  @override
  RopeTransition onRopeCut(CutReason reason) => switch (_state.phase) {
    RopePhase.tethered ||
    RopePhase.anchored ||
    RopePhase.mechanism => _toIdle(const [DestroyJoint(), PlaySfx(kSfxSnap)]),
    RopePhase.retargeting => _toIdle(const [
      DespawnHook(),
      DestroyJoint(),
      PlaySfx(kSfxSnap),
    ]),
    RopePhase.idle || RopePhase.firing => RopeTransition.none(_state),
  };

  @override
  void reset() {
    _state = RopeState.idle;
    _returnPhase = RopePhase.tethered;
  }

  RopeTransition _fire(double angleRad) {
    final effects = [const CountMove(), SpawnHook(angleRad)];
    switch (_state.phase) {
      case RopePhase.idle:
        return _go(const RopeState(phase: RopePhase.firing), effects);
      case RopePhase.tethered || RopePhase.anchored || RopePhase.mechanism:
        _returnPhase = _state.phase;
        return _go(_state.copyWith(phase: RopePhase.retargeting), effects);
      case RopePhase.firing || RopePhase.retargeting:
        return RopeTransition.none(_state);
    }
  }

  RopeTransition _release() => switch (_state.phase) {
    RopePhase.tethered ||
    RopePhase.anchored ||
    RopePhase.mechanism => _toIdle(const [DestroyJoint()]),
    RopePhase.retargeting => _toIdle(const [DespawnHook(), DestroyJoint()]),
    RopePhase.idle || RopePhase.firing => RopeTransition.none(_state),
  };

  RopeTransition _reel({required bool reeling}) {
    final canReel = switch (_state.phase) {
      RopePhase.tethered ||
      RopePhase.anchored ||
      RopePhase.mechanism ||
      RopePhase.retargeting => true,
      RopePhase.idle || RopePhase.firing => false,
    };
    if (!canReel || _state.reeling == reeling) {
      return RopeTransition.none(_state);
    }
    return _go(_state.copyWith(reeling: reeling), const []);
  }

  RopeTransition _firingHit(HitInfo hit) {
    switch (hit.kind) {
      case HitKind.payload || HitKind.handle:
        final end = _refOf(hit);
        final phase = hit.kind == HitKind.payload
            ? RopePhase.tethered
            : RopePhase.mechanism;
        return _go(RopeState(phase: phase, endA: launcher, endB: end), [
          const DespawnHook(),
          CreateJoint(launcher, end),
        ]);
      case HitKind.anchor:
        _refOf(hit);
        return _toIdle(const [DespawnHook(), PlaySfx(kSfxClink)]);
      case HitKind.solid:
        return _toIdle(const [DespawnHook(), PlaySfx(kSfxMiss)]);
    }
  }

  /// Moves the rope to a new end. A successful retarget builds a new rope,
  /// so reeling stops and the player must press reel again; a miss keeps
  /// the old rope and its reeling.
  RopeTransition _retargetHit(HitInfo hit) {
    final held = _state.endB;
    switch (hit.kind) {
      case HitKind.anchor
          when _returnPhase != RopePhase.mechanism && held != null:
        final anchor = _refOf(hit);
        if (anchor == _state.endA) return _retargetMiss();
        return _go(
          RopeState(phase: RopePhase.anchored, endA: anchor, endB: held),
          [
            const DespawnHook(),
            const DestroyJoint(),
            CreateJoint(anchor, held),
          ],
        );
      case HitKind.payload:
        final payload = _refOf(hit);
        if (payload == held) return _retargetMiss();
        return _go(
          RopeState(phase: RopePhase.tethered, endA: launcher, endB: payload),
          [
            const DespawnHook(),
            const DestroyJoint(),
            CreateJoint(launcher, payload),
          ],
        );
      case HitKind.anchor || HitKind.handle || HitKind.solid:
        return _retargetMiss();
    }
  }

  RopeTransition _retargetMiss() =>
      _go(_state.copyWith(phase: _returnPhase), const [DespawnHook()]);

  RopeTransition _toIdle(List<RopeEffect> effects) =>
      _go(RopeState.idle, effects);

  RopeTransition _go(RopeState to, List<RopeEffect> effects) {
    final transition = RopeTransition(_state, to, List.unmodifiable(effects));
    _state = to;
    return transition;
  }

  /// Returns the entity [hit] refers to.
  ///
  /// Throws an [ArgumentError] if a payload, anchor or handle hit has no id.
  static EntityRef _refOf(HitInfo hit) {
    final id = hit.id;
    if (id == null) {
      throw ArgumentError.value(hit, 'hit', 'A ${hit.kind.name} hit needs id');
    }
    final kind = switch (hit.kind) {
      HitKind.payload => EntityKind.payload,
      HitKind.anchor => EntityKind.anchor,
      HitKind.handle => EntityKind.handle,
      HitKind.solid => EntityKind.solid,
    };
    return EntityRef(kind, id);
  }
}
