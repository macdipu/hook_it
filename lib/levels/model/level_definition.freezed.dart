// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelDefinition {

 int get schemaVersion; String get id; String get worldId; int get index; String get name; WorldBounds get world; LauncherDef get launcher; StarRules get stars; List<PayloadDef> get payloads; List<AnchorDef> get anchors; List<TargetDef> get targets; List<SolidDef> get solids; List<MechanismDef> get mechanisms; List<HazardDef> get hazards; List<ZoneDef> get zones; List<GearDef> get gears; List<DeliveryDef> get deliveries; TutorialDef? get tutorial;
/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelDefinitionCopyWith<LevelDefinition> get copyWith => _$LevelDefinitionCopyWithImpl<LevelDefinition>(this as LevelDefinition, _$identity);

  /// Serializes this LevelDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelDefinition&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.worldId, _this.worldId) || other.worldId == _this.worldId)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.world, _this.world) || other.world == _this.world)&&(identical(other.launcher, _this.launcher) || other.launcher == _this.launcher)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&const DeepCollectionEquality().equals(other.payloads, _this.payloads)&&const DeepCollectionEquality().equals(other.anchors, _this.anchors)&&const DeepCollectionEquality().equals(other.targets, _this.targets)&&const DeepCollectionEquality().equals(other.solids, _this.solids)&&const DeepCollectionEquality().equals(other.mechanisms, _this.mechanisms)&&const DeepCollectionEquality().equals(other.hazards, _this.hazards)&&const DeepCollectionEquality().equals(other.zones, _this.zones)&&const DeepCollectionEquality().equals(other.gears, _this.gears)&&const DeepCollectionEquality().equals(other.deliveries, _this.deliveries)&&(identical(other.tutorial, _this.tutorial) || other.tutorial == _this.tutorial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelDefinition;
  return Object.hash(runtimeType,_this.schemaVersion,_this.id,_this.worldId,_this.index,_this.name,_this.world,_this.launcher,_this.stars,const DeepCollectionEquality().hash(_this.payloads),const DeepCollectionEquality().hash(_this.anchors),const DeepCollectionEquality().hash(_this.targets),const DeepCollectionEquality().hash(_this.solids),const DeepCollectionEquality().hash(_this.mechanisms),const DeepCollectionEquality().hash(_this.hazards),const DeepCollectionEquality().hash(_this.zones),const DeepCollectionEquality().hash(_this.gears),const DeepCollectionEquality().hash(_this.deliveries),_this.tutorial);
}

@override
String toString() {
  final _this = this as LevelDefinition;
  return 'LevelDefinition(schemaVersion: ${_this.schemaVersion}, id: ${_this.id}, worldId: ${_this.worldId}, index: ${_this.index}, name: ${_this.name}, world: ${_this.world}, launcher: ${_this.launcher}, stars: ${_this.stars}, payloads: ${_this.payloads}, anchors: ${_this.anchors}, targets: ${_this.targets}, solids: ${_this.solids}, mechanisms: ${_this.mechanisms}, hazards: ${_this.hazards}, zones: ${_this.zones}, gears: ${_this.gears}, deliveries: ${_this.deliveries}, tutorial: ${_this.tutorial})';
}


}

/// @nodoc
abstract mixin class $LevelDefinitionCopyWith<$Res>  {
  factory $LevelDefinitionCopyWith(LevelDefinition value, $Res Function(LevelDefinition) _then) = _$LevelDefinitionCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, String id, String worldId, int index, String name, WorldBounds world, LauncherDef launcher, StarRules stars, List<PayloadDef> payloads, List<AnchorDef> anchors, List<TargetDef> targets, List<SolidDef> solids, List<MechanismDef> mechanisms, List<HazardDef> hazards, List<ZoneDef> zones, List<GearDef> gears, List<DeliveryDef> deliveries, TutorialDef? tutorial
});


