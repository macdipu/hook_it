import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

/// Applies the side effects of a [RopeTransition] to the hook and the rope
/// joint (docs/03-low-level-design.md §1.4).
///
/// Call only inside a fixed tick. Effects that are not about the hook or the
/// joint (`CountMove`, `PlaySfx`) go to [onOtherEffect].
class RopeEffectRunner {
  /// Creates a runner for [rope] and [hook], firing from [launcherPivot].
  RopeEffectRunner({
    required this.rope,
    required this.hook,
    required Vector2 launcherPivot,
    required this.bodyOf,
    this.onOtherEffect,
  }) : launcherPivot = launcherPivot.clone();

  /// The rope joint owner.
  final RopeController rope;

  /// The hook projectile.
  final HookProjectile hook;

  /// Where the hook spawns, in metres.
  final Vector2 launcherPivot;

  /// Finds the body of a rope end; `null` if it no longer exists.
  final Body? Function(EntityRef ref) bodyOf;

  /// Receives `CountMove`, `PlaySfx` and any other effect.
  final void Function(RopeEffect effect)? onOtherEffect;

  /// Runs every effect of [transition] in order, then syncs reeling with
  /// the new state.
  void run(RopeTransition transition) {
    for (final effect in transition.effects) {
      switch (effect) {
        case SpawnHook(:final angleRad):
          hook.launch(launcherPivot, angleRad);
        case DespawnHook():
          hook.despawn();
        case CreateJoint(:final endA, :final endB):
          final a = bodyOf(endA);
          final b = bodyOf(endB);
          if (a != null && b != null) rope.attach(a, b);
        case DestroyJoint():
          rope.detach();
        case CountMove() || PlaySfx():
          onOtherEffect?.call(effect);
      }
    }
    rope.reeling = rope.isAttached && transition.to.reeling;
  }
}
