// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_defs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorldBounds _$WorldBoundsFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['width', 'height', 'gravity']);
  return _WorldBounds(
    width: (json['width'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    gravity: json['gravity'] == null
        ? const Vec2(0, 10)
        : Vec2.fromJson(json['gravity'] as List<dynamic>),
  );
}

Map<String, dynamic> _$WorldBoundsToJson(_WorldBounds instance) =>
    <String, dynamic>{
      'width': instance.width,
      'height': instance.height,
      'gravity': instance.gravity.toJson(),
    };

_LauncherDef _$LauncherDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['position', 'minAngle', 'maxAngle', 'hookType'],
  );
  return _LauncherDef(
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    minAngle: (json['minAngle'] as num?)?.toDouble() ?? -180,
    maxAngle: (json['maxAngle'] as num?)?.toDouble() ?? 0,
    hookType: json['hookType'] as String? ?? 'normal',
  );
}

Map<String, dynamic> _$LauncherDefToJson(_LauncherDef instance) =>
    <String, dynamic>{
      'position': instance.position.toJson(),
      'minAngle': instance.minAngle,
      'maxAngle': instance.maxAngle,
      'hookType': instance.hookType,
    };

_MovementDef _$MovementDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['path', 'period', 'mode', 'phase']);
  return _MovementDef(
    path: (json['path'] as List<dynamic>)
        .map((e) => Vec2.fromJson(e as List<dynamic>))
        .toList(),
    period: (json['period'] as num).toDouble(),
    mode:
        $enumDecodeNullable(_$MovementModeEnumMap, json['mode']) ??
        MovementMode.pingpong,
    phase: (json['phase'] as num?)?.toDouble() ?? 0,
  );
}

Map<String, dynamic> _$MovementDefToJson(_MovementDef instance) =>
    <String, dynamic>{
      'path': instance.path.map((e) => e.toJson()).toList(),
      'period': instance.period,
      'mode': _$MovementModeEnumMap[instance.mode]!,
      'phase': instance.phase,
    };

const _$MovementModeEnumMap = {
  MovementMode.loop: 'loop',
  MovementMode.pingpong: 'pingpong',
};

_PayloadDef _$PayloadDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'kind',
      'position',
      'angle',
      'tags',
      'required',
      'initialVelocity',
    ],
  );
  return _PayloadDef(
    id: json['id'] as String,
    kind: $enumDecode(_$PayloadKindEnumMap, json['kind']),
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
    tags:
        (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
        const <String>[],
    isRequired: json['required'] as bool? ?? true,
    initialVelocity: json['initialVelocity'] == null
        ? null
        : Vec2.fromJson(json['initialVelocity'] as List<dynamic>),
  );
}

Map<String, dynamic> _$PayloadDefToJson(_PayloadDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$PayloadKindEnumMap[instance.kind]!,
      'position': instance.position.toJson(),
      'angle': instance.angle,
      'tags': instance.tags,
      'required': instance.isRequired,
      'initialVelocity': instance.initialVelocity?.toJson(),
    };

const _$PayloadKindEnumMap = {
  PayloadKind.rubberBall: 'rubberBall',
  PayloadKind.ironBall: 'ironBall',
  PayloadKind.woodBox: 'woodBox',
  PayloadKind.balloon: 'balloon',
  PayloadKind.boomBarrel: 'boomBarrel',
  PayloadKind.iceBlock: 'iceBlock',
};

_AnchorDef _$AnchorDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['id', 'position', 'movement']);
  return _AnchorDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    movement: json['movement'] == null
        ? null
        : MovementDef.fromJson(json['movement'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AnchorDefToJson(_AnchorDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'movement': instance.movement?.toJson(),
    };

_TargetDef _$TargetDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'kind', 'position', 'size', 'accepts', 'angle'],
  );
  return _TargetDef(
    id: json['id'] as String,
    kind: $enumDecode(_$TargetKindEnumMap, json['kind']),
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    accepts: (json['accepts'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
  );
}

Map<String, dynamic> _$TargetDefToJson(_TargetDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$TargetKindEnumMap[instance.kind]!,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'accepts': instance.accepts,
      'angle': instance.angle,
    };

const _$TargetKindEnumMap = {
  TargetKind.basket: 'basket',
  TargetKind.pad: 'pad',
  TargetKind.pipe: 'pipe',
};

BoxSolidDef _$BoxSolidDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'angle', 'material', 'type'],
  );
  return BoxSolidDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
    material:
        $enumDecodeNullable(_$SolidMaterialEnumMap, json['material']) ??
        SolidMaterial.wood,
    $type: json['type'] as String?,
  );
}

