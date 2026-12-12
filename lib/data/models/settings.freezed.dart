// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Settings {

 double get sfxVolume; double get musicVolume; bool get haptics; bool get reduceMotion; bool get leftHanded; GraphicsQuality get graphicsQuality; String? get languageCode; int get schemaVersion;
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsCopyWith<Settings> get copyWith => _$SettingsCopyWithImpl<Settings>(this as Settings, _$identity);

  /// Serializes this Settings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Settings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings&&(identical(other.sfxVolume, _this.sfxVolume) || other.sfxVolume == _this.sfxVolume)&&(identical(other.musicVolume, _this.musicVolume) || other.musicVolume == _this.musicVolume)&&(identical(other.haptics, _this.haptics) || other.haptics == _this.haptics)&&(identical(other.reduceMotion, _this.reduceMotion) || other.reduceMotion == _this.reduceMotion)&&(identical(other.leftHanded, _this.leftHanded) || other.leftHanded == _this.leftHanded)&&(identical(other.graphicsQuality, _this.graphicsQuality) || other.graphicsQuality == _this.graphicsQuality)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Settings;
  return Object.hash(runtimeType,_this.sfxVolume,_this.musicVolume,_this.haptics,_this.reduceMotion,_this.leftHanded,_this.graphicsQuality,_this.languageCode,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as Settings;
  return 'Settings(sfxVolume: ${_this.sfxVolume}, musicVolume: ${_this.musicVolume}, haptics: ${_this.haptics}, reduceMotion: ${_this.reduceMotion}, leftHanded: ${_this.leftHanded}, graphicsQuality: ${_this.graphicsQuality}, languageCode: ${_this.languageCode}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $SettingsCopyWith<$Res>  {
  factory $SettingsCopyWith(Settings value, $Res Function(Settings) _then) = _$SettingsCopyWithImpl;
@useResult
$Res call({
 double sfxVolume, double musicVolume, bool haptics, bool reduceMotion, bool leftHanded, GraphicsQuality graphicsQuality, String? languageCode, int schemaVersion
});




}
/// @nodoc
class _$SettingsCopyWithImpl<$Res>
    implements $SettingsCopyWith<$Res> {
  _$SettingsCopyWithImpl(this._self, this._then);

  final Settings _self;
  final $Res Function(Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sfxVolume = null,Object? musicVolume = null,Object? haptics = null,Object? reduceMotion = null,Object? leftHanded = null,Object? graphicsQuality = null,Object? languageCode = freezed,Object? schemaVersion = null,}) {
  return _then(Settings(
sfxVolume: null == sfxVolume ? _self.sfxVolume : sfxVolume // ignore: cast_nullable_to_non_nullable
as double,musicVolume: null == musicVolume ? _self.musicVolume : musicVolume // ignore: cast_nullable_to_non_nullable
as double,haptics: null == haptics ? _self.haptics : haptics // ignore: cast_nullable_to_non_nullable
as bool,reduceMotion: null == reduceMotion ? _self.reduceMotion : reduceMotion // ignore: cast_nullable_to_non_nullable
as bool,leftHanded: null == leftHanded ? _self.leftHanded : leftHanded // ignore: cast_nullable_to_non_nullable
as bool,graphicsQuality: null == graphicsQuality ? _self.graphicsQuality : graphicsQuality // ignore: cast_nullable_to_non_nullable
as GraphicsQuality,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Settings].
extension SettingsPatterns on Settings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settings value)  $default,){
final _that = this;
switch (_that) {
case _Settings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settings value)?  $default,){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double sfxVolume,  double musicVolume,  bool haptics,  bool reduceMotion,  bool leftHanded,  GraphicsQuality graphicsQuality,  String? languageCode,  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.sfxVolume,_that.musicVolume,_that.haptics,_that.reduceMotion,_that.leftHanded,_that.graphicsQuality,_that.languageCode,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double sfxVolume,  double musicVolume,  bool haptics,  bool reduceMotion,  bool leftHanded,  GraphicsQuality graphicsQuality,  String? languageCode,  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _Settings():
return $default(_that.sfxVolume,_that.musicVolume,_that.haptics,_that.reduceMotion,_that.leftHanded,_that.graphicsQuality,_that.languageCode,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double sfxVolume,  double musicVolume,  bool haptics,  bool reduceMotion,  bool leftHanded,  GraphicsQuality graphicsQuality,  String? languageCode,  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.sfxVolume,_that.musicVolume,_that.haptics,_that.reduceMotion,_that.leftHanded,_that.graphicsQuality,_that.languageCode,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Settings implements Settings {
  const _Settings({this.sfxVolume = 1, this.musicVolume = 0.8, this.haptics = true, this.reduceMotion = false, this.leftHanded = false, this.graphicsQuality = GraphicsQuality.auto, this.languageCode, this.schemaVersion = 1});
  factory _Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);

@override@JsonKey() final  double sfxVolume;
@override@JsonKey() final  double musicVolume;
@override@JsonKey() final  bool haptics;
@override@JsonKey() final  bool reduceMotion;
@override@JsonKey() final  bool leftHanded;
@override@JsonKey() final  GraphicsQuality graphicsQuality;
@override final  String? languageCode;
@override@JsonKey() final  int schemaVersion;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsCopyWith<_Settings> get copyWith => __$SettingsCopyWithImpl<_Settings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings&&(identical(other.sfxVolume, sfxVolume) || other.sfxVolume == sfxVolume)&&(identical(other.musicVolume, musicVolume) || other.musicVolume == musicVolume)&&(identical(other.haptics, haptics) || other.haptics == haptics)&&(identical(other.reduceMotion, reduceMotion) || other.reduceMotion == reduceMotion)&&(identical(other.leftHanded, leftHanded) || other.leftHanded == leftHanded)&&(identical(other.graphicsQuality, graphicsQuality) || other.graphicsQuality == graphicsQuality)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sfxVolume,musicVolume,haptics,reduceMotion,leftHanded,graphicsQuality,languageCode,schemaVersion);
}

