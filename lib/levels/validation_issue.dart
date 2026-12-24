import 'package:meta/meta.dart';

/// How serious a [ValidationIssue] is.
enum IssueSeverity {
  /// Blocks loading in the game and fails `tool/validate_levels.dart`.
  error,

  /// Reported, but the level still loads.
  warning,
}

/// The validation rule codes (docs/05-level-format-spec.md §4).
abstract final class LevelIssueCode {
  /// The file can't be read, isn't JSON, or doesn't match the schema
  /// (wrong types, unknown keys, missing required fields). Not in the
  /// docs/05 table; the parser and loaders report it.
  static const fileFormat = 'L000';

  /// `schemaVersion` is not supported.
  static const schemaVersion = 'L001';

  /// An id is used by more than one entity.
  static const duplicateId = 'L002';

  /// A delivery or a target's `accepts` names a missing payload, target or
  /// tag.
  static const badReference = 'L003';

  /// An entity point lies outside the world bounds.
  static const outOfBounds = 'L004';

  /// The launcher is inside a solid.
  static const launcherInSolid = 'L005';

  /// A polygon is not convex, not clockwise, or has a bad vertex count.
  static const badPolygon = 'L006';

  /// `stars.maxMoves` is below 1.
  static const maxMoves = 'L007';

  /// A mechanism link targets a missing mechanism.
  static const badLink = 'L008';

  /// The level has no solution file (replay lane).
  static const missingSolution = 'L009';

  /// Replaying the solution does not win (replay lane).
  static const solutionFails = 'L010';

  /// An object is smaller than the smallest stable body size.
  static const tooSmall = 'L011';

  /// The level has too many dynamic bodies.
  static const tooManyBodies = 'L012';

  /// A mechanism field is out of its valid range (World 2 and 3
  /// kinds): a non-positive size, length, stiffness, break force, ratio,
  /// travel or radius, a negative fall delay or damping, or a bad tooth
  /// count.
  static const badValue = 'L013';

  /// A cog's tooth tips move too fast for reliable collisions.
  static const tooFast = 'L014';
}

/// One problem found in a level or manifest file.
@immutable
final class ValidationIssue {
  /// Creates an issue.
  const ValidationIssue(
    this.code,
    this.message, {
    this.severity = IssueSeverity.error,
    this.entityId,
  });

  /// Creates a warning.
  const ValidationIssue.warning(this.code, this.message, {this.entityId})
    : severity = IssueSeverity.warning;

  /// The rule code, one of [LevelIssueCode].
  final String code;

  /// Whether this blocks loading.
  final IssueSeverity severity;

  /// A human-readable description.
  final String message;

  /// The id of the entity at fault, when there is one.
  final String? entityId;

  /// Whether [severity] is [IssueSeverity.error].
  bool get isError => severity == IssueSeverity.error;

  @override
  bool operator ==(Object other) =>
      other is ValidationIssue &&
      other.code == code &&
      other.severity == severity &&
      other.message == message &&
      other.entityId == entityId;

  @override
  int get hashCode => Object.hash(code, severity, message, entityId);

  /// Formats the issue as `CODE severity [entityId] message`.
  @override
  String toString() {
    final entity = entityId == null ? '' : '[$entityId] ';
    return '$code ${severity.name} $entity$message';
  }
}
