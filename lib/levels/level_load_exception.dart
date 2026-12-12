import 'package:hook_it/levels/validation_issue.dart';

/// Thrown when a level or manifest can't be read, migrated or validated.
///
/// [issues] lists every problem found; it may include warnings next to the
/// errors that caused the failure.
final class LevelLoadException implements Exception {
  /// Creates an exception for [source] (a level id or asset path).
  LevelLoadException(this.source, List<ValidationIssue> issues)
    : issues = List.unmodifiable(issues);

  /// Creates an exception holding a single error.
  LevelLoadException.single(this.source, String code, String message)
    : issues = List.unmodifiable([ValidationIssue(code, message)]);

  /// The level id or asset path that failed.
  final String source;

  /// The problems found.
  final List<ValidationIssue> issues;

  /// The issues that are errors.
  Iterable<ValidationIssue> get errors => issues.where((i) => i.isError);

  @override
  String toString() => 'LevelLoadException($source):\n  ${issues.join('\n  ')}';
}
