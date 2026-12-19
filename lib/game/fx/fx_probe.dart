import 'package:flame/components.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/simulation/entity_ref.dart';

/// Read-only lookups for visual components (docs/08-art-and-audio.md §6).
///
/// What happens in a tick (fires, attaches, releases) reaches visual
/// components as visual events instead (`ListensToVisualEvents`,
/// ADR-0018); these lookups cover what is not an event: the aim line's
/// snap target, which follows the player's finger between ticks, and the
/// player's `reduceMotion` choice. Nothing here changes a body or the
/// rules, and nothing reads bloc state (AGENTS.md rule 5). Each returns a
/// neutral value when the component is not in a `HookItGame` level
/// (tests, previews).
abstract final class FxProbe {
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

  /// Whether the player asked for reduced motion
  /// (`GamePresentation.reduceMotion`); `false` outside a `HookItGame`.
  static bool reduceMotion(Component component) {
    final game = component.findGame();
    return game is HookItGame && game.presentation.reduceMotion;
  }
}
