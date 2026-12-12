// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Settings _$SettingsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'sfxVolume',
      'musicVolume',
      'haptics',
      'reduceMotion',
      'leftHanded',
      'graphicsQuality',
      'languageCode',
      'schemaVersion',
    ],
  );
  return _Settings(
    sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 1,
    musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.8,
    haptics: json['haptics'] as bool? ?? true,
    reduceMotion: json['reduceMotion'] as bool? ?? false,
    leftHanded: json['leftHanded'] as bool? ?? false,
    graphicsQuality:
        $enumDecodeNullable(
          _$GraphicsQualityEnumMap,
          json['graphicsQuality'],
        ) ??
        GraphicsQuality.auto,
    languageCode: json['languageCode'] as String?,
    schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  );
}

Map<String, dynamic> _$SettingsToJson(_Settings instance) => <String, dynamic>{
  'sfxVolume': instance.sfxVolume,
  'musicVolume': instance.musicVolume,
  'haptics': instance.haptics,
  'reduceMotion': instance.reduceMotion,
  'leftHanded': instance.leftHanded,
  'graphicsQuality': _$GraphicsQualityEnumMap[instance.graphicsQuality]!,
  'languageCode': instance.languageCode,
  'schemaVersion': instance.schemaVersion,
};

const _$GraphicsQualityEnumMap = {
  GraphicsQuality.auto: 'auto',
  GraphicsQuality.low: 'low',
  GraphicsQuality.standard: 'standard',
  GraphicsQuality.high: 'high',
};
