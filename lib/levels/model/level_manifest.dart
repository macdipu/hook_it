import 'package:freezed_annotation/freezed_annotation.dart';

part 'level_manifest.freezed.dart';
part 'level_manifest.g.dart';

/// One world in the manifest (docs/05-level-format-spec.md §1).
@freezed
abstract class WorldEntry with _$WorldEntry {
  /// Creates a world entry.
  const factory WorldEntry({
    required String id,
    required String name,
    required String theme,
    required int unlockStars,
    required List<String> levels,
  }) = _WorldEntry;

  /// Reads a world entry from JSON.
  factory WorldEntry.fromJson(Map<String, dynamic> json) =>
      _$WorldEntryFromJson(json);
}

/// `assets/levels/manifest.json`: world order, level order and unlocks.
@freezed
abstract class LevelManifest with _$LevelManifest {
  /// Creates a manifest.
  const factory LevelManifest({
    required int schemaVersion,
    required List<WorldEntry> worlds,
  }) = _LevelManifest;

  /// Reads a manifest from JSON.
  factory LevelManifest.fromJson(Map<String, dynamic> json) =>
      _$LevelManifestFromJson(json);
}