Map<String, dynamic> _$BoxSolidDefToJson(BoxSolidDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'angle': instance.angle,
      'material': _$SolidMaterialEnumMap[instance.material]!,
      'type': instance.$type,
    };

const _$SolidMaterialEnumMap = {
  SolidMaterial.wood: 'wood',
  SolidMaterial.metal: 'metal',
  SolidMaterial.stone: 'stone',
  SolidMaterial.rubber: 'rubber',
  SolidMaterial.ice: 'ice',
};

CircleSolidDef _$CircleSolidDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'radius', 'material', 'type'],
  );
  return CircleSolidDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    radius: (json['radius'] as num).toDouble(),
    material:
        $enumDecodeNullable(_$SolidMaterialEnumMap, json['material']) ??
        SolidMaterial.wood,
    $type: json['type'] as String?,
  );
}

Map<String, dynamic> _$CircleSolidDefToJson(CircleSolidDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'radius': instance.radius,
      'material': _$SolidMaterialEnumMap[instance.material]!,
      'type': instance.$type,
    };

PolySolidDef _$PolySolidDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['id', 'points', 'material', 'type']);
  return PolySolidDef(
    id: json['id'] as String,
    points: (json['points'] as List<dynamic>)
        .map((e) => Vec2.fromJson(e as List<dynamic>))
        .toList(),
    material:
        $enumDecodeNullable(_$SolidMaterialEnumMap, json['material']) ??
        SolidMaterial.wood,
    $type: json['type'] as String?,
  );
}

Map<String, dynamic> _$PolySolidDefToJson(PolySolidDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'points': instance.points.map((e) => e.toJson()).toList(),
      'material': _$SolidMaterialEnumMap[instance.material]!,
      'type': instance.$type,
    };

ChainSolidDef _$ChainSolidDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['id', 'points', 'material', 'type']);
  return ChainSolidDef(
    id: json['id'] as String,
    points: (json['points'] as List<dynamic>)
        .map((e) => Vec2.fromJson(e as List<dynamic>))
        .toList(),
    material:
        $enumDecodeNullable(_$SolidMaterialEnumMap, json['material']) ??
        SolidMaterial.wood,
    $type: json['type'] as String?,
  );
}

Map<String, dynamic> _$ChainSolidDefToJson(ChainSolidDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'points': instance.points.map((e) => e.toJson()).toList(),
      'material': _$SolidMaterialEnumMap[instance.material]!,
      'type': instance.$type,
    };

_LinkDef _$LinkDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['targetId', 'action']);
  return _LinkDef(
    targetId: json['targetId'] as String,
    action: $enumDecode(_$LinkActionEnumMap, json['action']),
  );
}

Map<String, dynamic> _$LinkDefToJson(_LinkDef instance) => <String, dynamic>{
  'targetId': instance.targetId,
  'action': _$LinkActionEnumMap[instance.action]!,
};

const _$LinkActionEnumMap = {
  LinkAction.open: 'open',
  LinkAction.close: 'close',
  LinkAction.toggle: 'toggle',
  LinkAction.start: 'start',
  LinkAction.stop: 'stop',
};

_PulleyPlatformDef _$PulleyPlatformDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['position', 'size']);
  return _PulleyPlatformDef(
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
  );
}

Map<String, dynamic> _$PulleyPlatformDefToJson(_PulleyPlatformDef instance) =>
    <String, dynamic>{
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
    };

LeverDef _$LeverDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'handleLength',
      'restAngle',
      'triggerAngle',
      'links',
      'kind',
    ],
  );
  return LeverDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    handleLength: (json['handleLength'] as num).toDouble(),
    restAngle: (json['restAngle'] as num).toDouble(),
    triggerAngle: (json['triggerAngle'] as num).toDouble(),
    links:
        (json['links'] as List<dynamic>?)
            ?.map((e) => LinkDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <LinkDef>[],
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$LeverDefToJson(LeverDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'handleLength': instance.handleLength,
  'restAngle': instance.restAngle,
  'triggerAngle': instance.triggerAngle,
  'links': instance.links.map((e) => e.toJson()).toList(),
  'kind': instance.$type,
};

GateDef _$GateDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'size',
      'openOffset',
      'speed',
      'startsOpen',
      'kind',
    ],
  );
  return GateDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    openOffset: Vec2.fromJson(json['openOffset'] as List<dynamic>),
    speed: (json['speed'] as num).toDouble(),
    startsOpen: json['startsOpen'] as bool? ?? false,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$GateDefToJson(GateDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'size': instance.size.toJson(),
  'openOffset': instance.openOffset.toJson(),
  'speed': instance.speed,
  'startsOpen': instance.startsOpen,
  'kind': instance.$type,
};

