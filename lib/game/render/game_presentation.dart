import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_loadout.dart';
import 'package:meta/meta.dart';

export 'package:hook_it/game/render/game_loadout.dart';

/// The player's choices that change how the game looks, never how it plays.
///
/// Built by the app from the settings and the equipped cosmetics
/// (`lib/features/gameplay/game_presentation_mapping.dart`) and handed to
/// the game when its controller is created, then again on every change
/// ([GamePresentationTarget]). Only visual code reads it: physics, rules and
/// input never do, so replays are the same whatever the player picked
/// (AGENTS.md rules 1, 5).
@immutable
class GamePresentation {
  /// Creates a presentation; the defaults match a fresh install.
  const GamePresentation({
    this.artTier,
    this.deviceRamMb,
    this.reduceMotion = false,
    this.leftHanded = false,
    this.loadout = const GameLoadout(),
  });

  /// The atlas tier to load, or `null` to pick it from the screen density
  /// and RAM ([ArtTier.select]).
  final ArtTier? artTier;

  /// The device's physical RAM in megabytes, or `null` when unknown.
  /// On auto ([artTier] `null`) low-RAM devices cap the tier
  /// ([ArtTier.ramCap]).
  final int? deviceRamMb;

  /// Whether to leave out shake, hit-stop and large flashes
  /// (docs/06-controls-and-ux.md §3, docs/08-art-and-audio.md).
  final bool reduceMotion;

  /// Whether the HUD is mirrored for left-handed play.
  final bool leftHanded;

  /// The equipped cosmetics.
  final GameLoadout loadout;

  @override
  bool operator ==(Object other) =>
      other is GamePresentation &&
      other.artTier == artTier &&
      other.deviceRamMb == deviceRamMb &&
      other.reduceMotion == reduceMotion &&
      other.leftHanded == leftHanded &&
      other.loadout == loadout;

  @override
  int get hashCode =>
      Object.hash(artTier, deviceRamMb, reduceMotion, leftHanded, loadout);

  @override
  String toString() =>
      'GamePresentation(artTier: $artTier, deviceRamMb: $deviceRamMb, '
      'reduceMotion: $reduceMotion, '
      'leftHanded: $leftHanded, loadout: $loadout)';
}

/// A game controller that accepts presentation changes while a level runs.
///
/// Kept apart from the frozen `HookItGameController` contract; callers check
/// for it with `is`.
abstract interface class GamePresentationTarget {
  /// Applies [presentation] to the running game from the next frame.
  void applyPresentation(GamePresentation presentation);
}
