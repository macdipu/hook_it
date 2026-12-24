import 'package:hook_it/core/constants/coach_constants.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';

/// What finishes a tutorial step (`until`, docs/05-level-format-spec.md
/// §3.13).
enum CoachSignal {
  /// The player is dragging an aim line.
  aimStarted,

  /// The hook caught something.
  ropeAttached,

  /// Reeling started.
  reelStarted,

  /// The rope hangs from an anchor.
  ropeAnchored,

  /// The rope was let go.
  ropeReleased,
}

/// Shows the player what to do: runs a level's tutorial steps and nudges
/// one who is stuck (docs/06-controls-and-ux.md §5).
///
/// One per attempt. It reads the rules and never changes them; the only
/// thing it can do to the game is hold the clock between two ticks
/// ([holdsAt]) and turn down a shot that would waste that wait ([accepts]).
class Coach {
  /// Creates a coach for one attempt. Tips go to [onTip].
  Coach({
    required this.steps,
    required this.entities,
    required this.rules,
    required this.isAiming,
    required this.onTip,
  });

  /// The level's tutorial; empty for most levels.
  final List<TutorialStepDef> steps;

  /// The entities of the attempt.
  final LevelEntities entities;

  /// The rules of the attempt.
  final SimulationRules rules;

  /// Whether a finger is aiming.
  final bool Function() isAiming;

  /// Receives the tip to show, or `null`.
  final void Function(CoachTip? tip) onTip;

  int _step = 0;
  bool _stepShown = false;
  bool _fired = false;
  int? _movesAtShot;
  double _idle = 0;
  CoachTip? _tip;
  RopePhase _phase = RopePhase.idle;

  /// The tip on show.
  CoachTip? get tip => _tip;

  /// The tick about to run; [SimulationRules.tick] is the last one begun.
  int get _nextTick => rules.tick + 1;

  TutorialStepDef? get _current => _step < steps.length ? steps[_step] : null;

  /// Whether the clock waits before [tick] runs: the current step says so
  /// (`showWhen.hold`) and the player has not fired yet.
  bool holdsAt(int tick) {
    final step = _current;
    if (step == null || _fired || rules.status is! InProgress) return false;
    final hold = step.showWhen?['hold'];
    return hold is num && tick >= hold;
  }

  /// Whether a shot that would hit [target] may be fired. While the clock
  /// is held only the highlighted entity will do: a miss would let the
  /// chance roll away.
  bool accepts(EntityRef? target) {
    final highlight = _current?.highlight;
    if (highlight == null || !holdsAt(_nextTick)) return true;
    return target?.id == highlight;
  }

  /// The player did something: any press, shot or reel.
  void onInput() => _idle = 0;

  /// The player fired.
  void onFired() {
    _fired = true;
    _movesAtShot = rules.moves;
    _idle = 0;
  }

  /// Looks at the game once per frame, [dt] seconds after the last one.
  void update(double dt) {
    if (rules.status is! InProgress) return _show(null);
    _followRope();
    final aiming = isAiming();
    if (aiming) {
      _signal(CoachSignal.aimStarted);
    } else if (_phase == RopePhase.idle &&
        !_shotPending &&
        _step > 0 &&
        _step < steps.length &&
        _untilOf(_step - 1) == _aim) {
      // Missed, or let go near the launcher: show how to aim again.
      _step--;
      _stepShown = false;
    }

    final step = _current;
    if (step != null) {
      _stepShown = _stepShown || _isDue(step);
      if (_stepShown) return _show(_tipOf(step));
    }
    final busy = aiming || _phase != RopePhase.idle;
    _idle = busy ? 0 : _idle + dt;
    final patience = rules.moves > 0
        ? kStuckAfterMoveSeconds
        : kStuckBeforeMoveSeconds;
    _show(_idle >= patience ? const CoachTip('stuck') : null);
  }

  /// Whether a shot waits for its tick: it counts as a move once it runs.
  bool get _shotPending => _movesAtShot == rules.moves;

  static const CoachSignal _aim = CoachSignal.aimStarted;

  void _followRope() {
    final state = rules.ropeState;
    if (state.reeling) _signal(CoachSignal.reelStarted);
    final before = _phase;
    final now = _phase = state.phase;
    if (before == now) return;
    switch (now) {
      case RopePhase.tethered || RopePhase.mechanism:
        _signal(CoachSignal.ropeAttached);
      case RopePhase.anchored:
        _signal(CoachSignal.ropeAnchored);
      case RopePhase.idle
          when before != RopePhase.firing && before != RopePhase.retargeting:
        _signal(CoachSignal.ropeReleased);
      case RopePhase.idle || RopePhase.firing || RopePhase.retargeting:
        break;
    }
  }

  /// Finishes the first open step waiting for [signal], and any before it:
  /// a player who is ahead of the tutorial is not held back. Aiming is
  /// repeated, so it only finishes the current step.
  void _signal(CoachSignal signal) {
    for (var i = _step; i < steps.length; i++) {
      if (_untilOf(i) == signal) {
        _step = i + 1;
        _stepShown = false;
        return;
      }
      if (signal == _aim) return;
    }
  }

  CoachSignal? _untilOf(int i) =>
      CoachSignal.values.asNameMap()[steps[i].until];

  bool _isDue(TutorialStepDef step) {
    final when = step.showWhen;
    if (when == null) return true;
    if (when['hold'] case final num tick when _nextTick < tick) return false;
    if (when['payloadAbove'] case [final String target, final num reach]) {
      return _hangsAbove(target, reach.toDouble());
    }
    return true;
  }

  /// Whether a required payload hangs nearly still within [reach] metres
  /// left or right of the middle of [targetId].
  bool _hangsAbove(EntityId targetId, double reach) {
    final target = entities.targets[targetId];
    if (target == null) return false;
    for (final payload in entities.payloads.values) {
      final body = payload.body;
      if (!body.isValid) continue;
      if ((body.position.x - target.def.position.x).abs() <= reach &&
          body.linearVelocity.length <= kCoachStillSpeed) {
        return true;
      }
    }
    return false;
  }

  CoachTip _tipOf(TutorialStepDef step) => CoachTip(
    step.text,
    highlight: step.highlight,
    gesture: switch (CoachSignal.values.asNameMap()[step.until]) {
      CoachSignal.aimStarted => CoachGesture.drag,
      // The finger is down already, or a ring has to be hit.
      CoachSignal.ropeAnchored => CoachGesture.drag,
      CoachSignal.reelStarted => CoachGesture.reel,
      CoachSignal.ropeReleased => CoachGesture.tap,
      CoachSignal.ropeAttached || null => CoachGesture.none,
    },
  );

  void _show(CoachTip? tip) {
    if (tip == _tip) return;
    _tip = tip;
    onTip(tip);
  }
}
