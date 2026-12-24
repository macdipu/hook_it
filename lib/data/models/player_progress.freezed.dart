// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CosmeticLoadout {

 String get hook; String get rope; String get launcher; String get outfit; String get deliveryEffect;
/// Create a copy of CosmeticLoadout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CosmeticLoadoutCopyWith<CosmeticLoadout> get copyWith => _$CosmeticLoadoutCopyWithImpl<CosmeticLoadout>(this as CosmeticLoadout, _$identity);

  /// Serializes this CosmeticLoadout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CosmeticLoadout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CosmeticLoadout&&(identical(other.hook, _this.hook) || other.hook == _this.hook)&&(identical(other.rope, _this.rope) || other.rope == _this.rope)&&(identical(other.launcher, _this.launcher) || other.launcher == _this.launcher)&&(identical(other.outfit, _this.outfit) || other.outfit == _this.outfit)&&(identical(other.deliveryEffect, _this.deliveryEffect) || other.deliveryEffect == _this.deliveryEffect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CosmeticLoadout;
  return Object.hash(runtimeType,_this.hook,_this.rope,_this.launcher,_this.outfit,_this.deliveryEffect);
}

@override
String toString() {
  final _this = this as CosmeticLoadout;
  return 'CosmeticLoadout(hook: ${_this.hook}, rope: ${_this.rope}, launcher: ${_this.launcher}, outfit: ${_this.outfit}, deliveryEffect: ${_this.deliveryEffect})';
}


}