@override
String toString() {
    return 'Settings(sfxVolume: $sfxVolume, musicVolume: $musicVolume, haptics: $haptics, reduceMotion: $reduceMotion, leftHanded: $leftHanded, graphicsQuality: $graphicsQuality, languageCode: $languageCode, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$SettingsCopyWith<$Res> implements $SettingsCopyWith<$Res> {
  factory _$SettingsCopyWith(_Settings value, $Res Function(_Settings) _then) = __$SettingsCopyWithImpl;
@override @useResult
$Res call({
 double sfxVolume, double musicVolume, bool haptics, bool reduceMotion, bool leftHanded, GraphicsQuality graphicsQuality, String? languageCode, int schemaVersion
});




}
/// @nodoc
class __$SettingsCopyWithImpl<$Res>
    implements _$SettingsCopyWith<$Res> {
  __$SettingsCopyWithImpl(this._self, this._then);

  final _Settings _self;
  final $Res Function(_Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sfxVolume = null,Object? musicVolume = null,Object? haptics = null,Object? reduceMotion = null,Object? leftHanded = null,Object? graphicsQuality = null,Object? languageCode = freezed,Object? schemaVersion = null,}) {
  return _then(_Settings(
sfxVolume: null == sfxVolume ? _self.sfxVolume : sfxVolume // ignore: cast_nullable_to_non_nullable
as double,musicVolume: null == musicVolume ? _self.musicVolume : musicVolume // ignore: cast_nullable_to_non_nullable
as double,haptics: null == haptics ? _self.haptics : haptics // ignore: cast_nullable_to_non_nullable
as bool,reduceMotion: null == reduceMotion ? _self.reduceMotion : reduceMotion // ignore: cast_nullable_to_non_nullable
as bool,leftHanded: null == leftHanded ? _self.leftHanded : leftHanded // ignore: cast_nullable_to_non_nullable
as bool,graphicsQuality: null == graphicsQuality ? _self.graphicsQuality : graphicsQuality // ignore: cast_nullable_to_non_nullable
as GraphicsQuality,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