PlatformDef _$PlatformDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'size',
      'movement',
      'triggered',
      'kind',
    ],
  );
  return PlatformDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    movement: MovementDef.fromJson(json['movement'] as Map<String, dynamic>),
    triggered: json['triggered'] as bool? ?? false,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$PlatformDefToJson(PlatformDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'movement': instance.movement.toJson(),
      'triggered': instance.triggered,
      'kind': instance.$type,
    };

PulleyDef _$PulleyDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'platformA',
      'platformB',
      'ratio',
      'travel',
      'kind',
    ],
  );
  return PulleyDef(
    id: json['id'] as String,
    platformA: PulleyPlatformDef.fromJson(
      json['platformA'] as Map<String, dynamic>,
    ),
    platformB: PulleyPlatformDef.fromJson(
      json['platformB'] as Map<String, dynamic>,
    ),
    ratio: (json['ratio'] as num?)?.toDouble() ?? 1,
    travel: (json['travel'] as num?)?.toDouble() ?? 2.0,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$PulleyDefToJson(PulleyDef instance) => <String, dynamic>{
  'id': instance.id,
  'platformA': instance.platformA.toJson(),
  'platformB': instance.platformB.toJson(),
  'ratio': instance.ratio,
  'travel': instance.travel,
  'kind': instance.$type,
};

SeesawDef _$SeesawDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'pivot', 'kind'],
  );
  return SeesawDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    pivot: Vec2.fromJson(json['pivot'] as List<dynamic>),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$SeesawDefToJson(SeesawDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'size': instance.size.toJson(),
  'pivot': instance.pivot.toJson(),
  'kind': instance.$type,
};

SpringDef _$SpringDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'power', 'angle', 'kind'],
  );
  return SpringDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    power: (json['power'] as num).toDouble(),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$SpringDefToJson(SpringDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'power': instance.power,
  'angle': instance.angle,
  'kind': instance.$type,
};

ButtonDef _$ButtonDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'size',
      'massThreshold',
      'links',
      'kind',
    ],
  );
  return ButtonDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    massThreshold: (json['massThreshold'] as num).toDouble(),
    links:
        (json['links'] as List<dynamic>?)
            ?.map((e) => LinkDef.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <LinkDef>[],
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$ButtonDefToJson(ButtonDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'size': instance.size.toJson(),
  'massThreshold': instance.massThreshold,
  'links': instance.links.map((e) => e.toJson()).toList(),
  'kind': instance.$type,
};

ConveyorDef _$ConveyorDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'speed', 'running', 'kind'],
  );
  return ConveyorDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    speed: (json['speed'] as num).toDouble(),
    running: json['running'] as bool? ?? true,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$ConveyorDefToJson(ConveyorDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'speed': instance.speed,
      'running': instance.running,
      'kind': instance.$type,
    };

CogDef _$CogDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'radius',
      'speed',
      'teeth',
      'running',
      'kind',
    ],
  );
  return CogDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    radius: (json['radius'] as num).toDouble(),
    speed: (json['speed'] as num).toDouble(),
    teeth: (json['teeth'] as num?)?.toInt() ?? 8,
    running: json['running'] as bool? ?? true,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$CogDefToJson(CogDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'radius': instance.radius,
  'speed': instance.speed,
  'teeth': instance.teeth,
  'running': instance.running,
  'kind': instance.$type,
};

FallingPlatformDef _$FallingPlatformDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'angle', 'fallDelay', 'kind'],
  );
  return FallingPlatformDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
    fallDelay: (json['fallDelay'] as num?)?.toDouble() ?? 1.0,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$FallingPlatformDefToJson(FallingPlatformDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'angle': instance.angle,
      'fallDelay': instance.fallDelay,
      'kind': instance.$type,
    };

BranchDef _$BranchDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'length',
      'angle',
      'stiffness',
      'damping',
      'breakForce',
      'kind',
    ],
  );
  return BranchDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    length: (json['length'] as num).toDouble(),
    angle: (json['angle'] as num).toDouble(),
    stiffness: (json['stiffness'] as num?)?.toDouble() ?? 2.0,
    damping: (json['damping'] as num?)?.toDouble() ?? 0.5,
    breakForce: (json['breakForce'] as num?)?.toDouble(),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$BranchDefToJson(BranchDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'length': instance.length,
  'angle': instance.angle,
  'stiffness': instance.stiffness,
  'damping': instance.damping,
  'breakForce': instance.breakForce,
  'kind': instance.$type,
};

SpikesDef _$SpikesDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'angle', 'kind'],
  );
  return SpikesDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    angle: (json['angle'] as num?)?.toDouble() ?? 0,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$SpikesDefToJson(SpikesDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'size': instance.size.toJson(),
  'angle': instance.angle,
  'kind': instance.$type,
};

