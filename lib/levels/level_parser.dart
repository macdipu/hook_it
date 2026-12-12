import 'dart:convert';

import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/validation_issue.dart';

/// One schema migration step: turns the JSON of version `n` into the JSON
/// of version `n + 1` (docs/05-level-format-spec.md §5).
///
/// The step doesn't need to update `schemaVersion`; the parser does.
typedef LevelMigration = Map<String, dynamic> Function(
  Map<String, dynamic> json,
);

/// The migration steps of this build, keyed by the version they migrate
/// *from*: entry `n` is `migrate_v{n}_to_v{n+1}`.
///
/// Empty while [kLevelSchemaVersion] is 1. When the schema changes, bump
/// [kLevelSchemaVersion] and add the step here.
const Map<int, LevelMigration> kLevelMigrations = {};

/// Reads level and manifest JSON into models (docs/03-low-level-design.md
/// §3.2).
///
/// Pure Dart, so `tool/validate_levels.dart` can use it. The parser
/// migrates old files but doesn't validate their content; run
/// `LevelValidator` on the result. Angles stay in degrees, as in the file;
/// the level factory converts them to radians.
final class LevelParser {
  /// Creates a parser that migrates up to [currentVersion] with
  /// [migrations].
  const LevelParser({
    this.migrations = kLevelMigrations,
    this.currentVersion = kLevelSchemaVersion,
  });

  /// The migration steps, keyed by source version.
  final Map<int, LevelMigration> migrations;

  /// The schema version the models read.
  final int currentVersion;

  /// Parses the level file text [source].
  ///
  /// Throws a [LevelLoadException] with an `L000` issue when [source] isn't
  /// a JSON object or doesn't match the schema, and with an `L001` issue
  /// when its `schemaVersion` isn't supported.
  LevelDefinition parse(String source, {String name = 'level'}) =>
      parseJson(_decodeObject(source, name), name: name);

  /// Migrates and reads an already decoded level [json].
  ///
  /// Throws like [parse].
  LevelDefinition parseJson(
    Map<String, dynamic> json, {
    String name = 'level',
  }) {
    final migrated = migrate(json, name: name);
    return _read(name, () => LevelDefinition.fromJson(migrated));
  }

  /// Applies the migration steps to [json] until it reaches
  /// [currentVersion], and returns the migrated copy.
  ///
  /// Throws a [LevelLoadException] with an `L001` issue when the version is
  /// missing, newer than [currentVersion], or has no migration path.
  Map<String, dynamic> migrate(
    Map<String, dynamic> json, {
    String name = 'level',
  }) {
    final version = json['schemaVersion'];
    if (version is! int || version < 1 || version > currentVersion) {
      throw LevelLoadException.single(
        name,
        LevelIssueCode.schemaVersion,
        'Unsupported schemaVersion $version '
        '(this build reads 1..$currentVersion)',
      );
    }
    var result = Map<String, dynamic>.of(json);
    for (var v = version; v < currentVersion; v++) {
      final step = migrations[v];
      if (step == null) {
        throw LevelLoadException.single(
          name,
          LevelIssueCode.schemaVersion,
          'No migration from schemaVersion $v to ${v + 1}',
        );
      }
      result = Map<String, dynamic>.of(step(result))..['schemaVersion'] = v + 1;
    }
    return result;
  }

  /// Parses the manifest text [source].
  ///
  /// Throws a [LevelLoadException] with an `L000` issue on malformed JSON
  /// and an `L001` issue on an unsupported `schemaVersion`. Manifests have
  /// no migrations yet.
  LevelManifest parseManifest(String source, {String name = 'manifest'}) {
    final json = _decodeObject(source, name);
    final version = json['schemaVersion'];
    if (version != currentVersion) {
      throw LevelLoadException.single(
        name,
        LevelIssueCode.schemaVersion,
        'Unsupported manifest schemaVersion $version '
        '(this build reads $currentVersion)',
      );
    }
    return _read(name, () => LevelManifest.fromJson(json));
  }

  Map<String, dynamic> _decodeObject(String source, String name) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw LevelLoadException.single(
        name,
        LevelIssueCode.fileFormat,
        'Invalid JSON: ${e.message}',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw LevelLoadException.single(
        name,
        LevelIssueCode.fileFormat,
        'Expected a JSON object at the top level',
      );
    }
    return decoded;
  }

  /// Runs a generated `fromJson`, turning every shape error (unknown or
  /// missing keys, wrong types, bad enum values) into an `L000` issue.
  T _read<T>(String name, T Function() read) {
    try {
      return read();
    } on Exception catch (e) {
      throw _shapeError(name, e);
      // Generated fromJson code reports wrong types and unknown enum values
      // as TypeError and ArgumentError; they are data errors here.
      // ignore: avoid_catching_errors
    } on Error catch (e) {
      throw _shapeError(name, e);
    }
  }

  LevelLoadException _shapeError(String name, Object error) =>
      LevelLoadException.single(
        name,
        LevelIssueCode.fileFormat,
        'Does not match the schema: $error',
      );
}
