import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_effect_runner.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/game/tick_rules.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/rope_state.dart';

/// Debug tick rules for the sandbox: commands → rope rules → hook and rope.
///
/// A sketch of WP F's `SimulationRules` with only the rope parts, so the
/// core loop can be felt before the real rules exist.
class SandboxRules implements TickRules {
  /// Creates rules driving [hook] and [rope] through [ropeRules].
  SandboxRules({
    required this.ropeRules,
    required this.hook,
    required this.rope,
    required this.effects,
    this.brokenBranches,
  });

  /// The rope rules.
  final RopeRules ropeRules;

  /// The hook projectile.
  final HookProjectile hook;

  /// The rope joint owner.
  final RopeController rope;

  /// Applies rope effects.
  final RopeEffectRunner effects;

  /// The branches that snapped in this tick (from the world rules, which
  /// run first); a rope hanging from one is cut (ADR-0020).
  final List<String> Function()? brokenBranches;

  final List<GameCommand> _queue = [];

  /// Moves counted so far (one per fire, hit or miss).
  int moves = 0;

  /// Queues [command] for its tick.
  void enqueue(GameCommand command) => _queue.add(command);

  @override
  void applyCommands(int tick) {
    final due = _queue.where((c) => c.tick <= tick).toList();
    _queue.removeWhere((c) => c.tick <= tick);
    for (final command in due) {
      _run(ropeRules.onCommand(command));
    }
  }

  @override
  void preStep(int tick) {
    switch (hook.preStep(tick)) {
      case HookHit(:final hit):
        _run(ropeRules.onHookHit(hit));
      case HookMissed():
        _run(ropeRules.onHookMissed());
      case HookFlying() || null:
        break;
    }
    rope.tickReel();
  }

  @override
  void postStep(int tick) {
    final broken = brokenBranches?.call() ?? const [];
    if (ropeRules.state.isAttached &&
        SimulationRules.ropeHangsFromAny(ropeRules.state, broken)) {
      _run(ropeRules.onRopeCut(CutReason.payloadDestroyed));
      return;
    }
    if (!rope.isAttached && ropeRules.state.isAttached) {
      // An end body was destroyed; Box2D freed the joint with it.
      _run(ropeRules.onRopeCut(CutReason.payloadDestroyed));
      return;
    }
    if (rope.findCutter() != null) {
      _run(ropeRules.onRopeCut(CutReason.hazard));
    }
  }

  void _run(RopeTransition t) {
    if (t.effects.any((e) => e is CountMove)) moves++;
    effects.run(t);
  }

  /// Clears queued commands and the rope for a new attempt.
  void reset() {
    _queue.clear();
    ropeRules.reset();
    hook.despawn();
    rope.detach();
    moves = 0;
  }
}
