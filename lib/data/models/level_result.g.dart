// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LevelResult _$LevelResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'levelId',
      'stars',
      'bestMoves',
      'allGears',
      'completedAt',
    ],
  );
  return _LevelResult(
    levelId: json['levelId'] as String,
    stars: (json['stars'] as num).toInt(),
    bestMoves: (json['bestMoves'] as num).toInt(),
    allGears: json['allGears'] as bool,
    completedAt: DateTime.parse(json['completedAt'] as String),
  );
}

Map<String, dynamic> _$LevelResultToJson(_LevelResult instance) =>
    <String, dynamic>{
      'levelId': instance.levelId,
      'stars': instance.stars,
      'bestMoves': instance.bestMoves,
      'allGears': instance.allGears,
      'completedAt': instance.completedAt.toIso8601String(),
    };