$WorldBoundsCopyWith<$Res> get world;$LauncherDefCopyWith<$Res> get launcher;$StarRulesCopyWith<$Res> get stars;$TutorialDefCopyWith<$Res>? get tutorial;

}
/// @nodoc
class _$LevelDefinitionCopyWithImpl<$Res>
    implements $LevelDefinitionCopyWith<$Res> {
  _$LevelDefinitionCopyWithImpl(this._self, this._then);

  final LevelDefinition _self;
  final $Res Function(LevelDefinition) _then;

/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? index = null,Object? name = null,Object? world = null,Object? launcher = null,Object? stars = null,Object? payloads = null,Object? anchors = null,Object? targets = null,Object? solids = null,Object? mechanisms = null,Object? hazards = null,Object? zones = null,Object? gears = null,Object? deliveries = null,Object? tutorial = freezed,}) {
  return _then(LevelDefinition(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,world: null == world ? _self.world : world // ignore: cast_nullable_to_non_nullable
as WorldBounds,launcher: null == launcher ? _self.launcher : launcher // ignore: cast_nullable_to_non_nullable
as LauncherDef,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as StarRules,payloads: null == payloads ? _self.payloads : payloads // ignore: cast_nullable_to_non_nullable
as List<PayloadDef>,anchors: null == anchors ? _self.anchors : anchors // ignore: cast_nullable_to_non_nullable
as List<AnchorDef>,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<TargetDef>,solids: null == solids ? _self.solids : solids // ignore: cast_nullable_to_non_nullable
as List<SolidDef>,mechanisms: null == mechanisms ? _self.mechanisms : mechanisms // ignore: cast_nullable_to_non_nullable
as List<MechanismDef>,hazards: null == hazards ? _self.hazards : hazards // ignore: cast_nullable_to_non_nullable
as List<HazardDef>,zones: null == zones ? _self.zones : zones // ignore: cast_nullable_to_non_nullable
as List<ZoneDef>,gears: null == gears ? _self.gears : gears // ignore: cast_nullable_to_non_nullable
as List<GearDef>,deliveries: null == deliveries ? _self.deliveries : deliveries // ignore: cast_nullable_to_non_nullable
as List<DeliveryDef>,tutorial: freezed == tutorial ? _self.tutorial : tutorial // ignore: cast_nullable_to_non_nullable
as TutorialDef?,
  ));
}
/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldBoundsCopyWith<$Res> get world {
  
  return $WorldBoundsCopyWith<$Res>(_self.world, (value) {
    return _then(_self.copyWith(world: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LauncherDefCopyWith<$Res> get launcher {
  
  return $LauncherDefCopyWith<$Res>(_self.launcher, (value) {
    return _then(_self.copyWith(launcher: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StarRulesCopyWith<$Res> get stars {
  
  return $StarRulesCopyWith<$Res>(_self.stars, (value) {
    return _then(_self.copyWith(stars: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TutorialDefCopyWith<$Res>? get tutorial {
    if (_self.tutorial == null) {
    return null;
  }

  return $TutorialDefCopyWith<$Res>(_self.tutorial!, (value) {
    return _then(_self.copyWith(tutorial: value));
  });
}
}


/// Adds pattern-matching-related methods to [LevelDefinition].
extension LevelDefinitionPatterns on LevelDefinition {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelDefinition() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelDefinition value)  $default,){
final _that = this;
switch (_that) {
case _LevelDefinition():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _LevelDefinition() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  int index,  String name,  WorldBounds world,  LauncherDef launcher,  StarRules stars,  List<PayloadDef> payloads,  List<AnchorDef> anchors,  List<TargetDef> targets,  List<SolidDef> solids,  List<MechanismDef> mechanisms,  List<HazardDef> hazards,  List<ZoneDef> zones,  List<GearDef> gears,  List<DeliveryDef> deliveries,  TutorialDef? tutorial)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelDefinition() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.index,_that.name,_that.world,_that.launcher,_that.stars,_that.payloads,_that.anchors,_that.targets,_that.solids,_that.mechanisms,_that.hazards,_that.zones,_that.gears,_that.deliveries,_that.tutorial);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  int index,  String name,  WorldBounds world,  LauncherDef launcher,  StarRules stars,  List<PayloadDef> payloads,  List<AnchorDef> anchors,  List<TargetDef> targets,  List<SolidDef> solids,  List<MechanismDef> mechanisms,  List<HazardDef> hazards,  List<ZoneDef> zones,  List<GearDef> gears,  List<DeliveryDef> deliveries,  TutorialDef? tutorial)  $default,) {final _that = this;
switch (_that) {
case _LevelDefinition():
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.index,_that.name,_that.world,_that.launcher,_that.stars,_that.payloads,_that.anchors,_that.targets,_that.solids,_that.mechanisms,_that.hazards,_that.zones,_that.gears,_that.deliveries,_that.tutorial);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  String id,  String worldId,  int index,  String name,  WorldBounds world,  LauncherDef launcher,  StarRules stars,  List<PayloadDef> payloads,  List<AnchorDef> anchors,  List<TargetDef> targets,  List<SolidDef> solids,  List<MechanismDef> mechanisms,  List<HazardDef> hazards,  List<ZoneDef> zones,  List<GearDef> gears,  List<DeliveryDef> deliveries,  TutorialDef? tutorial)?  $default,) {final _that = this;
switch (_that) {
case _LevelDefinition() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.index,_that.name,_that.world,_that.launcher,_that.stars,_that.payloads,_that.anchors,_that.targets,_that.solids,_that.mechanisms,_that.hazards,_that.zones,_that.gears,_that.deliveries,_that.tutorial);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelDefinition implements LevelDefinition {
  const _LevelDefinition({required this.schemaVersion, required this.id, required this.worldId, required this.index, required this.name, required this.world, required this.launcher, required this.stars,  List<PayloadDef> payloads = const <PayloadDef>[],  List<AnchorDef> anchors = const <AnchorDef>[],  List<TargetDef> targets = const <TargetDef>[],  List<SolidDef> solids = const <SolidDef>[],  List<MechanismDef> mechanisms = const <MechanismDef>[],  List<HazardDef> hazards = const <HazardDef>[],  List<ZoneDef> zones = const <ZoneDef>[],  List<GearDef> gears = const <GearDef>[],  List<DeliveryDef> deliveries = const <DeliveryDef>[], this.tutorial}): _payloads = payloads,_anchors = anchors,_targets = targets,_solids = solids,_mechanisms = mechanisms,_hazards = hazards,_zones = zones,_gears = gears,_deliveries = deliveries;
  factory _LevelDefinition.fromJson(Map<String, dynamic> json) => _$LevelDefinitionFromJson(json);

@override final  int schemaVersion;
@override final  String id;
@override final  String worldId;
@override final  int index;
@override final  String name;
@override final  WorldBounds world;
@override final  LauncherDef launcher;
@override final  StarRules stars;
 final  List<PayloadDef> _payloads;
@override@JsonKey() List<PayloadDef> get payloads {
  if (_payloads is EqualUnmodifiableListView) return _payloads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payloads);
}

 final  List<AnchorDef> _anchors;
@override@JsonKey() List<AnchorDef> get anchors {
  if (_anchors is EqualUnmodifiableListView) return _anchors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_anchors);
}

 final  List<TargetDef> _targets;
@override@JsonKey() List<TargetDef> get targets {
  if (_targets is EqualUnmodifiableListView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_targets);
}

 final  List<SolidDef> _solids;
@override@JsonKey() List<SolidDef> get solids {
  if (_solids is EqualUnmodifiableListView) return _solids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_solids);
}

 final  List<MechanismDef> _mechanisms;
@override@JsonKey() List<MechanismDef> get mechanisms {
  if (_mechanisms is EqualUnmodifiableListView) return _mechanisms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mechanisms);
}

 final  List<HazardDef> _hazards;
@override@JsonKey() List<HazardDef> get hazards {
  if (_hazards is EqualUnmodifiableListView) return _hazards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hazards);
}

 final  List<ZoneDef> _zones;
@override@JsonKey() List<ZoneDef> get zones {
  if (_zones is EqualUnmodifiableListView) return _zones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_zones);
}

 final  List<GearDef> _gears;
@override@JsonKey() List<GearDef> get gears {
  if (_gears is EqualUnmodifiableListView) return _gears;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gears);
}

 final  List<DeliveryDef> _deliveries;
@override@JsonKey() List<DeliveryDef> get deliveries {
  if (_deliveries is EqualUnmodifiableListView) return _deliveries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deliveries);
}

@override final  TutorialDef? tutorial;

/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelDefinitionCopyWith<_LevelDefinition> get copyWith => __$LevelDefinitionCopyWithImpl<_LevelDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelDefinition&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.id, id) || other.id == id)&&(identical(other.worldId, worldId) || other.worldId == worldId)&&(identical(other.index, index) || other.index == index)&&(identical(other.name, name) || other.name == name)&&(identical(other.world, world) || other.world == world)&&(identical(other.launcher, launcher) || other.launcher == launcher)&&(identical(other.stars, stars) || other.stars == stars)&&const DeepCollectionEquality().equals(other.payloads, _payloads)&&const DeepCollectionEquality().equals(other.anchors, _anchors)&&const DeepCollectionEquality().equals(other.targets, _targets)&&const DeepCollectionEquality().equals(other.solids, _solids)&&const DeepCollectionEquality().equals(other.mechanisms, _mechanisms)&&const DeepCollectionEquality().equals(other.hazards, _hazards)&&const DeepCollectionEquality().equals(other.zones, _zones)&&const DeepCollectionEquality().equals(other.gears, _gears)&&const DeepCollectionEquality().equals(other.deliveries, _deliveries)&&(identical(other.tutorial, tutorial) || other.tutorial == tutorial));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,id,worldId,index,name,world,launcher,stars,const DeepCollectionEquality().hash(_payloads),const DeepCollectionEquality().hash(_anchors),const DeepCollectionEquality().hash(_targets),const DeepCollectionEquality().hash(_solids),const DeepCollectionEquality().hash(_mechanisms),const DeepCollectionEquality().hash(_hazards),const DeepCollectionEquality().hash(_zones),const DeepCollectionEquality().hash(_gears),const DeepCollectionEquality().hash(_deliveries),tutorial);
}

