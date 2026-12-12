// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_manifest.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorldEntry {

 String get id; String get name; String get theme; int get unlockStars; List<String> get levels;
/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorldEntryCopyWith<WorldEntry> get copyWith => _$WorldEntryCopyWithImpl<WorldEntry>(this as WorldEntry, _$identity);

  /// Serializes this WorldEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorldEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorldEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.unlockStars, _this.unlockStars) || other.unlockStars == _this.unlockStars)&&const DeepCollectionEquality().equals(other.levels, _this.levels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorldEntry;
  return Object.hash(runtimeType,_this.id,_this.name,_this.theme,_this.unlockStars,const DeepCollectionEquality().hash(_this.levels));
}

@override
String toString() {
  final _this = this as WorldEntry;
  return 'WorldEntry(id: ${_this.id}, name: ${_this.name}, theme: ${_this.theme}, unlockStars: ${_this.unlockStars}, levels: ${_this.levels})';
}


}

/// @nodoc
abstract mixin class $WorldEntryCopyWith<$Res>  {
  factory $WorldEntryCopyWith(WorldEntry value, $Res Function(WorldEntry) _then) = _$WorldEntryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String theme, int unlockStars, List<String> levels
});




}
/// @nodoc
class _$WorldEntryCopyWithImpl<$Res>
    implements $WorldEntryCopyWith<$Res> {
  _$WorldEntryCopyWithImpl(this._self, this._then);

  final WorldEntry _self;
  final $Res Function(WorldEntry) _then;

/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? theme = null,Object? unlockStars = null,Object? levels = null,}) {
  return _then(WorldEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,unlockStars: null == unlockStars ? _self.unlockStars : unlockStars // ignore: cast_nullable_to_non_nullable
as int,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [WorldEntry].
extension WorldEntryPatterns on WorldEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorldEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorldEntry value)  $default,){
final _that = this;
switch (_that) {
case _WorldEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorldEntry value)?  $default,){
final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String theme,  int unlockStars,  List<String> levels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
return $default(_that.id,_that.name,_that.theme,_that.unlockStars,_that.levels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String theme,  int unlockStars,  List<String> levels)  $default,) {final _that = this;
switch (_that) {
case _WorldEntry():
return $default(_that.id,_that.name,_that.theme,_that.unlockStars,_that.levels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String theme,  int unlockStars,  List<String> levels)?  $default,) {final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
return $default(_that.id,_that.name,_that.theme,_that.unlockStars,_that.levels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorldEntry implements WorldEntry {
  const _WorldEntry({required this.id, required this.name, required this.theme, required this.unlockStars, required  List<String> levels}): _levels = levels;
  factory _WorldEntry.fromJson(Map<String, dynamic> json) => _$WorldEntryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String theme;
@override final  int unlockStars;
 final  List<String> _levels;
@override List<String> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}


/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorldEntryCopyWith<_WorldEntry> get copyWith => __$WorldEntryCopyWithImpl<_WorldEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorldEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorldEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.unlockStars, unlockStars) || other.unlockStars == unlockStars)&&const DeepCollectionEquality().equals(other.levels, _levels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,theme,unlockStars,const DeepCollectionEquality().hash(_levels));
}

@override
String toString() {
    return 'WorldEntry(id: $id, name: $name, theme: $theme, unlockStars: $unlockStars, levels: $levels)';
}


}

