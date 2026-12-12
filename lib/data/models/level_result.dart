import 'package:freezed_annotation/freezed_annotation.dart';

part 'level_result.freezed.dart';
part 'level_result.g.dart';

/// The best result for one level (docs/03-low-level-design.md §4.3).
@freezed
abstract class LevelResult with _$LevelResult {
  /// Creates a level result.
  const factory LevelResult({
    required String levelId,
    required int stars,
    required int bestMoves,
    required bool allGears,
    required DateTime completedAt,
  }) = _LevelResult;

  /// Reads a level result from JSON.
  factory LevelResult.fromJson(Map<String, dynamic> json) =>
      _$LevelResultFromJson(json);
}
