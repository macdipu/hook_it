// PLACEHOLDER (WP E): replaced by WP B's `AssetLevelRepository` at
// integration. Remove this file then.
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';

/// A [LevelRepository] stand-in until WP B lands.
///
/// Serves the docs/05-level-format-spec.md §1 worlds with no levels;
/// [load] always fails, which the gameplay screen shows as an error.
class PlaceholderLevelRepository implements LevelRepository {
  /// Creates the placeholder.
  const PlaceholderLevelRepository();

  @override
  Future<LevelManifest> manifest() async => const LevelManifest(
    schemaVersion: 1,
    worlds: [
      WorldEntry(
        id: 'w1',
        name: 'Workshop',
        theme: 'workshop',
        unlockStars: 0,
        levels: [],
      ),
      WorldEntry(
        id: 'w2',
        name: 'Forest',
        theme: 'forest',
        unlockStars: 20,
        levels: [],
      ),
      WorldEntry(
        id: 'w3',
        name: 'Factory',
        theme: 'factory',
        unlockStars: 45,
        levels: [],
      ),
    ],
  );

  @override
  Future<LevelDefinition> load(String levelId) =>
      Future.error(StateError('No levels are bundled yet ($levelId).'));

  @override
  Future<Map<String, dynamic>?> loadSolution(String levelId) async => null;
}