/// @nodoc
abstract mixin class _$WorldEntryCopyWith<$Res> implements $WorldEntryCopyWith<$Res> {
  factory _$WorldEntryCopyWith(_WorldEntry value, $Res Function(_WorldEntry) _then) = __$WorldEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String theme, int unlockStars, List<String> levels
});




}
/// @nodoc
class __$WorldEntryCopyWithImpl<$Res>
    implements _$WorldEntryCopyWith<$Res> {
  __$WorldEntryCopyWithImpl(this._self, this._then);

  final _WorldEntry _self;
  final $Res Function(_WorldEntry) _then;

/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? theme = null,Object? unlockStars = null,Object? levels = null,}) {
  return _then(_WorldEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,unlockStars: null == unlockStars ? _self.unlockStars : unlockStars // ignore: cast_nullable_to_non_nullable
as int,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$LevelManifest {

 int get schemaVersion; List<WorldEntry> get worlds;
/// Create a copy of LevelManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelManifestCopyWith<LevelManifest> get copyWith => _$LevelManifestCopyWithImpl<LevelManifest>(this as LevelManifest, _$identity);

  /// Serializes this LevelManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelManifest&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&const DeepCollectionEquality().equals(other.worlds, _this.worlds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelManifest;
  return Object.hash(runtimeType,_this.schemaVersion,const DeepCollectionEquality().hash(_this.worlds));
}

@override
String toString() {
  final _this = this as LevelManifest;
  return 'LevelManifest(schemaVersion: ${_this.schemaVersion}, worlds: ${_this.worlds})';
}


}

/// @nodoc
abstract mixin class $LevelManifestCopyWith<$Res>  {
  factory $LevelManifestCopyWith(LevelManifest value, $Res Function(LevelManifest) _then) = _$LevelManifestCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, List<WorldEntry> worlds
});




}
/// @nodoc
class _$LevelManifestCopyWithImpl<$Res>
    implements $LevelManifestCopyWith<$Res> {
  _$LevelManifestCopyWithImpl(this._self, this._then);

  final LevelManifest _self;
  final $Res Function(LevelManifest) _then;

/// Create a copy of LevelManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? worlds = null,}) {
  return _then(LevelManifest(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,worlds: null == worlds ? _self.worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<WorldEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelManifest].
extension LevelManifestPatterns on LevelManifest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelManifest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelManifest value)  $default,){
final _that = this;
switch (_that) {
case _LevelManifest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelManifest value)?  $default,){
final _that = this;
switch (_that) {
case _LevelManifest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  List<WorldEntry> worlds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelManifest() when $default != null:
return $default(_that.schemaVersion,_that.worlds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  List<WorldEntry> worlds)  $default,) {final _that = this;
switch (_that) {
case _LevelManifest():
return $default(_that.schemaVersion,_that.worlds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  List<WorldEntry> worlds)?  $default,) {final _that = this;
switch (_that) {
case _LevelManifest() when $default != null:
return $default(_that.schemaVersion,_that.worlds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelManifest implements LevelManifest {
  const _LevelManifest({required this.schemaVersion, required  List<WorldEntry> worlds}): _worlds = worlds;
  factory _LevelManifest.fromJson(Map<String, dynamic> json) => _$LevelManifestFromJson(json);

@override final  int schemaVersion;
 final  List<WorldEntry> _worlds;
@override List<WorldEntry> get worlds {
  if (_worlds is EqualUnmodifiableListView) return _worlds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_worlds);
}


/// Create a copy of LevelManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelManifestCopyWith<_LevelManifest> get copyWith => __$LevelManifestCopyWithImpl<_LevelManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelManifest&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&const DeepCollectionEquality().equals(other.worlds, _worlds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,const DeepCollectionEquality().hash(_worlds));
}

@override
String toString() {
    return 'LevelManifest(schemaVersion: $schemaVersion, worlds: $worlds)';
}


}

/// @nodoc
abstract mixin class _$LevelManifestCopyWith<$Res> implements $LevelManifestCopyWith<$Res> {
  factory _$LevelManifestCopyWith(_LevelManifest value, $Res Function(_LevelManifest) _then) = __$LevelManifestCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, List<WorldEntry> worlds
});




}
/// @nodoc
class __$LevelManifestCopyWithImpl<$Res>
    implements _$LevelManifestCopyWith<$Res> {
  __$LevelManifestCopyWithImpl(this._self, this._then);

  final _LevelManifest _self;
  final $Res Function(_LevelManifest) _then;

/// Create a copy of LevelManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? worlds = null,}) {
  return _then(_LevelManifest(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,worlds: null == worlds ? _self._worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<WorldEntry>,
  ));
}


}

// dart format on