/// @nodoc
abstract mixin class $CosmeticLoadoutCopyWith<$Res>  {
  factory $CosmeticLoadoutCopyWith(CosmeticLoadout value, $Res Function(CosmeticLoadout) _then) = _$CosmeticLoadoutCopyWithImpl;
@useResult
$Res call({
 String hook, String rope, String launcher, String outfit, String deliveryEffect
});




}
/// @nodoc
class _$CosmeticLoadoutCopyWithImpl<$Res>
    implements $CosmeticLoadoutCopyWith<$Res> {
  _$CosmeticLoadoutCopyWithImpl(this._self, this._then);

  final CosmeticLoadout _self;
  final $Res Function(CosmeticLoadout) _then;

/// Create a copy of CosmeticLoadout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hook = null,Object? rope = null,Object? launcher = null,Object? outfit = null,Object? deliveryEffect = null,}) {
  return _then(CosmeticLoadout(
hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String,rope: null == rope ? _self.rope : rope // ignore: cast_nullable_to_non_nullable
as String,launcher: null == launcher ? _self.launcher : launcher // ignore: cast_nullable_to_non_nullable
as String,outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as String,deliveryEffect: null == deliveryEffect ? _self.deliveryEffect : deliveryEffect // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CosmeticLoadout].
extension CosmeticLoadoutPatterns on CosmeticLoadout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CosmeticLoadout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CosmeticLoadout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CosmeticLoadout value)  $default,){
final _that = this;
switch (_that) {
case _CosmeticLoadout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CosmeticLoadout value)?  $default,){
final _that = this;
switch (_that) {
case _CosmeticLoadout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hook,  String rope,  String launcher,  String outfit,  String deliveryEffect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CosmeticLoadout() when $default != null:
return $default(_that.hook,_that.rope,_that.launcher,_that.outfit,_that.deliveryEffect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hook,  String rope,  String launcher,  String outfit,  String deliveryEffect)  $default,) {final _that = this;
switch (_that) {
case _CosmeticLoadout():
return $default(_that.hook,_that.rope,_that.launcher,_that.outfit,_that.deliveryEffect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hook,  String rope,  String launcher,  String outfit,  String deliveryEffect)?  $default,) {final _that = this;
switch (_that) {
case _CosmeticLoadout() when $default != null:
return $default(_that.hook,_that.rope,_that.launcher,_that.outfit,_that.deliveryEffect);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CosmeticLoadout implements CosmeticLoadout {
  const _CosmeticLoadout({this.hook = 'default', this.rope = 'default', this.launcher = 'default', this.outfit = 'default', this.deliveryEffect = 'default'});
  factory _CosmeticLoadout.fromJson(Map<String, dynamic> json) => _$CosmeticLoadoutFromJson(json);

@override@JsonKey() final  String hook;
@override@JsonKey() final  String rope;
@override@JsonKey() final  String launcher;
@override@JsonKey() final  String outfit;
@override@JsonKey() final  String deliveryEffect;

/// Create a copy of CosmeticLoadout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CosmeticLoadoutCopyWith<_CosmeticLoadout> get copyWith => __$CosmeticLoadoutCopyWithImpl<_CosmeticLoadout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CosmeticLoadoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CosmeticLoadout&&(identical(other.hook, hook) || other.hook == hook)&&(identical(other.rope, rope) || other.rope == rope)&&(identical(other.launcher, launcher) || other.launcher == launcher)&&(identical(other.outfit, outfit) || other.outfit == outfit)&&(identical(other.deliveryEffect, deliveryEffect) || other.deliveryEffect == deliveryEffect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hook,rope,launcher,outfit,deliveryEffect);
}

@override
String toString() {
    return 'CosmeticLoadout(hook: $hook, rope: $rope, launcher: $launcher, outfit: $outfit, deliveryEffect: $deliveryEffect)';
}


}

/// @nodoc
abstract mixin class _$CosmeticLoadoutCopyWith<$Res> implements $CosmeticLoadoutCopyWith<$Res> {
  factory _$CosmeticLoadoutCopyWith(_CosmeticLoadout value, $Res Function(_CosmeticLoadout) _then) = __$CosmeticLoadoutCopyWithImpl;
@override @useResult
$Res call({
 String hook, String rope, String launcher, String outfit, String deliveryEffect
});




}
/// @nodoc
class __$CosmeticLoadoutCopyWithImpl<$Res>
    implements _$CosmeticLoadoutCopyWith<$Res> {
  __$CosmeticLoadoutCopyWithImpl(this._self, this._then);

  final _CosmeticLoadout _self;
  final $Res Function(_CosmeticLoadout) _then;

/// Create a copy of CosmeticLoadout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hook = null,Object? rope = null,Object? launcher = null,Object? outfit = null,Object? deliveryEffect = null,}) {
  return _then(_CosmeticLoadout(
hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String,rope: null == rope ? _self.rope : rope // ignore: cast_nullable_to_non_nullable
as String,launcher: null == launcher ? _self.launcher : launcher // ignore: cast_nullable_to_non_nullable
as String,outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as String,deliveryEffect: null == deliveryEffect ? _self.deliveryEffect : deliveryEffect // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlayerProgress {

 Map<String, LevelResult> get results; int get coins; Set<String> get ownedCosmetics; CosmeticLoadout get loadout; Set<String> get seenMechanics; int get schemaVersion;
/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerProgressCopyWith<PlayerProgress> get copyWith => _$PlayerProgressCopyWithImpl<PlayerProgress>(this as PlayerProgress, _$identity);

  /// Serializes this PlayerProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlayerProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerProgress&&const DeepCollectionEquality().equals(other.results, _this.results)&&(identical(other.coins, _this.coins) || other.coins == _this.coins)&&const DeepCollectionEquality().equals(other.ownedCosmetics, _this.ownedCosmetics)&&(identical(other.loadout, _this.loadout) || other.loadout == _this.loadout)&&const DeepCollectionEquality().equals(other.seenMechanics, _this.seenMechanics)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlayerProgress;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.results),_this.coins,const DeepCollectionEquality().hash(_this.ownedCosmetics),_this.loadout,const DeepCollectionEquality().hash(_this.seenMechanics),_this.schemaVersion);
}

@override
String toString() {
  final _this = this as PlayerProgress;
  return 'PlayerProgress(results: ${_this.results}, coins: ${_this.coins}, ownedCosmetics: ${_this.ownedCosmetics}, loadout: ${_this.loadout}, seenMechanics: ${_this.seenMechanics}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $PlayerProgressCopyWith<$Res>  {
  factory $PlayerProgressCopyWith(PlayerProgress value, $Res Function(PlayerProgress) _then) = _$PlayerProgressCopyWithImpl;
@useResult
$Res call({
 Map<String, LevelResult> results, int coins, Set<String> ownedCosmetics, CosmeticLoadout loadout, Set<String> seenMechanics, int schemaVersion
});


$CosmeticLoadoutCopyWith<$Res> get loadout;

}
/// @nodoc
class _$PlayerProgressCopyWithImpl<$Res>
    implements $PlayerProgressCopyWith<$Res> {
  _$PlayerProgressCopyWithImpl(this._self, this._then);

  final PlayerProgress _self;
  final $Res Function(PlayerProgress) _then;

/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,Object? coins = null,Object? ownedCosmetics = null,Object? loadout = null,Object? seenMechanics = null,Object? schemaVersion = null,}) {
  return _then(PlayerProgress(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as Map<String, LevelResult>,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,ownedCosmetics: null == ownedCosmetics ? _self.ownedCosmetics : ownedCosmetics // ignore: cast_nullable_to_non_nullable
as Set<String>,loadout: null == loadout ? _self.loadout : loadout // ignore: cast_nullable_to_non_nullable
as CosmeticLoadout,seenMechanics: null == seenMechanics ? _self.seenMechanics : seenMechanics // ignore: cast_nullable_to_non_nullable
as Set<String>,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CosmeticLoadoutCopyWith<$Res> get loadout {
  
  return $CosmeticLoadoutCopyWith<$Res>(_self.loadout, (value) {
    return _then(_self.copyWith(loadout: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlayerProgress].
extension PlayerProgressPatterns on PlayerProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerProgress value)  $default,){
final _that = this;
switch (_that) {
case _PlayerProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerProgress value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, LevelResult> results,  int coins,  Set<String> ownedCosmetics,  CosmeticLoadout loadout,  Set<String> seenMechanics,  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerProgress() when $default != null:
return $default(_that.results,_that.coins,_that.ownedCosmetics,_that.loadout,_that.seenMechanics,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, LevelResult> results,  int coins,  Set<String> ownedCosmetics,  CosmeticLoadout loadout,  Set<String> seenMechanics,  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _PlayerProgress():
return $default(_that.results,_that.coins,_that.ownedCosmetics,_that.loadout,_that.seenMechanics,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, LevelResult> results,  int coins,  Set<String> ownedCosmetics,  CosmeticLoadout loadout,  Set<String> seenMechanics,  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _PlayerProgress() when $default != null:
return $default(_that.results,_that.coins,_that.ownedCosmetics,_that.loadout,_that.seenMechanics,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlayerProgress implements PlayerProgress {
  const _PlayerProgress({ Map<String, LevelResult> results = const <String, LevelResult>{}, this.coins = 0,  Set<String> ownedCosmetics = const <String>{}, this.loadout = const CosmeticLoadout(),  Set<String> seenMechanics = const <String>{}, this.schemaVersion = 1}): _results = results,_ownedCosmetics = ownedCosmetics,_seenMechanics = seenMechanics;
  factory _PlayerProgress.fromJson(Map<String, dynamic> json) => _$PlayerProgressFromJson(json);

 final  Map<String, LevelResult> _results;
@override@JsonKey() Map<String, LevelResult> get results {
  if (_results is EqualUnmodifiableMapView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_results);
}

@override@JsonKey() final  int coins;
 final  Set<String> _ownedCosmetics;
@override@JsonKey() Set<String> get ownedCosmetics {
  if (_ownedCosmetics is EqualUnmodifiableSetView) return _ownedCosmetics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ownedCosmetics);
}

@override@JsonKey() final  CosmeticLoadout loadout;
 final  Set<String> _seenMechanics;
@override@JsonKey() Set<String> get seenMechanics {
  if (_seenMechanics is EqualUnmodifiableSetView) return _seenMechanics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_seenMechanics);
}

@override@JsonKey() final  int schemaVersion;

/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerProgressCopyWith<_PlayerProgress> get copyWith => __$PlayerProgressCopyWithImpl<_PlayerProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlayerProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerProgress&&const DeepCollectionEquality().equals(other.results, _results)&&(identical(other.coins, coins) || other.coins == coins)&&const DeepCollectionEquality().equals(other.ownedCosmetics, _ownedCosmetics)&&(identical(other.loadout, loadout) || other.loadout == loadout)&&const DeepCollectionEquality().equals(other.seenMechanics, _seenMechanics)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_results),coins,const DeepCollectionEquality().hash(_ownedCosmetics),loadout,const DeepCollectionEquality().hash(_seenMechanics),schemaVersion);
}

@override
String toString() {
    return 'PlayerProgress(results: $results, coins: $coins, ownedCosmetics: $ownedCosmetics, loadout: $loadout, seenMechanics: $seenMechanics, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$PlayerProgressCopyWith<$Res> implements $PlayerProgressCopyWith<$Res> {
  factory _$PlayerProgressCopyWith(_PlayerProgress value, $Res Function(_PlayerProgress) _then) = __$PlayerProgressCopyWithImpl;
@override @useResult
$Res call({
 Map<String, LevelResult> results, int coins, Set<String> ownedCosmetics, CosmeticLoadout loadout, Set<String> seenMechanics, int schemaVersion
});


@override $CosmeticLoadoutCopyWith<$Res> get loadout;

}
/// @nodoc
class __$PlayerProgressCopyWithImpl<$Res>
    implements _$PlayerProgressCopyWith<$Res> {
  __$PlayerProgressCopyWithImpl(this._self, this._then);

  final _PlayerProgress _self;
  final $Res Function(_PlayerProgress) _then;

/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,Object? coins = null,Object? ownedCosmetics = null,Object? loadout = null,Object? seenMechanics = null,Object? schemaVersion = null,}) {
  return _then(_PlayerProgress(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as Map<String, LevelResult>,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,ownedCosmetics: null == ownedCosmetics ? _self._ownedCosmetics : ownedCosmetics // ignore: cast_nullable_to_non_nullable
as Set<String>,loadout: null == loadout ? _self.loadout : loadout // ignore: cast_nullable_to_non_nullable
as CosmeticLoadout,seenMechanics: null == seenMechanics ? _self._seenMechanics : seenMechanics // ignore: cast_nullable_to_non_nullable
as Set<String>,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PlayerProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CosmeticLoadoutCopyWith<$Res> get loadout {
  
  return $CosmeticLoadoutCopyWith<$Res>(_self.loadout, (value) {
    return _then(_self.copyWith(loadout: value));
  });
}
}

// dart format on
