import 'package:flame/components.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

/// Read-only lookups that let visual components react to the game
/// without new hooks into the rules (docs/08-art-and-audio.md §6).
///
/// Every lookup only reads: the attempt's [SimulationRules] (move count,
/// rope state), the aim line's snap target, and the player's
/// `reduceMotion` choice. Nothing here changes a body or the rules, and
/// nothing reads bloc state (AGENTS.md rule 5). Each returns a neutral
/// value when the component is not in a `HookItGame` level (tests,
/// previews).
abstract final class FxProbe {
  /// The rules of the level [component] lives in, or `null`.
  static SimulationRules? rulesOf(Component component) {
    final rules = component.findParent<LevelWorld>()?.rules;
    return rules is SimulationRules ? rules : null;
  }

  /// Fires accepted so far in [component]'s attempt (one per fire or
  /// retarget, hit or miss; ADR-0011), or `null` outside a level.
  static int? movesOf(Component component) => rulesOf(component)?.moves;

  /// The rope's state in [component]'s attempt, or `null`.
  static RopeState? ropeStateOf(Component component) =>
      rulesOf(component)?.ropeState;

  /// What the aim line in [component]'s level snaps to now (while the
  /// player aims or a hint shows), or `null`.
  static EntityRef? aimSnapOf(Component component) {
    final world = component.findParent<LevelWorld>();
    if (world == null) return null;
    for (final child in world.children) {
      if (child is AimPreview) return child.trace?.snapTarget;
    }
    return null;
  }

  /// Whether [ref] is an end of the attached rope in [component]'s
  /// attempt.
  static bool isRopeEnd(Component component, EntityRef ref) {
    final s = ropeStateOf(component);
    return s != null && s.isAttached && (s.endA == ref || s.endB == ref);
  }

  /// Whether the player asked for reduced motion
  /// (`GamePresentation.reduceMotion`); `false` outside a `HookItGame`.
  static bool reduceMotion(Component component) {
    final game = component.findGame();
    return game is HookItGame && game.presentation.reduceMotion;
  }
}
