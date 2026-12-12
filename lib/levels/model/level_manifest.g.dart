// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_manifest.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorldEntry _$WorldEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'name', 'theme', 'unlockStars', 'levels'],
  );
  return _WorldEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    theme: json['theme'] as String,
    unlockStars: (json['unlockStars'] as num).toInt(),
    levels: (json['levels'] as List<dynamic>).map((e) => e as String).toList(),
  );
}

Map<String, dynamic> _$WorldEntryToJson(_WorldEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'theme': instance.theme,
      'unlockStars': instance.unlockStars,
      'levels': instance.levels,
    };

_LevelManifest _$LevelManifestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['schemaVersion', 'worlds']);
  return _LevelManifest(
    schemaVersion: (json['schemaVersion'] as num).toInt(),
    worlds: (json['worlds'] as List<dynamic>)
        .map((e) => WorldEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$LevelManifestToJson(_LevelManifest instance) =>
    <String, dynamic>{
      'schemaVersion': instance.schemaVersion,
      'worlds': instance.worlds.map((e) => e.toJson()).toList(),
    };
