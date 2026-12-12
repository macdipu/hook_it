// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_definition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LevelDefinition _$LevelDefinitionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'schemaVersion',
      'id',
      'worldId',
      'index',
      'name',
      'world',
      'launcher',
      'stars',
      'payloads',
      'anchors',
      'targets',
      'solids',
      'mechanisms',
      'hazards',
      'zones',
      'gears',
      'deliveries',
      'tutorial',
    ],
  );
  return _LevelDefinition(
    schemaVersion: (json['schemaVersion'] as num).toInt(),
    id: json['id'] as String,
    worldId: json['worldId'] as String,
    index: (json['index'] as num).toInt(),
    name: json['name'] as String,
    world: WorldBounds.fromJson(json['world'] as Map<String, dynamic>),
    launcher: LauncherDef.fromJson(json['launcher'] as Map<String, dynamic>),
    stars: StarRules.fromJson(json['stars'] as Map<String, dynamic>),
    payloads:
        (json['payloads'] as List<dynamic>?)
            ?.map((e) => PayloadDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <PayloadDef>[],
    anchors:
        (json['anchors'] as List<dynamic>?)
            ?.map((e) => AnchorDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <AnchorDef>[],
    targets:
        (json['targets'] as List<dynamic>?)
            ?.map((e) => TargetDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <TargetDef>[],
    solids:
        (json['solids'] as List<dynamic>?)
            ?.map((e) => SolidDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <SolidDef>[],
    mechanisms:
        (json['mechanisms'] as List<dynamic>?)
            ?.map((e) => MechanismDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <MechanismDef>[],
    hazards:
        (json['hazards'] as List<dynamic>?)
            ?.map((e) => HazardDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <HazardDef>[],
    zones:
        (json['zones'] as List<dynamic>?)
            ?.map((e) => ZoneDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <ZoneDef>[],
    gears:
        (json['gears'] as List<dynamic>?)
            ?.map((e) => GearDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <GearDef>[],
    deliveries:
        (json['deliveries'] as List<dynamic>?)
            ?.map((e) => DeliveryDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <DeliveryDef>[],
    tutorial: json['tutorial'] == null
        ? null
        : TutorialDef.fromJson(json['tutorial'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$LevelDefinitionToJson(_LevelDefinition instance) =>
    <String, dynamic>{
      'schemaVersion': instance.schemaVersion,
      'id': instance.id,
      'worldId': instance.worldId,
      'index': instance.index,
      'name': instance.name,
      'world': instance.world.toJson(),
      'launcher': instance.launcher.toJson(),
      'stars': instance.stars.toJson(),
      'payloads': instance.payloads.map((e) => e.toJson()).toList(),
      'anchors': instance.anchors.map((e) => e.toJson()).toList(),
      'targets': instance.targets.map((e) => e.toJson()).toList(),
      'solids': instance.solids.map((e) => e.toJson()).toList(),
      'mechanisms': instance.mechanisms.map((e) => e.toJson()).toList(),
      'hazards': instance.hazards.map((e) => e.toJson()).toList(),
      'zones': instance.zones.map((e) => e.toJson()).toList(),
      'gears': instance.gears.map((e) => e.toJson()).toList(),
      'deliveries': instance.deliveries.map((e) => e.toJson()).toList(),
      'tutorial': instance.tutorial?.toJson(),
    };
