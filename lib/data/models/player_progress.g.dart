// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CosmeticLoadout _$CosmeticLoadoutFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['hook', 'rope', 'launcher', 'outfit', 'deliveryEffect'],
  );
  return _CosmeticLoadout(
    hook: json['hook'] as String? ?? 'default',
    rope: json['rope'] as String? ?? 'default',
    launcher: json['launcher'] as String? ?? 'default',
    outfit: json['outfit'] as String? ?? 'default',
    deliveryEffect: json['deliveryEffect'] as String? ?? 'default',
  );
}

Map<String, dynamic> _$CosmeticLoadoutToJson(_CosmeticLoadout instance) =>
    <String, dynamic>{
      'hook': instance.hook,
      'rope': instance.rope,
      'launcher': instance.launcher,
      'outfit': instance.outfit,
      'deliveryEffect': instance.deliveryEffect,
    };

_PlayerProgress _$PlayerProgressFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'results',
      'coins',
      'ownedCosmetics',
      'loadout',
      'seenMechanics',
      'schemaVersion',
    ],
  );
  return _PlayerProgress(
    results:
        (json['results'] as Map<String, dynamic>?)?.map(
          (k, e) =>
              MapEntry(k, LevelResult.fromJson(e as Map<String, dynamic>)),
        ) ??
        const <String, LevelResult>{},
    coins: (json['coins'] as num?)?.toInt() ?? 0,
    ownedCosmetics:
        (json['ownedCosmetics'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toSet() ??
        const <String>{},
    loadout: json['loadout'] == null
        ? const CosmeticLoadout()
        : CosmeticLoadout.fromJson(json['loadout'] as Map<String, dynamic>),
    seenMechanics:
        (json['seenMechanics'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toSet() ??
        const <String>{},
    schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  );
}

Map<String, dynamic> _$PlayerProgressToJson(_PlayerProgress instance) =>
    <String, dynamic>{
      'results': instance.results.map((k, e) => MapEntry(k, e.toJson())),
      'coins': instance.coins,
      'ownedCosmetics': instance.ownedCosmetics.toList(),
      'loadout': instance.loadout.toJson(),
      'seenMechanics': instance.seenMechanics.toList(),
      'schemaVersion': instance.schemaVersion,
    };
