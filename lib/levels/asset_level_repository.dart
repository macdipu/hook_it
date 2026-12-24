import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/levels/level_validator.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/validation_issue.dart';

/// Asset key of the level manifest.
const String kLevelManifestAsset = 'assets/levels/manifest.json';

/// Folder of level files: `<folder>/<worldId>/<levelId>.json`.
const String kLevelsAssetDir = 'assets/levels';

/// Folder of solution files:
/// `<folder>/<worldId>/<levelId>.solution.json`.
const String kSolutionsAssetDir = 'assets/solutions';

/// Matches level ids of the form `w<world>_<nnn>` (docs/07 §7).
final RegExp _levelIdPattern = RegExp(r'^(w\d+)_\d+$');

/// A [LevelRepository] over Flutter assets (docs/03-low-level-design.md
/// §3.2–3.3).
///
/// Reads the manifest first and caches it. Level and solution files are
/// read lazily on request.
final class AssetLevelRepository implements LevelRepository {
  /// Creates a repository reading from [bundle] (default [rootBundle]).
  AssetLevelRepository({
    AssetBundle? bundle,
    this._parser = const LevelParser(),
    this._validator = const LevelValidator(),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final LevelParser _parser;
  final LevelValidator _validator;
  LevelManifest? _manifest;

  /// The manifest, once something has loaded it (loading a level does).
  LevelManifest? get loadedManifest => _manifest;

  /// Loads the manifest once; later calls return the cached result.
  ///
  /// Throws a [LevelLoadException] when the manifest is missing or
  /// malformed. A failed load isn't cached.
  @override
  Future<LevelManifest> manifest() async => _manifest ??= await _loadManifest();

  Future<LevelManifest> _loadManifest() async {
    final source = await _read(kLevelManifestAsset);
    if (source == null) {
      throw LevelLoadException.single(
        kLevelManifestAsset,
        LevelIssueCode.fileFormat,
        'Manifest not found',
      );
    }
    return _parser.parseManifest(source, name: kLevelManifestAsset);
  }

  /// Loads, migrates and validates [levelId].
  ///
  /// Throws a [LevelLoadException] when the level's world can't be
  /// resolved, the file is missing or malformed, its `id` differs from
  /// [levelId], or validation finds errors. Warnings don't block loading.
  @override
  Future<LevelDefinition> load(String levelId) async {
    final worldId = await _worldOf(levelId);
    final path = '$kLevelsAssetDir/$worldId/$levelId.json';
    final source = await _read(path);
    if (source == null) {
      throw LevelLoadException.single(
        levelId,
        LevelIssueCode.fileFormat,
        'Level file $path not found',
      );
    }
    final level = _parser.parse(source, name: levelId);
    final issues = [
      if (level.id != levelId)
        ValidationIssue(
          LevelIssueCode.fileFormat,
          'File $path has id "${level.id}"',
        ),
      ..._validator.validate(level),
    ];
    if (issues.any((i) => i.isError)) {
      throw LevelLoadException(levelId, issues);
    }
    return level;
  }

  /// Loads the raw solution JSON of [levelId], or `null` when there is no
  /// solution file.
  ///
  /// Throws a [LevelLoadException] when the file exists but isn't a JSON
  /// object.
  @override
  Future<Map<String, dynamic>?> loadSolution(String levelId) async {
    final worldId = await _worldOf(levelId);
    final path = '$kSolutionsAssetDir/$worldId/$levelId.solution.json';
    final source = await _read(path);
    if (source == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw LevelLoadException.single(
        path,
        LevelIssueCode.fileFormat,
        'Invalid JSON: ${e.message}',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw LevelLoadException.single(
        path,
        LevelIssueCode.fileFormat,
        'Expected a JSON object at the top level',
      );
    }
    return decoded;
  }

  /// The world of [levelId]: the manifest world listing it, else the
  /// `w<n>` prefix of the id.
  Future<String> _worldOf(String levelId) async {
    final manifest = await this.manifest();
    for (final world in manifest.worlds) {
      if (world.levels.contains(levelId)) return world.id;
    }
    final prefix = _levelIdPattern.firstMatch(levelId)?.group(1);
    if (prefix == null) {
      throw LevelLoadException.single(
        levelId,
        LevelIssueCode.fileFormat,
        'Level "$levelId" is not in the manifest and has no w<n>_ prefix',
      );
    }
    return prefix;
  }

  /// Reads [key] as a string, or returns `null` when the asset is missing.
  Future<String?> _read(String key) async {
    try {
      return await _bundle.loadString(key, cache: false);
    } on Object {
      // AssetBundle reports a missing asset with a FlutterError.
      return null;
    }
  }
}
