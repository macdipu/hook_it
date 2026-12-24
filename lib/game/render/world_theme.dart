import 'dart:ui';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/levels/model/level_manifest.dart';

/// The look of a world (docs/08-art-and-audio.md §4): its background, its
/// letterbox colour and the extra atlas it loads.
///
/// Visual only. The theme is picked from the level's world and never
/// changes physics, rules or replays.
enum WorldTheme {
  /// World 1, the workshop: the common atlas and the plain dark backdrop.
  workshop,

  /// World 2, the forest: sunlit treetops, the `w2_forest` atlas.
  forest,

  /// World 3, the factory: steel haze, copper and steam, the
  /// `w3_factory` atlas.
  factory;

  /// The world-specific atlas loaded next to the common one, or `null`.
  String? get atlas => switch (this) {
    forest => kForestAtlas,
    factory => kFactoryAtlas,
    workshop => null,
  };

  /// Whether a background is drawn behind the level (otherwise only the
  /// game's background colour shows, as in World 1).
  bool get hasBackground => this != workshop;

  /// The colour around and behind the level.
  Color get letterboxColor => switch (this) {
    forest => kForestLetterboxColor,
    factory => kFactoryLetterboxColor,
    workshop => kWorkshopLetterboxColor,
  };

  /// The theme called [name] (a manifest `theme` value), or `null` when
  /// the name is unknown.
  static WorldTheme? byName(String name) => values.asNameMap()[name];
}

/// The theme of each world id, as in `assets/levels/manifest.json`; used
/// when the game has no manifest at hand.
const Map<String, WorldTheme> kDefaultWorldThemes = {
  'w1': WorldTheme.workshop,
  'w2': WorldTheme.forest,
  'w3': WorldTheme.factory,
};

/// Picks the theme of a level: level id prefix → manifest world → `theme`.
///
/// [worldId] wins when given (`LevelDefinition.worldId`); otherwise the
/// world is the part of [levelId] before the first `_` (`w2_003` → `w2`).
/// The world's `theme` comes from [manifest] when given and known, else
/// from [kDefaultWorldThemes]. Anything unknown is drawn as the
/// [WorldTheme.workshop].
WorldTheme resolveWorldTheme({
  required String levelId,
  String? worldId,
  LevelManifest? manifest,
}) {
  final world = (worldId == null || worldId.isEmpty)
      ? levelId.split('_').first
      : worldId;
  if (manifest != null) {
    for (final entry in manifest.worlds) {
      if (entry.id != world) continue;
      final theme = WorldTheme.byName(entry.theme);
      if (theme != null) return theme;
    }
  }
  return kDefaultWorldThemes[world] ?? WorldTheme.workshop;
}