SawDef _$SawDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'radius', 'movement', 'kind'],
  );
  return SawDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    radius: (json['radius'] as num).toDouble(),
    movement: json['movement'] == null
        ? null
        : MovementDef.fromJson(json['movement'] as Map<String, dynamic>),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$SawDefToJson(SawDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'radius': instance.radius,
  'movement': instance.movement?.toJson(),
  'kind': instance.$type,
};

FireDef _$FireDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['id', 'position', 'size', 'kind']);
  return FireDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$FireDefToJson(FireDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
  'size': instance.size.toJson(),
  'kind': instance.$type,
};

ElectricDef _$ElectricDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'from', 'to', 'period', 'onTicks', 'kind'],
  );
  return ElectricDef(
    id: json['id'] as String,
    from: Vec2.fromJson(json['from'] as List<dynamic>),
    to: Vec2.fromJson(json['to'] as List<dynamic>),
    period: (json['period'] as num?)?.toDouble(),
    onTicks: (json['onTicks'] as num?)?.toInt(),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$ElectricDefToJson(ElectricDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'from': instance.from.toJson(),
      'to': instance.to.toJson(),
      'period': instance.period,
      'onTicks': instance.onTicks,
      'kind': instance.$type,
    };

WaterZoneDef _$WaterZoneDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'drag', 'kind'],
  );
  return WaterZoneDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    drag: (json['drag'] as num?)?.toDouble() ?? 2,
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$WaterZoneDefToJson(WaterZoneDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'drag': instance.drag,
      'kind': instance.$type,
    };

WindZoneDef _$WindZoneDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'position',
      'size',
      'direction',
      'strength',
      'kind',
    ],
  );
  return WindZoneDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    direction: (json['direction'] as num).toDouble(),
    strength: (json['strength'] as num).toDouble(),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$WindZoneDefToJson(WindZoneDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'direction': instance.direction,
      'strength': instance.strength,
      'kind': instance.$type,
    };

LowGravityZoneDef _$LowGravityZoneDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'position', 'size', 'gravityScale', 'kind'],
  );
  return LowGravityZoneDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
    size: Vec2.fromJson(json['size'] as List<dynamic>),
    gravityScale: (json['gravityScale'] as num).toDouble(),
    $type: json['kind'] as String?,
  );
}

Map<String, dynamic> _$LowGravityZoneDefToJson(LowGravityZoneDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'position': instance.position.toJson(),
      'size': instance.size.toJson(),
      'gravityScale': instance.gravityScale,
      'kind': instance.$type,
    };

_GearDef _$GearDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['id', 'position']);
  return _GearDef(
    id: json['id'] as String,
    position: Vec2.fromJson(json['position'] as List<dynamic>),
  );
}

Map<String, dynamic> _$GearDefToJson(_GearDef instance) => <String, dynamic>{
  'id': instance.id,
  'position': instance.position.toJson(),
};

_DeliveryDef _$DeliveryDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['targetId', 'payloadId', 'tag']);
  return _DeliveryDef(
    targetId: json['targetId'] as String,
    payloadId: json['payloadId'] as String?,
    tag: json['tag'] as String?,
  );
}

Map<String, dynamic> _$DeliveryDefToJson(_DeliveryDef instance) =>
    <String, dynamic>{
      'targetId': instance.targetId,
      'payloadId': instance.payloadId,
      'tag': instance.tag,
    };

_StarRules _$StarRulesFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['maxMoves']);
  return _StarRules(maxMoves: (json['maxMoves'] as num).toInt());
}

Map<String, dynamic> _$StarRulesToJson(_StarRules instance) =>
    <String, dynamic>{'maxMoves': instance.maxMoves};

_TutorialStepDef _$TutorialStepDefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'text', 'until', 'highlight', 'showWhen'],
  );
  return _TutorialStepDef(
    id: json['id'] as String,
    text: json['text'] as String,
    until: json['until'] as String,
    highlight: json['highlight'] as String?,
    showWhen: json['showWhen'] as Map<String, dynamic>?,
  );
}

Map<String, dynamic> _$TutorialStepDefToJson(_TutorialStepDef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'until': instance.until,
      'highlight': instance.highlight,
      'showWhen': instance.showWhen,
    };

_TutorialDef _$TutorialDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['steps']);
  return _TutorialDef(
    steps: (json['steps'] as List<dynamic>)
        .map((e) => TutorialStepDef.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$TutorialDefToJson(_TutorialDef instance) =>
    <String, dynamic>{'steps': instance.steps.map((e) => e.toJson()).toList()};