@override
String toString() {
    return 'LevelDefinition(schemaVersion: $schemaVersion, id: $id, worldId: $worldId, index: $index, name: $name, world: $world, launcher: $launcher, stars: $stars, payloads: $payloads, anchors: $anchors, targets: $targets, solids: $solids, mechanisms: $mechanisms, hazards: $hazards, zones: $zones, gears: $gears, deliveries: $deliveries, tutorial: $tutorial)';
}


}

/// @nodoc
abstract mixin class _$LevelDefinitionCopyWith<$Res> implements $LevelDefinitionCopyWith<$Res> {
  factory _$LevelDefinitionCopyWith(_LevelDefinition value, $Res Function(_LevelDefinition) _then) = __$LevelDefinitionCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, String id, String worldId, int index, String name, WorldBounds world, LauncherDef launcher, StarRules stars, List<PayloadDef> payloads, List<AnchorDef> anchors, List<TargetDef> targets, List<SolidDef> solids, List<MechanismDef> mechanisms, List<HazardDef> hazards, List<ZoneDef> zones, List<GearDef> gears, List<DeliveryDef> deliveries, TutorialDef? tutorial
});


@override $WorldBoundsCopyWith<$Res> get world;@override $LauncherDefCopyWith<$Res> get launcher;@override $StarRulesCopyWith<$Res> get stars;@override $TutorialDefCopyWith<$Res>? get tutorial;

}
/// @nodoc
class __$LevelDefinitionCopyWithImpl<$Res>
    implements _$LevelDefinitionCopyWith<$Res> {
  __$LevelDefinitionCopyWithImpl(this._self, this._then);

  final _LevelDefinition _self;
  final $Res Function(_LevelDefinition) _then;

/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? index = null,Object? name = null,Object? world = null,Object? launcher = null,Object? stars = null,Object? payloads = null,Object? anchors = null,Object? targets = null,Object? solids = null,Object? mechanisms = null,Object? hazards = null,Object? zones = null,Object? gears = null,Object? deliveries = null,Object? tutorial = freezed,}) {
  return _then(_LevelDefinition(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,world: null == world ? _self.world : world // ignore: cast_nullable_to_non_nullable
as WorldBounds,launcher: null == launcher ? _self.launcher : launcher // ignore: cast_nullable_to_non_nullable
as LauncherDef,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as StarRules,payloads: null == payloads ? _self._payloads : payloads // ignore: cast_nullable_to_non_nullable
as List<PayloadDef>,anchors: null == anchors ? _self._anchors : anchors // ignore: cast_nullable_to_non_nullable
as List<AnchorDef>,targets: null == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as List<TargetDef>,solids: null == solids ? _self._solids : solids // ignore: cast_nullable_to_non_nullable
as List<SolidDef>,mechanisms: null == mechanisms ? _self._mechanisms : mechanisms // ignore: cast_nullable_to_non_nullable
as List<MechanismDef>,hazards: null == hazards ? _self._hazards : hazards // ignore: cast_nullable_to_non_nullable
as List<HazardDef>,zones: null == zones ? _self._zones : zones // ignore: cast_nullable_to_non_nullable
as List<ZoneDef>,gears: null == gears ? _self._gears : gears // ignore: cast_nullable_to_non_nullable
as List<GearDef>,deliveries: null == deliveries ? _self._deliveries : deliveries // ignore: cast_nullable_to_non_nullable
as List<DeliveryDef>,tutorial: freezed == tutorial ? _self.tutorial : tutorial // ignore: cast_nullable_to_non_nullable
as TutorialDef?,
  ));
}

/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldBoundsCopyWith<$Res> get world {
  
  return $WorldBoundsCopyWith<$Res>(_self.world, (value) {
    return _then(_self.copyWith(world: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LauncherDefCopyWith<$Res> get launcher {
  
  return $LauncherDefCopyWith<$Res>(_self.launcher, (value) {
    return _then(_self.copyWith(launcher: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StarRulesCopyWith<$Res> get stars {
  
  return $StarRulesCopyWith<$Res>(_self.stars, (value) {
    return _then(_self.copyWith(stars: value));
  });
}/// Create a copy of LevelDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TutorialDefCopyWith<$Res>? get tutorial {
    if (_self.tutorial == null) {
    return null;
  }

  return $TutorialDefCopyWith<$Res>(_self.tutorial!, (value) {
    return _then(_self.copyWith(tutorial: value));
  });
}
}

// dart format on
