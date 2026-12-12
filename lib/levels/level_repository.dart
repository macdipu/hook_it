import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';

/// Loads levels, the manifest and solution files
/// (docs/03-low-level-design.md §3.2–3.3). Implemented over assets in WP B.
abstract interface class LevelRepository {
  /// Loads the manifest.
  Future<LevelManifest> manifest();

  /// Loads, migrates and validates the level [levelId].
  ///
  /// Throws a `LevelLoadException` (WP B) when the file is missing or has
  /// validation errors.
  Future<LevelDefinition> load(String levelId);

  /// Loads the raw solution JSON of [levelId] (docs/05 §6), or `null` when
  /// the level has none. Parsed by `CommandLog.fromJson` (WP A).
  Future<Map<String, dynamic>?> loadSolution(String levelId);
}
