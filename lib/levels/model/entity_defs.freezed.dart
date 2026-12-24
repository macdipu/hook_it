// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entity_defs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorldBounds {

 double get width; double get height; Vec2 get gravity;
/// Create a copy of WorldBounds
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorldBoundsCopyWith<WorldBounds> get copyWith => _$WorldBoundsCopyWithImpl<WorldBounds>(this as WorldBounds, _$identity);

  /// Serializes this WorldBounds to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorldBounds;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorldBounds&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.gravity, _this.gravity) || other.gravity == _this.gravity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorldBounds;
  return Object.hash(runtimeType,_this.width,_this.height,_this.gravity);
}

@override
String toString() {
  final _this = this as WorldBounds;
  return 'WorldBounds(width: ${_this.width}, height: ${_this.height}, gravity: ${_this.gravity})';
}


}

/// @nodoc
abstract mixin class $WorldBoundsCopyWith<$Res>  {
  factory $WorldBoundsCopyWith(WorldBounds value, $Res Function(WorldBounds) _then) = _$WorldBoundsCopyWithImpl;
@useResult
$Res call({
 double width, double height, Vec2 gravity
});




}
/// @nodoc
class _$WorldBoundsCopyWithImpl<$Res>
    implements $WorldBoundsCopyWith<$Res> {
  _$WorldBoundsCopyWithImpl(this._self, this._then);

  final WorldBounds _self;
  final $Res Function(WorldBounds) _then;

/// Create a copy of WorldBounds
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? gravity = null,}) {
  return _then(WorldBounds(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,gravity: null == gravity ? _self.gravity : gravity // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}

}


/// Adds pattern-matching-related methods to [WorldBounds].
extension WorldBoundsPatterns on WorldBounds {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorldBounds value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorldBounds() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorldBounds value)  $default,){
final _that = this;
switch (_that) {
case _WorldBounds():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorldBounds value)?  $default,){
final _that = this;
switch (_that) {
case _WorldBounds() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double width,  double height,  Vec2 gravity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorldBounds() when $default != null:
return $default(_that.width,_that.height,_that.gravity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double width,  double height,  Vec2 gravity)  $default,) {final _that = this;
switch (_that) {
case _WorldBounds():
return $default(_that.width,_that.height,_that.gravity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double width,  double height,  Vec2 gravity)?  $default,) {final _that = this;
switch (_that) {
case _WorldBounds() when $default != null:
return $default(_that.width,_that.height,_that.gravity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorldBounds implements WorldBounds {
  const _WorldBounds({required this.width, required this.height, this.gravity = const Vec2(0, 10)});
  factory _WorldBounds.fromJson(Map<String, dynamic> json) => _$WorldBoundsFromJson(json);

@override final  double width;
@override final  double height;
@override@JsonKey() final  Vec2 gravity;

/// Create a copy of WorldBounds
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorldBoundsCopyWith<_WorldBounds> get copyWith => __$WorldBoundsCopyWithImpl<_WorldBounds>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorldBoundsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorldBounds&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.gravity, gravity) || other.gravity == gravity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,width,height,gravity);
}

@override
String toString() {
    return 'WorldBounds(width: $width, height: $height, gravity: $gravity)';
}


}

/// @nodoc
abstract mixin class _$WorldBoundsCopyWith<$Res> implements $WorldBoundsCopyWith<$Res> {
  factory _$WorldBoundsCopyWith(_WorldBounds value, $Res Function(_WorldBounds) _then) = __$WorldBoundsCopyWithImpl;
@override @useResult
$Res call({
 double width, double height, Vec2 gravity
});




}
/// @nodoc
class __$WorldBoundsCopyWithImpl<$Res>
    implements _$WorldBoundsCopyWith<$Res> {
  __$WorldBoundsCopyWithImpl(this._self, this._then);

  final _WorldBounds _self;
  final $Res Function(_WorldBounds) _then;

/// Create a copy of WorldBounds
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? gravity = null,}) {
  return _then(_WorldBounds(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,gravity: null == gravity ? _self.gravity : gravity // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}


}


/// @nodoc
mixin _$LauncherDef {

 Vec2 get position; double get minAngle; double get maxAngle; String get hookType;
/// Create a copy of LauncherDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LauncherDefCopyWith<LauncherDef> get copyWith => _$LauncherDefCopyWithImpl<LauncherDef>(this as LauncherDef, _$identity);

  /// Serializes this LauncherDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LauncherDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LauncherDef&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.minAngle, _this.minAngle) || other.minAngle == _this.minAngle)&&(identical(other.maxAngle, _this.maxAngle) || other.maxAngle == _this.maxAngle)&&(identical(other.hookType, _this.hookType) || other.hookType == _this.hookType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LauncherDef;
  return Object.hash(runtimeType,_this.position,_this.minAngle,_this.maxAngle,_this.hookType);
}

@override
String toString() {
  final _this = this as LauncherDef;
  return 'LauncherDef(position: ${_this.position}, minAngle: ${_this.minAngle}, maxAngle: ${_this.maxAngle}, hookType: ${_this.hookType})';
}


}

/// @nodoc
abstract mixin class $LauncherDefCopyWith<$Res>  {
  factory $LauncherDefCopyWith(LauncherDef value, $Res Function(LauncherDef) _then) = _$LauncherDefCopyWithImpl;
@useResult
$Res call({
 Vec2 position, double minAngle, double maxAngle, String hookType
});




}
/// @nodoc
class _$LauncherDefCopyWithImpl<$Res>
    implements $LauncherDefCopyWith<$Res> {
  _$LauncherDefCopyWithImpl(this._self, this._then);

  final LauncherDef _self;
  final $Res Function(LauncherDef) _then;

/// Create a copy of LauncherDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? position = null,Object? minAngle = null,Object? maxAngle = null,Object? hookType = null,}) {
  return _then(LauncherDef(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,minAngle: null == minAngle ? _self.minAngle : minAngle // ignore: cast_nullable_to_non_nullable
as double,maxAngle: null == maxAngle ? _self.maxAngle : maxAngle // ignore: cast_nullable_to_non_nullable
as double,hookType: null == hookType ? _self.hookType : hookType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LauncherDef].
extension LauncherDefPatterns on LauncherDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LauncherDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LauncherDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LauncherDef value)  $default,){
final _that = this;
switch (_that) {
case _LauncherDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LauncherDef value)?  $default,){
final _that = this;
switch (_that) {
case _LauncherDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Vec2 position,  double minAngle,  double maxAngle,  String hookType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LauncherDef() when $default != null:
return $default(_that.position,_that.minAngle,_that.maxAngle,_that.hookType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Vec2 position,  double minAngle,  double maxAngle,  String hookType)  $default,) {final _that = this;
switch (_that) {
case _LauncherDef():
return $default(_that.position,_that.minAngle,_that.maxAngle,_that.hookType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Vec2 position,  double minAngle,  double maxAngle,  String hookType)?  $default,) {final _that = this;
switch (_that) {
case _LauncherDef() when $default != null:
return $default(_that.position,_that.minAngle,_that.maxAngle,_that.hookType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LauncherDef implements LauncherDef {
  const _LauncherDef({required this.position, this.minAngle = -180, this.maxAngle = 0, this.hookType = 'normal'});
  factory _LauncherDef.fromJson(Map<String, dynamic> json) => _$LauncherDefFromJson(json);

@override final  Vec2 position;
@override@JsonKey() final  double minAngle;
@override@JsonKey() final  double maxAngle;
@override@JsonKey() final  String hookType;

/// Create a copy of LauncherDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LauncherDefCopyWith<_LauncherDef> get copyWith => __$LauncherDefCopyWithImpl<_LauncherDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LauncherDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LauncherDef&&(identical(other.position, position) || other.position == position)&&(identical(other.minAngle, minAngle) || other.minAngle == minAngle)&&(identical(other.maxAngle, maxAngle) || other.maxAngle == maxAngle)&&(identical(other.hookType, hookType) || other.hookType == hookType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,position,minAngle,maxAngle,hookType);
}

@override
String toString() {
    return 'LauncherDef(position: $position, minAngle: $minAngle, maxAngle: $maxAngle, hookType: $hookType)';
}


}

/// @nodoc
abstract mixin class _$LauncherDefCopyWith<$Res> implements $LauncherDefCopyWith<$Res> {
  factory _$LauncherDefCopyWith(_LauncherDef value, $Res Function(_LauncherDef) _then) = __$LauncherDefCopyWithImpl;
@override @useResult
$Res call({
 Vec2 position, double minAngle, double maxAngle, String hookType
});




}
/// @nodoc
class __$LauncherDefCopyWithImpl<$Res>
    implements _$LauncherDefCopyWith<$Res> {
  __$LauncherDefCopyWithImpl(this._self, this._then);

  final _LauncherDef _self;
  final $Res Function(_LauncherDef) _then;

/// Create a copy of LauncherDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? position = null,Object? minAngle = null,Object? maxAngle = null,Object? hookType = null,}) {
  return _then(_LauncherDef(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,minAngle: null == minAngle ? _self.minAngle : minAngle // ignore: cast_nullable_to_non_nullable
as double,maxAngle: null == maxAngle ? _self.maxAngle : maxAngle // ignore: cast_nullable_to_non_nullable
as double,hookType: null == hookType ? _self.hookType : hookType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MovementDef {

 List<Vec2> get path; double get period; MovementMode get mode; double get phase;
/// Create a copy of MovementDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovementDefCopyWith<MovementDef> get copyWith => _$MovementDefCopyWithImpl<MovementDef>(this as MovementDef, _$identity);

  /// Serializes this MovementDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MovementDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovementDef&&const DeepCollectionEquality().equals(other.path, _this.path)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.phase, _this.phase) || other.phase == _this.phase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MovementDef;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.path),_this.period,_this.mode,_this.phase);
}

@override
String toString() {
  final _this = this as MovementDef;
  return 'MovementDef(path: ${_this.path}, period: ${_this.period}, mode: ${_this.mode}, phase: ${_this.phase})';
}


}

/// @nodoc
abstract mixin class $MovementDefCopyWith<$Res>  {
  factory $MovementDefCopyWith(MovementDef value, $Res Function(MovementDef) _then) = _$MovementDefCopyWithImpl;
@useResult
$Res call({
 List<Vec2> path, double period, MovementMode mode, double phase
});




}
/// @nodoc
class _$MovementDefCopyWithImpl<$Res>
    implements $MovementDefCopyWith<$Res> {
  _$MovementDefCopyWithImpl(this._self, this._then);

  final MovementDef _self;
  final $Res Function(MovementDef) _then;

/// Create a copy of MovementDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? period = null,Object? mode = null,Object? phase = null,}) {
  return _then(MovementDef(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as List<Vec2>,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as double,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as MovementMode,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MovementDef].
extension MovementDefPatterns on MovementDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MovementDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MovementDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MovementDef value)  $default,){
final _that = this;
switch (_that) {
case _MovementDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MovementDef value)?  $default,){
final _that = this;
switch (_that) {
case _MovementDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Vec2> path,  double period,  MovementMode mode,  double phase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MovementDef() when $default != null:
return $default(_that.path,_that.period,_that.mode,_that.phase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Vec2> path,  double period,  MovementMode mode,  double phase)  $default,) {final _that = this;
switch (_that) {
case _MovementDef():
return $default(_that.path,_that.period,_that.mode,_that.phase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Vec2> path,  double period,  MovementMode mode,  double phase)?  $default,) {final _that = this;
switch (_that) {
case _MovementDef() when $default != null:
return $default(_that.path,_that.period,_that.mode,_that.phase);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MovementDef implements MovementDef {
  const _MovementDef({required  List<Vec2> path, required this.period, this.mode = MovementMode.pingpong, this.phase = 0}): _path = path;
  factory _MovementDef.fromJson(Map<String, dynamic> json) => _$MovementDefFromJson(json);

 final  List<Vec2> _path;
@override List<Vec2> get path {
  if (_path is EqualUnmodifiableListView) return _path;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_path);
}

@override final  double period;
@override@JsonKey() final  MovementMode mode;
@override@JsonKey() final  double phase;

/// Create a copy of MovementDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovementDefCopyWith<_MovementDef> get copyWith => __$MovementDefCopyWithImpl<_MovementDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovementDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovementDef&&const DeepCollectionEquality().equals(other.path, _path)&&(identical(other.period, period) || other.period == period)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.phase, phase) || other.phase == phase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_path),period,mode,phase);
}

@override
String toString() {
    return 'MovementDef(path: $path, period: $period, mode: $mode, phase: $phase)';
}


}

/// @nodoc
abstract mixin class _$MovementDefCopyWith<$Res> implements $MovementDefCopyWith<$Res> {
  factory _$MovementDefCopyWith(_MovementDef value, $Res Function(_MovementDef) _then) = __$MovementDefCopyWithImpl;
@override @useResult
$Res call({
 List<Vec2> path, double period, MovementMode mode, double phase
});




}
/// @nodoc
class __$MovementDefCopyWithImpl<$Res>
    implements _$MovementDefCopyWith<$Res> {
  __$MovementDefCopyWithImpl(this._self, this._then);

  final _MovementDef _self;
  final $Res Function(_MovementDef) _then;

/// Create a copy of MovementDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? period = null,Object? mode = null,Object? phase = null,}) {
  return _then(_MovementDef(
path: null == path ? _self._path : path // ignore: cast_nullable_to_non_nullable
as List<Vec2>,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as double,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as MovementMode,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PayloadDef {

 String get id; PayloadKind get kind; Vec2 get position; double get angle; List<String> get tags;@JsonKey(name: 'required') bool get isRequired; Vec2? get initialVelocity;
/// Create a copy of PayloadDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayloadDefCopyWith<PayloadDef> get copyWith => _$PayloadDefCopyWithImpl<PayloadDef>(this as PayloadDef, _$identity);

  /// Serializes this PayloadDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PayloadDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayloadDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.angle, _this.angle) || other.angle == _this.angle)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.isRequired, _this.isRequired) || other.isRequired == _this.isRequired)&&(identical(other.initialVelocity, _this.initialVelocity) || other.initialVelocity == _this.initialVelocity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayloadDef;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.position,_this.angle,const DeepCollectionEquality().hash(_this.tags),_this.isRequired,_this.initialVelocity);
}

@override
String toString() {
  final _this = this as PayloadDef;
  return 'PayloadDef(id: ${_this.id}, kind: ${_this.kind}, position: ${_this.position}, angle: ${_this.angle}, tags: ${_this.tags}, isRequired: ${_this.isRequired}, initialVelocity: ${_this.initialVelocity})';
}


}

/// @nodoc
abstract mixin class $PayloadDefCopyWith<$Res>  {
  factory $PayloadDefCopyWith(PayloadDef value, $Res Function(PayloadDef) _then) = _$PayloadDefCopyWithImpl;
@useResult
$Res call({
 String id, PayloadKind kind, Vec2 position, double angle, List<String> tags,@JsonKey(name: 'required') bool isRequired, Vec2? initialVelocity
});




}
/// @nodoc
class _$PayloadDefCopyWithImpl<$Res>
    implements $PayloadDefCopyWith<$Res> {
  _$PayloadDefCopyWithImpl(this._self, this._then);

  final PayloadDef _self;
  final $Res Function(PayloadDef) _then;

/// Create a copy of PayloadDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? position = null,Object? angle = null,Object? tags = null,Object? isRequired = null,Object? initialVelocity = freezed,}) {
  return _then(PayloadDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayloadKind,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,initialVelocity: freezed == initialVelocity ? _self.initialVelocity : initialVelocity // ignore: cast_nullable_to_non_nullable
as Vec2?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayloadDef].
extension PayloadDefPatterns on PayloadDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayloadDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayloadDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayloadDef value)  $default,){
final _that = this;
switch (_that) {
case _PayloadDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayloadDef value)?  $default,){
final _that = this;
switch (_that) {
case _PayloadDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PayloadKind kind,  Vec2 position,  double angle,  List<String> tags, @JsonKey(name: 'required')  bool isRequired,  Vec2? initialVelocity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayloadDef() when $default != null:
return $default(_that.id,_that.kind,_that.position,_that.angle,_that.tags,_that.isRequired,_that.initialVelocity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PayloadKind kind,  Vec2 position,  double angle,  List<String> tags, @JsonKey(name: 'required')  bool isRequired,  Vec2? initialVelocity)  $default,) {final _that = this;
switch (_that) {
case _PayloadDef():
return $default(_that.id,_that.kind,_that.position,_that.angle,_that.tags,_that.isRequired,_that.initialVelocity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PayloadKind kind,  Vec2 position,  double angle,  List<String> tags, @JsonKey(name: 'required')  bool isRequired,  Vec2? initialVelocity)?  $default,) {final _that = this;
switch (_that) {
case _PayloadDef() when $default != null:
return $default(_that.id,_that.kind,_that.position,_that.angle,_that.tags,_that.isRequired,_that.initialVelocity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayloadDef implements PayloadDef {
  const _PayloadDef({required this.id, required this.kind, required this.position, this.angle = 0,  List<String> tags = const <String>[], @JsonKey(name: 'required') this.isRequired = true, this.initialVelocity}): _tags = tags;
  factory _PayloadDef.fromJson(Map<String, dynamic> json) => _$PayloadDefFromJson(json);

@override final  String id;
@override final  PayloadKind kind;
@override final  Vec2 position;
@override@JsonKey() final  double angle;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'required') final  bool isRequired;
@override final  Vec2? initialVelocity;

/// Create a copy of PayloadDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayloadDefCopyWith<_PayloadDef> get copyWith => __$PayloadDefCopyWithImpl<_PayloadDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayloadDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayloadDef&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.position, position) || other.position == position)&&(identical(other.angle, angle) || other.angle == angle)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.initialVelocity, initialVelocity) || other.initialVelocity == initialVelocity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,position,angle,const DeepCollectionEquality().hash(_tags),isRequired,initialVelocity);
}

@override
String toString() {
    return 'PayloadDef(id: $id, kind: $kind, position: $position, angle: $angle, tags: $tags, isRequired: $isRequired, initialVelocity: $initialVelocity)';
}


}

/// @nodoc
abstract mixin class _$PayloadDefCopyWith<$Res> implements $PayloadDefCopyWith<$Res> {
  factory _$PayloadDefCopyWith(_PayloadDef value, $Res Function(_PayloadDef) _then) = __$PayloadDefCopyWithImpl;
@override @useResult
$Res call({
 String id, PayloadKind kind, Vec2 position, double angle, List<String> tags,@JsonKey(name: 'required') bool isRequired, Vec2? initialVelocity
});




}
/// @nodoc
class __$PayloadDefCopyWithImpl<$Res>
    implements _$PayloadDefCopyWith<$Res> {
  __$PayloadDefCopyWithImpl(this._self, this._then);

  final _PayloadDef _self;
  final $Res Function(_PayloadDef) _then;

/// Create a copy of PayloadDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? position = null,Object? angle = null,Object? tags = null,Object? isRequired = null,Object? initialVelocity = freezed,}) {
  return _then(_PayloadDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayloadKind,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,initialVelocity: freezed == initialVelocity ? _self.initialVelocity : initialVelocity // ignore: cast_nullable_to_non_nullable
as Vec2?,
  ));
}


}


/// @nodoc
mixin _$AnchorDef {

 String get id; Vec2 get position; MovementDef? get movement;
/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnchorDefCopyWith<AnchorDef> get copyWith => _$AnchorDefCopyWithImpl<AnchorDef>(this as AnchorDef, _$identity);

  /// Serializes this AnchorDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AnchorDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnchorDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.movement, _this.movement) || other.movement == _this.movement));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AnchorDef;
  return Object.hash(runtimeType,_this.id,_this.position,_this.movement);
}

@override
String toString() {
  final _this = this as AnchorDef;
  return 'AnchorDef(id: ${_this.id}, position: ${_this.position}, movement: ${_this.movement})';
}


}

/// @nodoc
abstract mixin class $AnchorDefCopyWith<$Res>  {
  factory $AnchorDefCopyWith(AnchorDef value, $Res Function(AnchorDef) _then) = _$AnchorDefCopyWithImpl;
@useResult
$Res call({
 String id, Vec2 position, MovementDef? movement
});


$MovementDefCopyWith<$Res>? get movement;

}
/// @nodoc
class _$AnchorDefCopyWithImpl<$Res>
    implements $AnchorDefCopyWith<$Res> {
  _$AnchorDefCopyWithImpl(this._self, this._then);

  final AnchorDef _self;
  final $Res Function(AnchorDef) _then;

/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? movement = freezed,}) {
  return _then(AnchorDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,movement: freezed == movement ? _self.movement : movement // ignore: cast_nullable_to_non_nullable
as MovementDef?,
  ));
}
/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementDefCopyWith<$Res>? get movement {
    if (_self.movement == null) {
    return null;
  }

  return $MovementDefCopyWith<$Res>(_self.movement!, (value) {
    return _then(_self.copyWith(movement: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnchorDef].
extension AnchorDefPatterns on AnchorDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnchorDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnchorDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnchorDef value)  $default,){
final _that = this;
switch (_that) {
case _AnchorDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnchorDef value)?  $default,){
final _that = this;
switch (_that) {
case _AnchorDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Vec2 position,  MovementDef? movement)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnchorDef() when $default != null:
return $default(_that.id,_that.position,_that.movement);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Vec2 position,  MovementDef? movement)  $default,) {final _that = this;
switch (_that) {
case _AnchorDef():
return $default(_that.id,_that.position,_that.movement);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Vec2 position,  MovementDef? movement)?  $default,) {final _that = this;
switch (_that) {
case _AnchorDef() when $default != null:
return $default(_that.id,_that.position,_that.movement);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnchorDef implements AnchorDef {
  const _AnchorDef({required this.id, required this.position, this.movement});
  factory _AnchorDef.fromJson(Map<String, dynamic> json) => _$AnchorDefFromJson(json);

@override final  String id;
@override final  Vec2 position;
@override final  MovementDef? movement;

/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnchorDefCopyWith<_AnchorDef> get copyWith => __$AnchorDefCopyWithImpl<_AnchorDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnchorDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnchorDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.movement, movement) || other.movement == movement));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,movement);
}

@override
String toString() {
    return 'AnchorDef(id: $id, position: $position, movement: $movement)';
}


}

/// @nodoc
abstract mixin class _$AnchorDefCopyWith<$Res> implements $AnchorDefCopyWith<$Res> {
  factory _$AnchorDefCopyWith(_AnchorDef value, $Res Function(_AnchorDef) _then) = __$AnchorDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, MovementDef? movement
});


@override $MovementDefCopyWith<$Res>? get movement;

}
/// @nodoc
class __$AnchorDefCopyWithImpl<$Res>
    implements _$AnchorDefCopyWith<$Res> {
  __$AnchorDefCopyWithImpl(this._self, this._then);

  final _AnchorDef _self;
  final $Res Function(_AnchorDef) _then;

/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? movement = freezed,}) {
  return _then(_AnchorDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,movement: freezed == movement ? _self.movement : movement // ignore: cast_nullable_to_non_nullable
as MovementDef?,
  ));
}

/// Create a copy of AnchorDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementDefCopyWith<$Res>? get movement {
    if (_self.movement == null) {
    return null;
  }

  return $MovementDefCopyWith<$Res>(_self.movement!, (value) {
    return _then(_self.copyWith(movement: value));
  });
}
}


/// @nodoc
mixin _$TargetDef {

 String get id; TargetKind get kind; Vec2 get position; Vec2 get size; List<String> get accepts; double get angle;
/// Create a copy of TargetDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TargetDefCopyWith<TargetDef> get copyWith => _$TargetDefCopyWithImpl<TargetDef>(this as TargetDef, _$identity);

  /// Serializes this TargetDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TargetDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TargetDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.size, _this.size) || other.size == _this.size)&&const DeepCollectionEquality().equals(other.accepts, _this.accepts)&&(identical(other.angle, _this.angle) || other.angle == _this.angle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TargetDef;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.position,_this.size,const DeepCollectionEquality().hash(_this.accepts),_this.angle);
}

@override
String toString() {
  final _this = this as TargetDef;
  return 'TargetDef(id: ${_this.id}, kind: ${_this.kind}, position: ${_this.position}, size: ${_this.size}, accepts: ${_this.accepts}, angle: ${_this.angle})';
}


}

/// @nodoc
abstract mixin class $TargetDefCopyWith<$Res>  {
  factory $TargetDefCopyWith(TargetDef value, $Res Function(TargetDef) _then) = _$TargetDefCopyWithImpl;
@useResult
$Res call({
 String id, TargetKind kind, Vec2 position, Vec2 size, List<String> accepts, double angle
});




}
/// @nodoc
class _$TargetDefCopyWithImpl<$Res>
    implements $TargetDefCopyWith<$Res> {
  _$TargetDefCopyWithImpl(this._self, this._then);

  final TargetDef _self;
  final $Res Function(TargetDef) _then;

/// Create a copy of TargetDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? position = null,Object? size = null,Object? accepts = null,Object? angle = null,}) {
  return _then(TargetDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TargetKind,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,accepts: null == accepts ? _self.accepts : accepts // ignore: cast_nullable_to_non_nullable
as List<String>,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TargetDef].
extension TargetDefPatterns on TargetDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TargetDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TargetDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TargetDef value)  $default,){
final _that = this;
switch (_that) {
case _TargetDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TargetDef value)?  $default,){
final _that = this;
switch (_that) {
case _TargetDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TargetKind kind,  Vec2 position,  Vec2 size,  List<String> accepts,  double angle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TargetDef() when $default != null:
return $default(_that.id,_that.kind,_that.position,_that.size,_that.accepts,_that.angle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TargetKind kind,  Vec2 position,  Vec2 size,  List<String> accepts,  double angle)  $default,) {final _that = this;
switch (_that) {
case _TargetDef():
return $default(_that.id,_that.kind,_that.position,_that.size,_that.accepts,_that.angle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TargetKind kind,  Vec2 position,  Vec2 size,  List<String> accepts,  double angle)?  $default,) {final _that = this;
switch (_that) {
case _TargetDef() when $default != null:
return $default(_that.id,_that.kind,_that.position,_that.size,_that.accepts,_that.angle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TargetDef implements TargetDef {
  const _TargetDef({required this.id, required this.kind, required this.position, required this.size, required  List<String> accepts, this.angle = 0}): _accepts = accepts;
  factory _TargetDef.fromJson(Map<String, dynamic> json) => _$TargetDefFromJson(json);

@override final  String id;
@override final  TargetKind kind;
@override final  Vec2 position;
@override final  Vec2 size;
 final  List<String> _accepts;
@override List<String> get accepts {
  if (_accepts is EqualUnmodifiableListView) return _accepts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accepts);
}

@override@JsonKey() final  double angle;

/// Create a copy of TargetDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TargetDefCopyWith<_TargetDef> get copyWith => __$TargetDefCopyWithImpl<_TargetDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TargetDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TargetDef&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other.accepts, _accepts)&&(identical(other.angle, angle) || other.angle == angle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,position,size,const DeepCollectionEquality().hash(_accepts),angle);
}

@override
String toString() {
    return 'TargetDef(id: $id, kind: $kind, position: $position, size: $size, accepts: $accepts, angle: $angle)';
}


}

/// @nodoc
abstract mixin class _$TargetDefCopyWith<$Res> implements $TargetDefCopyWith<$Res> {
  factory _$TargetDefCopyWith(_TargetDef value, $Res Function(_TargetDef) _then) = __$TargetDefCopyWithImpl;
@override @useResult
$Res call({
 String id, TargetKind kind, Vec2 position, Vec2 size, List<String> accepts, double angle
});




}
/// @nodoc
class __$TargetDefCopyWithImpl<$Res>
    implements _$TargetDefCopyWith<$Res> {
  __$TargetDefCopyWithImpl(this._self, this._then);

  final _TargetDef _self;
  final $Res Function(_TargetDef) _then;

/// Create a copy of TargetDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? position = null,Object? size = null,Object? accepts = null,Object? angle = null,}) {
  return _then(_TargetDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TargetKind,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,accepts: null == accepts ? _self._accepts : accepts // ignore: cast_nullable_to_non_nullable
as List<String>,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

SolidDef _$SolidDefFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'box':
          return BoxSolidDef.fromJson(
            json
          );
                case 'circle':
          return CircleSolidDef.fromJson(
            json
          );
                case 'poly':
          return PolySolidDef.fromJson(
            json
          );
                case 'chain':
          return ChainSolidDef.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'SolidDef',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$SolidDef {

 String get id; SolidMaterial get material;
/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SolidDefCopyWith<SolidDef> get copyWith => _$SolidDefCopyWithImpl<SolidDef>(this as SolidDef, _$identity);

  /// Serializes this SolidDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SolidDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SolidDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.material, _this.material) || other.material == _this.material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SolidDef;
  return Object.hash(runtimeType,_this.id,_this.material);
}

@override
String toString() {
  final _this = this as SolidDef;
  return 'SolidDef(id: ${_this.id}, material: ${_this.material})';
}


}

/// @nodoc
abstract mixin class $SolidDefCopyWith<$Res>  {
  factory $SolidDefCopyWith(SolidDef value, $Res Function(SolidDef) _then) = _$SolidDefCopyWithImpl;
@useResult
$Res call({
 String id, SolidMaterial material
});




}
/// @nodoc
class _$SolidDefCopyWithImpl<$Res>
    implements $SolidDefCopyWith<$Res> {
  _$SolidDefCopyWithImpl(this._self, this._then);

  final SolidDef _self;
  final $Res Function(SolidDef) _then;

/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? material = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as SolidMaterial,
  ));
}

}


/// Adds pattern-matching-related methods to [SolidDef].
extension SolidDefPatterns on SolidDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BoxSolidDef value)?  box,TResult Function( CircleSolidDef value)?  circle,TResult Function( PolySolidDef value)?  poly,TResult Function( ChainSolidDef value)?  chain,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BoxSolidDef() when box != null:
return box(_that);case CircleSolidDef() when circle != null:
return circle(_that);case PolySolidDef() when poly != null:
return poly(_that);case ChainSolidDef() when chain != null:
return chain(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BoxSolidDef value)  box,required TResult Function( CircleSolidDef value)  circle,required TResult Function( PolySolidDef value)  poly,required TResult Function( ChainSolidDef value)  chain,}){
final _that = this;
switch (_that) {
case BoxSolidDef():
return box(_that);case CircleSolidDef():
return circle(_that);case PolySolidDef():
return poly(_that);case ChainSolidDef():
return chain(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BoxSolidDef value)?  box,TResult? Function( CircleSolidDef value)?  circle,TResult? Function( PolySolidDef value)?  poly,TResult? Function( ChainSolidDef value)?  chain,}){
final _that = this;
switch (_that) {
case BoxSolidDef() when box != null:
return box(_that);case CircleSolidDef() when circle != null:
return circle(_that);case PolySolidDef() when poly != null:
return poly(_that);case ChainSolidDef() when chain != null:
return chain(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  Vec2 position,  Vec2 size,  double angle,  SolidMaterial material)?  box,TResult Function( String id,  Vec2 position,  double radius,  SolidMaterial material)?  circle,TResult Function( String id,  List<Vec2> points,  SolidMaterial material)?  poly,TResult Function( String id,  List<Vec2> points,  SolidMaterial material)?  chain,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BoxSolidDef() when box != null:
return box(_that.id,_that.position,_that.size,_that.angle,_that.material);case CircleSolidDef() when circle != null:
return circle(_that.id,_that.position,_that.radius,_that.material);case PolySolidDef() when poly != null:
return poly(_that.id,_that.points,_that.material);case ChainSolidDef() when chain != null:
return chain(_that.id,_that.points,_that.material);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  Vec2 position,  Vec2 size,  double angle,  SolidMaterial material)  box,required TResult Function( String id,  Vec2 position,  double radius,  SolidMaterial material)  circle,required TResult Function( String id,  List<Vec2> points,  SolidMaterial material)  poly,required TResult Function( String id,  List<Vec2> points,  SolidMaterial material)  chain,}) {final _that = this;
switch (_that) {
case BoxSolidDef():
return box(_that.id,_that.position,_that.size,_that.angle,_that.material);case CircleSolidDef():
return circle(_that.id,_that.position,_that.radius,_that.material);case PolySolidDef():
return poly(_that.id,_that.points,_that.material);case ChainSolidDef():
return chain(_that.id,_that.points,_that.material);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  Vec2 position,  Vec2 size,  double angle,  SolidMaterial material)?  box,TResult? Function( String id,  Vec2 position,  double radius,  SolidMaterial material)?  circle,TResult? Function( String id,  List<Vec2> points,  SolidMaterial material)?  poly,TResult? Function( String id,  List<Vec2> points,  SolidMaterial material)?  chain,}) {final _that = this;
switch (_that) {
case BoxSolidDef() when box != null:
return box(_that.id,_that.position,_that.size,_that.angle,_that.material);case CircleSolidDef() when circle != null:
return circle(_that.id,_that.position,_that.radius,_that.material);case PolySolidDef() when poly != null:
return poly(_that.id,_that.points,_that.material);case ChainSolidDef() when chain != null:
return chain(_that.id,_that.points,_that.material);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class BoxSolidDef implements SolidDef {
  const BoxSolidDef({required this.id, required this.position, required this.size, this.angle = 0, this.material = SolidMaterial.wood,  String? $type}): $type = $type ?? 'box';
  factory BoxSolidDef.fromJson(Map<String, dynamic> json) => _$BoxSolidDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
@JsonKey() final  double angle;
@override@JsonKey() final  SolidMaterial material;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoxSolidDefCopyWith<BoxSolidDef> get copyWith => _$BoxSolidDefCopyWithImpl<BoxSolidDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoxSolidDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BoxSolidDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.material, material) || other.material == material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,angle,material);
}

@override
String toString() {
    return 'SolidDef.box(id: $id, position: $position, size: $size, angle: $angle, material: $material)';
}


}

/// @nodoc
abstract mixin class $BoxSolidDefCopyWith<$Res> implements $SolidDefCopyWith<$Res> {
  factory $BoxSolidDefCopyWith(BoxSolidDef value, $Res Function(BoxSolidDef) _then) = _$BoxSolidDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double angle, SolidMaterial material
});




}
/// @nodoc
class _$BoxSolidDefCopyWithImpl<$Res>
    implements $BoxSolidDefCopyWith<$Res> {
  _$BoxSolidDefCopyWithImpl(this._self, this._then);

  final BoxSolidDef _self;
  final $Res Function(BoxSolidDef) _then;

/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? angle = null,Object? material = null,}) {
  return _then(BoxSolidDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as SolidMaterial,
  ));
}


}

/// @nodoc
@JsonSerializable()

class CircleSolidDef implements SolidDef {
  const CircleSolidDef({required this.id, required this.position, required this.radius, this.material = SolidMaterial.wood,  String? $type}): $type = $type ?? 'circle';
  factory CircleSolidDef.fromJson(Map<String, dynamic> json) => _$CircleSolidDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double radius;
@override@JsonKey() final  SolidMaterial material;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSolidDefCopyWith<CircleSolidDef> get copyWith => _$CircleSolidDefCopyWithImpl<CircleSolidDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CircleSolidDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSolidDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.radius, radius) || other.radius == radius)&&(identical(other.material, material) || other.material == material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,radius,material);
}

@override
String toString() {
    return 'SolidDef.circle(id: $id, position: $position, radius: $radius, material: $material)';
}


}

/// @nodoc
abstract mixin class $CircleSolidDefCopyWith<$Res> implements $SolidDefCopyWith<$Res> {
  factory $CircleSolidDefCopyWith(CircleSolidDef value, $Res Function(CircleSolidDef) _then) = _$CircleSolidDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double radius, SolidMaterial material
});




}
/// @nodoc
class _$CircleSolidDefCopyWithImpl<$Res>
    implements $CircleSolidDefCopyWith<$Res> {
  _$CircleSolidDefCopyWithImpl(this._self, this._then);

  final CircleSolidDef _self;
  final $Res Function(CircleSolidDef) _then;

/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? radius = null,Object? material = null,}) {
  return _then(CircleSolidDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as SolidMaterial,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PolySolidDef implements SolidDef {
  const PolySolidDef({required this.id, required  List<Vec2> points, this.material = SolidMaterial.wood,  String? $type}): _points = points,$type = $type ?? 'poly';
  factory PolySolidDef.fromJson(Map<String, dynamic> json) => _$PolySolidDefFromJson(json);

@override final  String id;
 final  List<Vec2> _points;
 List<Vec2> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  SolidMaterial material;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PolySolidDefCopyWith<PolySolidDef> get copyWith => _$PolySolidDefCopyWithImpl<PolySolidDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PolySolidDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PolySolidDef&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.material, material) || other.material == material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_points),material);
}

@override
String toString() {
    return 'SolidDef.poly(id: $id, points: $points, material: $material)';
}


}

/// @nodoc
abstract mixin class $PolySolidDefCopyWith<$Res> implements $SolidDefCopyWith<$Res> {
  factory $PolySolidDefCopyWith(PolySolidDef value, $Res Function(PolySolidDef) _then) = _$PolySolidDefCopyWithImpl;
@override @useResult
$Res call({
 String id, List<Vec2> points, SolidMaterial material
});




}
/// @nodoc
class _$PolySolidDefCopyWithImpl<$Res>
    implements $PolySolidDefCopyWith<$Res> {
  _$PolySolidDefCopyWithImpl(this._self, this._then);

  final PolySolidDef _self;
  final $Res Function(PolySolidDef) _then;

/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? points = null,Object? material = null,}) {
  return _then(PolySolidDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<Vec2>,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as SolidMaterial,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ChainSolidDef implements SolidDef {
  const ChainSolidDef({required this.id, required  List<Vec2> points, this.material = SolidMaterial.wood,  String? $type}): _points = points,$type = $type ?? 'chain';
  factory ChainSolidDef.fromJson(Map<String, dynamic> json) => _$ChainSolidDefFromJson(json);

@override final  String id;
 final  List<Vec2> _points;
 List<Vec2> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  SolidMaterial material;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChainSolidDefCopyWith<ChainSolidDef> get copyWith => _$ChainSolidDefCopyWithImpl<ChainSolidDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChainSolidDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChainSolidDef&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.material, material) || other.material == material));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_points),material);
}

@override
String toString() {
    return 'SolidDef.chain(id: $id, points: $points, material: $material)';
}


}

/// @nodoc
abstract mixin class $ChainSolidDefCopyWith<$Res> implements $SolidDefCopyWith<$Res> {
  factory $ChainSolidDefCopyWith(ChainSolidDef value, $Res Function(ChainSolidDef) _then) = _$ChainSolidDefCopyWithImpl;
@override @useResult
$Res call({
 String id, List<Vec2> points, SolidMaterial material
});




}
/// @nodoc
class _$ChainSolidDefCopyWithImpl<$Res>
    implements $ChainSolidDefCopyWith<$Res> {
  _$ChainSolidDefCopyWithImpl(this._self, this._then);

  final ChainSolidDef _self;
  final $Res Function(ChainSolidDef) _then;

/// Create a copy of SolidDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? points = null,Object? material = null,}) {
  return _then(ChainSolidDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<Vec2>,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as SolidMaterial,
  ));
}


}


/// @nodoc
mixin _$LinkDef {

 String get targetId; LinkAction get action;
/// Create a copy of LinkDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkDefCopyWith<LinkDef> get copyWith => _$LinkDefCopyWithImpl<LinkDef>(this as LinkDef, _$identity);

  /// Serializes this LinkDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LinkDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkDef&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.action, _this.action) || other.action == _this.action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LinkDef;
  return Object.hash(runtimeType,_this.targetId,_this.action);
}

@override
String toString() {
  final _this = this as LinkDef;
  return 'LinkDef(targetId: ${_this.targetId}, action: ${_this.action})';
}


}

/// @nodoc
abstract mixin class $LinkDefCopyWith<$Res>  {
  factory $LinkDefCopyWith(LinkDef value, $Res Function(LinkDef) _then) = _$LinkDefCopyWithImpl;
@useResult
$Res call({
 String targetId, LinkAction action
});




}
/// @nodoc
class _$LinkDefCopyWithImpl<$Res>
    implements $LinkDefCopyWith<$Res> {
  _$LinkDefCopyWithImpl(this._self, this._then);

  final LinkDef _self;
  final $Res Function(LinkDef) _then;

/// Create a copy of LinkDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetId = null,Object? action = null,}) {
  return _then(LinkDef(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as LinkAction,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkDef].
extension LinkDefPatterns on LinkDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkDef value)  $default,){
final _that = this;
switch (_that) {
case _LinkDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkDef value)?  $default,){
final _that = this;
switch (_that) {
case _LinkDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetId,  LinkAction action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkDef() when $default != null:
return $default(_that.targetId,_that.action);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetId,  LinkAction action)  $default,) {final _that = this;
switch (_that) {
case _LinkDef():
return $default(_that.targetId,_that.action);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetId,  LinkAction action)?  $default,) {final _that = this;
switch (_that) {
case _LinkDef() when $default != null:
return $default(_that.targetId,_that.action);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LinkDef implements LinkDef {
  const _LinkDef({required this.targetId, required this.action});
  factory _LinkDef.fromJson(Map<String, dynamic> json) => _$LinkDefFromJson(json);

@override final  String targetId;
@override final  LinkAction action;

/// Create a copy of LinkDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkDefCopyWith<_LinkDef> get copyWith => __$LinkDefCopyWithImpl<_LinkDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkDef&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.action, action) || other.action == action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,targetId,action);
}

@override
String toString() {
    return 'LinkDef(targetId: $targetId, action: $action)';
}


}

/// @nodoc
abstract mixin class _$LinkDefCopyWith<$Res> implements $LinkDefCopyWith<$Res> {
  factory _$LinkDefCopyWith(_LinkDef value, $Res Function(_LinkDef) _then) = __$LinkDefCopyWithImpl;
@override @useResult
$Res call({
 String targetId, LinkAction action
});




}
/// @nodoc
class __$LinkDefCopyWithImpl<$Res>
    implements _$LinkDefCopyWith<$Res> {
  __$LinkDefCopyWithImpl(this._self, this._then);

  final _LinkDef _self;
  final $Res Function(_LinkDef) _then;

/// Create a copy of LinkDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetId = null,Object? action = null,}) {
  return _then(_LinkDef(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as LinkAction,
  ));
}


}


/// @nodoc
mixin _$PulleyPlatformDef {

 Vec2 get position; Vec2 get size;
/// Create a copy of PulleyPlatformDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PulleyPlatformDefCopyWith<PulleyPlatformDef> get copyWith => _$PulleyPlatformDefCopyWithImpl<PulleyPlatformDef>(this as PulleyPlatformDef, _$identity);

  /// Serializes this PulleyPlatformDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PulleyPlatformDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PulleyPlatformDef&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.size, _this.size) || other.size == _this.size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PulleyPlatformDef;
  return Object.hash(runtimeType,_this.position,_this.size);
}

@override
String toString() {
  final _this = this as PulleyPlatformDef;
  return 'PulleyPlatformDef(position: ${_this.position}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $PulleyPlatformDefCopyWith<$Res>  {
  factory $PulleyPlatformDefCopyWith(PulleyPlatformDef value, $Res Function(PulleyPlatformDef) _then) = _$PulleyPlatformDefCopyWithImpl;
@useResult
$Res call({
 Vec2 position, Vec2 size
});




}
/// @nodoc
class _$PulleyPlatformDefCopyWithImpl<$Res>
    implements $PulleyPlatformDefCopyWith<$Res> {
  _$PulleyPlatformDefCopyWithImpl(this._self, this._then);

  final PulleyPlatformDef _self;
  final $Res Function(PulleyPlatformDef) _then;

/// Create a copy of PulleyPlatformDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? position = null,Object? size = null,}) {
  return _then(PulleyPlatformDef(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}

}


/// Adds pattern-matching-related methods to [PulleyPlatformDef].
extension PulleyPlatformDefPatterns on PulleyPlatformDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PulleyPlatformDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PulleyPlatformDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PulleyPlatformDef value)  $default,){
final _that = this;
switch (_that) {
case _PulleyPlatformDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PulleyPlatformDef value)?  $default,){
final _that = this;
switch (_that) {
case _PulleyPlatformDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Vec2 position,  Vec2 size)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PulleyPlatformDef() when $default != null:
return $default(_that.position,_that.size);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Vec2 position,  Vec2 size)  $default,) {final _that = this;
switch (_that) {
case _PulleyPlatformDef():
return $default(_that.position,_that.size);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Vec2 position,  Vec2 size)?  $default,) {final _that = this;
switch (_that) {
case _PulleyPlatformDef() when $default != null:
return $default(_that.position,_that.size);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PulleyPlatformDef implements PulleyPlatformDef {
  const _PulleyPlatformDef({required this.position, required this.size});
  factory _PulleyPlatformDef.fromJson(Map<String, dynamic> json) => _$PulleyPlatformDefFromJson(json);

@override final  Vec2 position;
@override final  Vec2 size;

/// Create a copy of PulleyPlatformDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PulleyPlatformDefCopyWith<_PulleyPlatformDef> get copyWith => __$PulleyPlatformDefCopyWithImpl<_PulleyPlatformDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PulleyPlatformDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PulleyPlatformDef&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,position,size);
}

@override
String toString() {
    return 'PulleyPlatformDef(position: $position, size: $size)';
}


}

/// @nodoc
abstract mixin class _$PulleyPlatformDefCopyWith<$Res> implements $PulleyPlatformDefCopyWith<$Res> {
  factory _$PulleyPlatformDefCopyWith(_PulleyPlatformDef value, $Res Function(_PulleyPlatformDef) _then) = __$PulleyPlatformDefCopyWithImpl;
@override @useResult
$Res call({
 Vec2 position, Vec2 size
});




}
/// @nodoc
class __$PulleyPlatformDefCopyWithImpl<$Res>
    implements _$PulleyPlatformDefCopyWith<$Res> {
  __$PulleyPlatformDefCopyWithImpl(this._self, this._then);

  final _PulleyPlatformDef _self;
  final $Res Function(_PulleyPlatformDef) _then;

/// Create a copy of PulleyPlatformDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? position = null,Object? size = null,}) {
  return _then(_PulleyPlatformDef(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}


}

MechanismDef _$MechanismDefFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'lever':
          return LeverDef.fromJson(
            json
          );
                case 'gate':
          return GateDef.fromJson(
            json
          );
                case 'platform':
          return PlatformDef.fromJson(
            json
          );
                case 'pulley':
          return PulleyDef.fromJson(
            json
          );
                case 'seesaw':
          return SeesawDef.fromJson(
            json
          );
                case 'spring':
          return SpringDef.fromJson(
            json
          );
                case 'button':
          return ButtonDef.fromJson(
            json
          );
                case 'conveyor':
          return ConveyorDef.fromJson(
            json
          );
                case 'cog':
          return CogDef.fromJson(
            json
          );
                case 'fallingPlatform':
          return FallingPlatformDef.fromJson(
            json
          );
                case 'branch':
          return BranchDef.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'kind',
  'MechanismDef',
  'Invalid union type "${json['kind']}"!'
);
        }
      
}

/// @nodoc
mixin _$MechanismDef {

 String get id;
/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MechanismDefCopyWith<MechanismDef> get copyWith => _$MechanismDefCopyWithImpl<MechanismDef>(this as MechanismDef, _$identity);

  /// Serializes this MechanismDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MechanismDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MechanismDef&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MechanismDef;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as MechanismDef;
  return 'MechanismDef(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $MechanismDefCopyWith<$Res>  {
  factory $MechanismDefCopyWith(MechanismDef value, $Res Function(MechanismDef) _then) = _$MechanismDefCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$MechanismDefCopyWithImpl<$Res>
    implements $MechanismDefCopyWith<$Res> {
  _$MechanismDefCopyWithImpl(this._self, this._then);

  final MechanismDef _self;
  final $Res Function(MechanismDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MechanismDef].
extension MechanismDefPatterns on MechanismDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LeverDef value)?  lever,TResult Function( GateDef value)?  gate,TResult Function( PlatformDef value)?  platform,TResult Function( PulleyDef value)?  pulley,TResult Function( SeesawDef value)?  seesaw,TResult Function( SpringDef value)?  spring,TResult Function( ButtonDef value)?  button,TResult Function( ConveyorDef value)?  conveyor,TResult Function( CogDef value)?  cog,TResult Function( FallingPlatformDef value)?  fallingPlatform,TResult Function( BranchDef value)?  branch,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LeverDef() when lever != null:
return lever(_that);case GateDef() when gate != null:
return gate(_that);case PlatformDef() when platform != null:
return platform(_that);case PulleyDef() when pulley != null:
return pulley(_that);case SeesawDef() when seesaw != null:
return seesaw(_that);case SpringDef() when spring != null:
return spring(_that);case ButtonDef() when button != null:
return button(_that);case ConveyorDef() when conveyor != null:
return conveyor(_that);case CogDef() when cog != null:
return cog(_that);case FallingPlatformDef() when fallingPlatform != null:
return fallingPlatform(_that);case BranchDef() when branch != null:
return branch(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LeverDef value)  lever,required TResult Function( GateDef value)  gate,required TResult Function( PlatformDef value)  platform,required TResult Function( PulleyDef value)  pulley,required TResult Function( SeesawDef value)  seesaw,required TResult Function( SpringDef value)  spring,required TResult Function( ButtonDef value)  button,required TResult Function( ConveyorDef value)  conveyor,required TResult Function( CogDef value)  cog,required TResult Function( FallingPlatformDef value)  fallingPlatform,required TResult Function( BranchDef value)  branch,}){
final _that = this;
switch (_that) {
case LeverDef():
return lever(_that);case GateDef():
return gate(_that);case PlatformDef():
return platform(_that);case PulleyDef():
return pulley(_that);case SeesawDef():
return seesaw(_that);case SpringDef():
return spring(_that);case ButtonDef():
return button(_that);case ConveyorDef():
return conveyor(_that);case CogDef():
return cog(_that);case FallingPlatformDef():
return fallingPlatform(_that);case BranchDef():
return branch(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LeverDef value)?  lever,TResult? Function( GateDef value)?  gate,TResult? Function( PlatformDef value)?  platform,TResult? Function( PulleyDef value)?  pulley,TResult? Function( SeesawDef value)?  seesaw,TResult? Function( SpringDef value)?  spring,TResult? Function( ButtonDef value)?  button,TResult? Function( ConveyorDef value)?  conveyor,TResult? Function( CogDef value)?  cog,TResult? Function( FallingPlatformDef value)?  fallingPlatform,TResult? Function( BranchDef value)?  branch,}){
final _that = this;
switch (_that) {
case LeverDef() when lever != null:
return lever(_that);case GateDef() when gate != null:
return gate(_that);case PlatformDef() when platform != null:
return platform(_that);case PulleyDef() when pulley != null:
return pulley(_that);case SeesawDef() when seesaw != null:
return seesaw(_that);case SpringDef() when spring != null:
return spring(_that);case ButtonDef() when button != null:
return button(_that);case ConveyorDef() when conveyor != null:
return conveyor(_that);case CogDef() when cog != null:
return cog(_that);case FallingPlatformDef() when fallingPlatform != null:
return fallingPlatform(_that);case BranchDef() when branch != null:
return branch(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  Vec2 position,  double handleLength,  double restAngle,  double triggerAngle,  List<LinkDef> links)?  lever,TResult Function( String id,  Vec2 position,  Vec2 size,  Vec2 openOffset,  double speed,  bool startsOpen)?  gate,TResult Function( String id,  Vec2 position,  Vec2 size,  MovementDef movement,  bool triggered)?  platform,TResult Function( String id,  PulleyPlatformDef platformA,  PulleyPlatformDef platformB,  double ratio,  double travel)?  pulley,TResult Function( String id,  Vec2 position,  Vec2 size,  Vec2 pivot)?  seesaw,TResult Function( String id,  Vec2 position,  double power,  double angle)?  spring,TResult Function( String id,  Vec2 position,  Vec2 size,  double massThreshold,  List<LinkDef> links)?  button,TResult Function( String id,  Vec2 position,  Vec2 size,  double speed,  bool running)?  conveyor,TResult Function( String id,  Vec2 position,  double radius,  double speed,  int teeth,  bool running)?  cog,TResult Function( String id,  Vec2 position,  Vec2 size,  double angle,  double fallDelay)?  fallingPlatform,TResult Function( String id,  Vec2 position,  double length,  double angle,  double stiffness,  double damping,  double? breakForce)?  branch,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LeverDef() when lever != null:
return lever(_that.id,_that.position,_that.handleLength,_that.restAngle,_that.triggerAngle,_that.links);case GateDef() when gate != null:
return gate(_that.id,_that.position,_that.size,_that.openOffset,_that.speed,_that.startsOpen);case PlatformDef() when platform != null:
return platform(_that.id,_that.position,_that.size,_that.movement,_that.triggered);case PulleyDef() when pulley != null:
return pulley(_that.id,_that.platformA,_that.platformB,_that.ratio,_that.travel);case SeesawDef() when seesaw != null:
return seesaw(_that.id,_that.position,_that.size,_that.pivot);case SpringDef() when spring != null:
return spring(_that.id,_that.position,_that.power,_that.angle);case ButtonDef() when button != null:
return button(_that.id,_that.position,_that.size,_that.massThreshold,_that.links);case ConveyorDef() when conveyor != null:
return conveyor(_that.id,_that.position,_that.size,_that.speed,_that.running);case CogDef() when cog != null:
return cog(_that.id,_that.position,_that.radius,_that.speed,_that.teeth,_that.running);case FallingPlatformDef() when fallingPlatform != null:
return fallingPlatform(_that.id,_that.position,_that.size,_that.angle,_that.fallDelay);case BranchDef() when branch != null:
return branch(_that.id,_that.position,_that.length,_that.angle,_that.stiffness,_that.damping,_that.breakForce);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  Vec2 position,  double handleLength,  double restAngle,  double triggerAngle,  List<LinkDef> links)  lever,required TResult Function( String id,  Vec2 position,  Vec2 size,  Vec2 openOffset,  double speed,  bool startsOpen)  gate,required TResult Function( String id,  Vec2 position,  Vec2 size,  MovementDef movement,  bool triggered)  platform,required TResult Function( String id,  PulleyPlatformDef platformA,  PulleyPlatformDef platformB,  double ratio,  double travel)  pulley,required TResult Function( String id,  Vec2 position,  Vec2 size,  Vec2 pivot)  seesaw,required TResult Function( String id,  Vec2 position,  double power,  double angle)  spring,required TResult Function( String id,  Vec2 position,  Vec2 size,  double massThreshold,  List<LinkDef> links)  button,required TResult Function( String id,  Vec2 position,  Vec2 size,  double speed,  bool running)  conveyor,required TResult Function( String id,  Vec2 position,  double radius,  double speed,  int teeth,  bool running)  cog,required TResult Function( String id,  Vec2 position,  Vec2 size,  double angle,  double fallDelay)  fallingPlatform,required TResult Function( String id,  Vec2 position,  double length,  double angle,  double stiffness,  double damping,  double? breakForce)  branch,}) {final _that = this;
switch (_that) {
case LeverDef():
return lever(_that.id,_that.position,_that.handleLength,_that.restAngle,_that.triggerAngle,_that.links);case GateDef():
return gate(_that.id,_that.position,_that.size,_that.openOffset,_that.speed,_that.startsOpen);case PlatformDef():
return platform(_that.id,_that.position,_that.size,_that.movement,_that.triggered);case PulleyDef():
return pulley(_that.id,_that.platformA,_that.platformB,_that.ratio,_that.travel);case SeesawDef():
return seesaw(_that.id,_that.position,_that.size,_that.pivot);case SpringDef():
return spring(_that.id,_that.position,_that.power,_that.angle);case ButtonDef():
return button(_that.id,_that.position,_that.size,_that.massThreshold,_that.links);case ConveyorDef():
return conveyor(_that.id,_that.position,_that.size,_that.speed,_that.running);case CogDef():
return cog(_that.id,_that.position,_that.radius,_that.speed,_that.teeth,_that.running);case FallingPlatformDef():
return fallingPlatform(_that.id,_that.position,_that.size,_that.angle,_that.fallDelay);case BranchDef():
return branch(_that.id,_that.position,_that.length,_that.angle,_that.stiffness,_that.damping,_that.breakForce);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  Vec2 position,  double handleLength,  double restAngle,  double triggerAngle,  List<LinkDef> links)?  lever,TResult? Function( String id,  Vec2 position,  Vec2 size,  Vec2 openOffset,  double speed,  bool startsOpen)?  gate,TResult? Function( String id,  Vec2 position,  Vec2 size,  MovementDef movement,  bool triggered)?  platform,TResult? Function( String id,  PulleyPlatformDef platformA,  PulleyPlatformDef platformB,  double ratio,  double travel)?  pulley,TResult? Function( String id,  Vec2 position,  Vec2 size,  Vec2 pivot)?  seesaw,TResult? Function( String id,  Vec2 position,  double power,  double angle)?  spring,TResult? Function( String id,  Vec2 position,  Vec2 size,  double massThreshold,  List<LinkDef> links)?  button,TResult? Function( String id,  Vec2 position,  Vec2 size,  double speed,  bool running)?  conveyor,TResult? Function( String id,  Vec2 position,  double radius,  double speed,  int teeth,  bool running)?  cog,TResult? Function( String id,  Vec2 position,  Vec2 size,  double angle,  double fallDelay)?  fallingPlatform,TResult? Function( String id,  Vec2 position,  double length,  double angle,  double stiffness,  double damping,  double? breakForce)?  branch,}) {final _that = this;
switch (_that) {
case LeverDef() when lever != null:
return lever(_that.id,_that.position,_that.handleLength,_that.restAngle,_that.triggerAngle,_that.links);case GateDef() when gate != null:
return gate(_that.id,_that.position,_that.size,_that.openOffset,_that.speed,_that.startsOpen);case PlatformDef() when platform != null:
return platform(_that.id,_that.position,_that.size,_that.movement,_that.triggered);case PulleyDef() when pulley != null:
return pulley(_that.id,_that.platformA,_that.platformB,_that.ratio,_that.travel);case SeesawDef() when seesaw != null:
return seesaw(_that.id,_that.position,_that.size,_that.pivot);case SpringDef() when spring != null:
return spring(_that.id,_that.position,_that.power,_that.angle);case ButtonDef() when button != null:
return button(_that.id,_that.position,_that.size,_that.massThreshold,_that.links);case ConveyorDef() when conveyor != null:
return conveyor(_that.id,_that.position,_that.size,_that.speed,_that.running);case CogDef() when cog != null:
return cog(_that.id,_that.position,_that.radius,_that.speed,_that.teeth,_that.running);case FallingPlatformDef() when fallingPlatform != null:
return fallingPlatform(_that.id,_that.position,_that.size,_that.angle,_that.fallDelay);case BranchDef() when branch != null:
return branch(_that.id,_that.position,_that.length,_that.angle,_that.stiffness,_that.damping,_that.breakForce);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class LeverDef implements MechanismDef {
  const LeverDef({required this.id, required this.position, required this.handleLength, required this.restAngle, required this.triggerAngle,  List<LinkDef> links = const <LinkDef>[],  String? $type}): _links = links,$type = $type ?? 'lever';
  factory LeverDef.fromJson(Map<String, dynamic> json) => _$LeverDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double handleLength;
 final  double restAngle;
 final  double triggerAngle;
 final  List<LinkDef> _links;
@JsonKey() List<LinkDef> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}


@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeverDefCopyWith<LeverDef> get copyWith => _$LeverDefCopyWithImpl<LeverDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LeverDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LeverDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.handleLength, handleLength) || other.handleLength == handleLength)&&(identical(other.restAngle, restAngle) || other.restAngle == restAngle)&&(identical(other.triggerAngle, triggerAngle) || other.triggerAngle == triggerAngle)&&const DeepCollectionEquality().equals(other.links, _links));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,handleLength,restAngle,triggerAngle,const DeepCollectionEquality().hash(_links));
}

@override
String toString() {
    return 'MechanismDef.lever(id: $id, position: $position, handleLength: $handleLength, restAngle: $restAngle, triggerAngle: $triggerAngle, links: $links)';
}


}

/// @nodoc
abstract mixin class $LeverDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $LeverDefCopyWith(LeverDef value, $Res Function(LeverDef) _then) = _$LeverDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double handleLength, double restAngle, double triggerAngle, List<LinkDef> links
});




}
/// @nodoc
class _$LeverDefCopyWithImpl<$Res>
    implements $LeverDefCopyWith<$Res> {
  _$LeverDefCopyWithImpl(this._self, this._then);

  final LeverDef _self;
  final $Res Function(LeverDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? handleLength = null,Object? restAngle = null,Object? triggerAngle = null,Object? links = null,}) {
  return _then(LeverDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,handleLength: null == handleLength ? _self.handleLength : handleLength // ignore: cast_nullable_to_non_nullable
as double,restAngle: null == restAngle ? _self.restAngle : restAngle // ignore: cast_nullable_to_non_nullable
as double,triggerAngle: null == triggerAngle ? _self.triggerAngle : triggerAngle // ignore: cast_nullable_to_non_nullable
as double,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<LinkDef>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GateDef implements MechanismDef {
  const GateDef({required this.id, required this.position, required this.size, required this.openOffset, required this.speed, this.startsOpen = false,  String? $type}): $type = $type ?? 'gate';
  factory GateDef.fromJson(Map<String, dynamic> json) => _$GateDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
 final  Vec2 openOffset;
 final  double speed;
@JsonKey() final  bool startsOpen;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GateDefCopyWith<GateDef> get copyWith => _$GateDefCopyWithImpl<GateDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GateDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GateDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.openOffset, openOffset) || other.openOffset == openOffset)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.startsOpen, startsOpen) || other.startsOpen == startsOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,openOffset,speed,startsOpen);
}

@override
String toString() {
    return 'MechanismDef.gate(id: $id, position: $position, size: $size, openOffset: $openOffset, speed: $speed, startsOpen: $startsOpen)';
}


}

/// @nodoc
abstract mixin class $GateDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $GateDefCopyWith(GateDef value, $Res Function(GateDef) _then) = _$GateDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, Vec2 openOffset, double speed, bool startsOpen
});




}
/// @nodoc
class _$GateDefCopyWithImpl<$Res>
    implements $GateDefCopyWith<$Res> {
  _$GateDefCopyWithImpl(this._self, this._then);

  final GateDef _self;
  final $Res Function(GateDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? openOffset = null,Object? speed = null,Object? startsOpen = null,}) {
  return _then(GateDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,openOffset: null == openOffset ? _self.openOffset : openOffset // ignore: cast_nullable_to_non_nullable
as Vec2,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,startsOpen: null == startsOpen ? _self.startsOpen : startsOpen // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PlatformDef implements MechanismDef {
  const PlatformDef({required this.id, required this.position, required this.size, required this.movement, this.triggered = false,  String? $type}): $type = $type ?? 'platform';
  factory PlatformDef.fromJson(Map<String, dynamic> json) => _$PlatformDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
 final  MovementDef movement;
@JsonKey() final  bool triggered;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlatformDefCopyWith<PlatformDef> get copyWith => _$PlatformDefCopyWithImpl<PlatformDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlatformDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlatformDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.movement, movement) || other.movement == movement)&&(identical(other.triggered, triggered) || other.triggered == triggered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,movement,triggered);
}

@override
String toString() {
    return 'MechanismDef.platform(id: $id, position: $position, size: $size, movement: $movement, triggered: $triggered)';
}


}

/// @nodoc
abstract mixin class $PlatformDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $PlatformDefCopyWith(PlatformDef value, $Res Function(PlatformDef) _then) = _$PlatformDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, MovementDef movement, bool triggered
});


$MovementDefCopyWith<$Res> get movement;

}
/// @nodoc
class _$PlatformDefCopyWithImpl<$Res>
    implements $PlatformDefCopyWith<$Res> {
  _$PlatformDefCopyWithImpl(this._self, this._then);

  final PlatformDef _self;
  final $Res Function(PlatformDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? movement = null,Object? triggered = null,}) {
  return _then(PlatformDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,movement: null == movement ? _self.movement : movement // ignore: cast_nullable_to_non_nullable
as MovementDef,triggered: null == triggered ? _self.triggered : triggered // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementDefCopyWith<$Res> get movement {
  
  return $MovementDefCopyWith<$Res>(_self.movement, (value) {
    return _then(_self.copyWith(movement: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class PulleyDef implements MechanismDef {
  const PulleyDef({required this.id, required this.platformA, required this.platformB, this.ratio = 1, this.travel = 2.0,  String? $type}): $type = $type ?? 'pulley';
  factory PulleyDef.fromJson(Map<String, dynamic> json) => _$PulleyDefFromJson(json);

@override final  String id;
 final  PulleyPlatformDef platformA;
 final  PulleyPlatformDef platformB;
@JsonKey() final  double ratio;
@JsonKey() final  double travel;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PulleyDefCopyWith<PulleyDef> get copyWith => _$PulleyDefCopyWithImpl<PulleyDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PulleyDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PulleyDef&&(identical(other.id, id) || other.id == id)&&(identical(other.platformA, platformA) || other.platformA == platformA)&&(identical(other.platformB, platformB) || other.platformB == platformB)&&(identical(other.ratio, ratio) || other.ratio == ratio)&&(identical(other.travel, travel) || other.travel == travel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,platformA,platformB,ratio,travel);
}

@override
String toString() {
    return 'MechanismDef.pulley(id: $id, platformA: $platformA, platformB: $platformB, ratio: $ratio, travel: $travel)';
}


}

/// @nodoc
abstract mixin class $PulleyDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $PulleyDefCopyWith(PulleyDef value, $Res Function(PulleyDef) _then) = _$PulleyDefCopyWithImpl;
@override @useResult
$Res call({
 String id, PulleyPlatformDef platformA, PulleyPlatformDef platformB, double ratio, double travel
});


$PulleyPlatformDefCopyWith<$Res> get platformA;$PulleyPlatformDefCopyWith<$Res> get platformB;

}
/// @nodoc
class _$PulleyDefCopyWithImpl<$Res>
    implements $PulleyDefCopyWith<$Res> {
  _$PulleyDefCopyWithImpl(this._self, this._then);

  final PulleyDef _self;
  final $Res Function(PulleyDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? platformA = null,Object? platformB = null,Object? ratio = null,Object? travel = null,}) {
  return _then(PulleyDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,platformA: null == platformA ? _self.platformA : platformA // ignore: cast_nullable_to_non_nullable
as PulleyPlatformDef,platformB: null == platformB ? _self.platformB : platformB // ignore: cast_nullable_to_non_nullable
as PulleyPlatformDef,ratio: null == ratio ? _self.ratio : ratio // ignore: cast_nullable_to_non_nullable
as double,travel: null == travel ? _self.travel : travel // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PulleyPlatformDefCopyWith<$Res> get platformA {
  
  return $PulleyPlatformDefCopyWith<$Res>(_self.platformA, (value) {
    return _then(_self.copyWith(platformA: value));
  });
}/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PulleyPlatformDefCopyWith<$Res> get platformB {
  
  return $PulleyPlatformDefCopyWith<$Res>(_self.platformB, (value) {
    return _then(_self.copyWith(platformB: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class SeesawDef implements MechanismDef {
  const SeesawDef({required this.id, required this.position, required this.size, required this.pivot,  String? $type}): $type = $type ?? 'seesaw';
  factory SeesawDef.fromJson(Map<String, dynamic> json) => _$SeesawDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
 final  Vec2 pivot;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeesawDefCopyWith<SeesawDef> get copyWith => _$SeesawDefCopyWithImpl<SeesawDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeesawDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SeesawDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.pivot, pivot) || other.pivot == pivot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,pivot);
}

@override
String toString() {
    return 'MechanismDef.seesaw(id: $id, position: $position, size: $size, pivot: $pivot)';
}


}

/// @nodoc
abstract mixin class $SeesawDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $SeesawDefCopyWith(SeesawDef value, $Res Function(SeesawDef) _then) = _$SeesawDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, Vec2 pivot
});




}
/// @nodoc
class _$SeesawDefCopyWithImpl<$Res>
    implements $SeesawDefCopyWith<$Res> {
  _$SeesawDefCopyWithImpl(this._self, this._then);

  final SeesawDef _self;
  final $Res Function(SeesawDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? pivot = null,}) {
  return _then(SeesawDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,pivot: null == pivot ? _self.pivot : pivot // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SpringDef implements MechanismDef {
  const SpringDef({required this.id, required this.position, required this.power, this.angle = 0,  String? $type}): $type = $type ?? 'spring';
  factory SpringDef.fromJson(Map<String, dynamic> json) => _$SpringDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double power;
@JsonKey() final  double angle;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpringDefCopyWith<SpringDef> get copyWith => _$SpringDefCopyWithImpl<SpringDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpringDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpringDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.power, power) || other.power == power)&&(identical(other.angle, angle) || other.angle == angle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,power,angle);
}

@override
String toString() {
    return 'MechanismDef.spring(id: $id, position: $position, power: $power, angle: $angle)';
}


}

/// @nodoc
abstract mixin class $SpringDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $SpringDefCopyWith(SpringDef value, $Res Function(SpringDef) _then) = _$SpringDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double power, double angle
});




}
/// @nodoc
class _$SpringDefCopyWithImpl<$Res>
    implements $SpringDefCopyWith<$Res> {
  _$SpringDefCopyWithImpl(this._self, this._then);

  final SpringDef _self;
  final $Res Function(SpringDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? power = null,Object? angle = null,}) {
  return _then(SpringDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,power: null == power ? _self.power : power // ignore: cast_nullable_to_non_nullable
as double,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ButtonDef implements MechanismDef {
  const ButtonDef({required this.id, required this.position, required this.size, required this.massThreshold,  List<LinkDef> links = const <LinkDef>[],  String? $type}): _links = links,$type = $type ?? 'button';
  factory ButtonDef.fromJson(Map<String, dynamic> json) => _$ButtonDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
 final  double massThreshold;
 final  List<LinkDef> _links;
@JsonKey() List<LinkDef> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}


@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ButtonDefCopyWith<ButtonDef> get copyWith => _$ButtonDefCopyWithImpl<ButtonDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ButtonDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ButtonDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.massThreshold, massThreshold) || other.massThreshold == massThreshold)&&const DeepCollectionEquality().equals(other.links, _links));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,massThreshold,const DeepCollectionEquality().hash(_links));
}

@override
String toString() {
    return 'MechanismDef.button(id: $id, position: $position, size: $size, massThreshold: $massThreshold, links: $links)';
}


}

/// @nodoc
abstract mixin class $ButtonDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $ButtonDefCopyWith(ButtonDef value, $Res Function(ButtonDef) _then) = _$ButtonDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double massThreshold, List<LinkDef> links
});




}
/// @nodoc
class _$ButtonDefCopyWithImpl<$Res>
    implements $ButtonDefCopyWith<$Res> {
  _$ButtonDefCopyWithImpl(this._self, this._then);

  final ButtonDef _self;
  final $Res Function(ButtonDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? massThreshold = null,Object? links = null,}) {
  return _then(ButtonDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,massThreshold: null == massThreshold ? _self.massThreshold : massThreshold // ignore: cast_nullable_to_non_nullable
as double,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<LinkDef>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ConveyorDef implements MechanismDef {
  const ConveyorDef({required this.id, required this.position, required this.size, required this.speed, this.running = true,  String? $type}): $type = $type ?? 'conveyor';
  factory ConveyorDef.fromJson(Map<String, dynamic> json) => _$ConveyorDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
 final  double speed;
@JsonKey() final  bool running;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConveyorDefCopyWith<ConveyorDef> get copyWith => _$ConveyorDefCopyWithImpl<ConveyorDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConveyorDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConveyorDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.running, running) || other.running == running));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,speed,running);
}

@override
String toString() {
    return 'MechanismDef.conveyor(id: $id, position: $position, size: $size, speed: $speed, running: $running)';
}


}

/// @nodoc
abstract mixin class $ConveyorDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $ConveyorDefCopyWith(ConveyorDef value, $Res Function(ConveyorDef) _then) = _$ConveyorDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double speed, bool running
});




}
/// @nodoc
class _$ConveyorDefCopyWithImpl<$Res>
    implements $ConveyorDefCopyWith<$Res> {
  _$ConveyorDefCopyWithImpl(this._self, this._then);

  final ConveyorDef _self;
  final $Res Function(ConveyorDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? speed = null,Object? running = null,}) {
  return _then(ConveyorDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class CogDef implements MechanismDef {
  const CogDef({required this.id, required this.position, required this.radius, required this.speed, this.teeth = 8, this.running = true,  String? $type}): $type = $type ?? 'cog';
  factory CogDef.fromJson(Map<String, dynamic> json) => _$CogDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double radius;
 final  double speed;
@JsonKey() final  int teeth;
@JsonKey() final  bool running;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CogDefCopyWith<CogDef> get copyWith => _$CogDefCopyWithImpl<CogDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CogDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CogDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.radius, radius) || other.radius == radius)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.teeth, teeth) || other.teeth == teeth)&&(identical(other.running, running) || other.running == running));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,radius,speed,teeth,running);
}

@override
String toString() {
    return 'MechanismDef.cog(id: $id, position: $position, radius: $radius, speed: $speed, teeth: $teeth, running: $running)';
}


}

/// @nodoc
abstract mixin class $CogDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $CogDefCopyWith(CogDef value, $Res Function(CogDef) _then) = _$CogDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double radius, double speed, int teeth, bool running
});




}
/// @nodoc
class _$CogDefCopyWithImpl<$Res>
    implements $CogDefCopyWith<$Res> {
  _$CogDefCopyWithImpl(this._self, this._then);

  final CogDef _self;
  final $Res Function(CogDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? radius = null,Object? speed = null,Object? teeth = null,Object? running = null,}) {
  return _then(CogDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,teeth: null == teeth ? _self.teeth : teeth // ignore: cast_nullable_to_non_nullable
as int,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class FallingPlatformDef implements MechanismDef {
  const FallingPlatformDef({required this.id, required this.position, required this.size, this.angle = 0, this.fallDelay = 1.0,  String? $type}): $type = $type ?? 'fallingPlatform';
  factory FallingPlatformDef.fromJson(Map<String, dynamic> json) => _$FallingPlatformDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
@JsonKey() final  double angle;
@JsonKey() final  double fallDelay;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FallingPlatformDefCopyWith<FallingPlatformDef> get copyWith => _$FallingPlatformDefCopyWithImpl<FallingPlatformDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FallingPlatformDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FallingPlatformDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.fallDelay, fallDelay) || other.fallDelay == fallDelay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,angle,fallDelay);
}

@override
String toString() {
    return 'MechanismDef.fallingPlatform(id: $id, position: $position, size: $size, angle: $angle, fallDelay: $fallDelay)';
}


}

/// @nodoc
abstract mixin class $FallingPlatformDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $FallingPlatformDefCopyWith(FallingPlatformDef value, $Res Function(FallingPlatformDef) _then) = _$FallingPlatformDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double angle, double fallDelay
});




}
/// @nodoc
class _$FallingPlatformDefCopyWithImpl<$Res>
    implements $FallingPlatformDefCopyWith<$Res> {
  _$FallingPlatformDefCopyWithImpl(this._self, this._then);

  final FallingPlatformDef _self;
  final $Res Function(FallingPlatformDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? angle = null,Object? fallDelay = null,}) {
  return _then(FallingPlatformDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,fallDelay: null == fallDelay ? _self.fallDelay : fallDelay // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BranchDef implements MechanismDef {
  const BranchDef({required this.id, required this.position, required this.length, required this.angle, this.stiffness = 2.0, this.damping = 0.5, this.breakForce,  String? $type}): $type = $type ?? 'branch';
  factory BranchDef.fromJson(Map<String, dynamic> json) => _$BranchDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double length;
 final  double angle;
@JsonKey() final  double stiffness;
@JsonKey() final  double damping;
 final  double? breakForce;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchDefCopyWith<BranchDef> get copyWith => _$BranchDefCopyWithImpl<BranchDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.length, length) || other.length == length)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.stiffness, stiffness) || other.stiffness == stiffness)&&(identical(other.damping, damping) || other.damping == damping)&&(identical(other.breakForce, breakForce) || other.breakForce == breakForce));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,length,angle,stiffness,damping,breakForce);
}

@override
String toString() {
    return 'MechanismDef.branch(id: $id, position: $position, length: $length, angle: $angle, stiffness: $stiffness, damping: $damping, breakForce: $breakForce)';
}


}

/// @nodoc
abstract mixin class $BranchDefCopyWith<$Res> implements $MechanismDefCopyWith<$Res> {
  factory $BranchDefCopyWith(BranchDef value, $Res Function(BranchDef) _then) = _$BranchDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double length, double angle, double stiffness, double damping, double? breakForce
});




}
/// @nodoc
class _$BranchDefCopyWithImpl<$Res>
    implements $BranchDefCopyWith<$Res> {
  _$BranchDefCopyWithImpl(this._self, this._then);

  final BranchDef _self;
  final $Res Function(BranchDef) _then;

/// Create a copy of MechanismDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? length = null,Object? angle = null,Object? stiffness = null,Object? damping = null,Object? breakForce = freezed,}) {
  return _then(BranchDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as double,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,stiffness: null == stiffness ? _self.stiffness : stiffness // ignore: cast_nullable_to_non_nullable
as double,damping: null == damping ? _self.damping : damping // ignore: cast_nullable_to_non_nullable
as double,breakForce: freezed == breakForce ? _self.breakForce : breakForce // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

HazardDef _$HazardDefFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'spikes':
          return SpikesDef.fromJson(
            json
          );
                case 'saw':
          return SawDef.fromJson(
            json
          );
                case 'fire':
          return FireDef.fromJson(
            json
          );
                case 'electric':
          return ElectricDef.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'kind',
  'HazardDef',
  'Invalid union type "${json['kind']}"!'
);
        }
      
}

/// @nodoc
mixin _$HazardDef {

 String get id;
/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HazardDefCopyWith<HazardDef> get copyWith => _$HazardDefCopyWithImpl<HazardDef>(this as HazardDef, _$identity);

  /// Serializes this HazardDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HazardDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HazardDef&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HazardDef;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as HazardDef;
  return 'HazardDef(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $HazardDefCopyWith<$Res>  {
  factory $HazardDefCopyWith(HazardDef value, $Res Function(HazardDef) _then) = _$HazardDefCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$HazardDefCopyWithImpl<$Res>
    implements $HazardDefCopyWith<$Res> {
  _$HazardDefCopyWithImpl(this._self, this._then);

  final HazardDef _self;
  final $Res Function(HazardDef) _then;

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HazardDef].
extension HazardDefPatterns on HazardDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SpikesDef value)?  spikes,TResult Function( SawDef value)?  saw,TResult Function( FireDef value)?  fire,TResult Function( ElectricDef value)?  electric,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SpikesDef() when spikes != null:
return spikes(_that);case SawDef() when saw != null:
return saw(_that);case FireDef() when fire != null:
return fire(_that);case ElectricDef() when electric != null:
return electric(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SpikesDef value)  spikes,required TResult Function( SawDef value)  saw,required TResult Function( FireDef value)  fire,required TResult Function( ElectricDef value)  electric,}){
final _that = this;
switch (_that) {
case SpikesDef():
return spikes(_that);case SawDef():
return saw(_that);case FireDef():
return fire(_that);case ElectricDef():
return electric(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SpikesDef value)?  spikes,TResult? Function( SawDef value)?  saw,TResult? Function( FireDef value)?  fire,TResult? Function( ElectricDef value)?  electric,}){
final _that = this;
switch (_that) {
case SpikesDef() when spikes != null:
return spikes(_that);case SawDef() when saw != null:
return saw(_that);case FireDef() when fire != null:
return fire(_that);case ElectricDef() when electric != null:
return electric(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  Vec2 position,  Vec2 size,  double angle)?  spikes,TResult Function( String id,  Vec2 position,  double radius,  MovementDef? movement)?  saw,TResult Function( String id,  Vec2 position,  Vec2 size)?  fire,TResult Function( String id,  Vec2 from,  Vec2 to,  double? period,  int? onTicks)?  electric,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SpikesDef() when spikes != null:
return spikes(_that.id,_that.position,_that.size,_that.angle);case SawDef() when saw != null:
return saw(_that.id,_that.position,_that.radius,_that.movement);case FireDef() when fire != null:
return fire(_that.id,_that.position,_that.size);case ElectricDef() when electric != null:
return electric(_that.id,_that.from,_that.to,_that.period,_that.onTicks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  Vec2 position,  Vec2 size,  double angle)  spikes,required TResult Function( String id,  Vec2 position,  double radius,  MovementDef? movement)  saw,required TResult Function( String id,  Vec2 position,  Vec2 size)  fire,required TResult Function( String id,  Vec2 from,  Vec2 to,  double? period,  int? onTicks)  electric,}) {final _that = this;
switch (_that) {
case SpikesDef():
return spikes(_that.id,_that.position,_that.size,_that.angle);case SawDef():
return saw(_that.id,_that.position,_that.radius,_that.movement);case FireDef():
return fire(_that.id,_that.position,_that.size);case ElectricDef():
return electric(_that.id,_that.from,_that.to,_that.period,_that.onTicks);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  Vec2 position,  Vec2 size,  double angle)?  spikes,TResult? Function( String id,  Vec2 position,  double radius,  MovementDef? movement)?  saw,TResult? Function( String id,  Vec2 position,  Vec2 size)?  fire,TResult? Function( String id,  Vec2 from,  Vec2 to,  double? period,  int? onTicks)?  electric,}) {final _that = this;
switch (_that) {
case SpikesDef() when spikes != null:
return spikes(_that.id,_that.position,_that.size,_that.angle);case SawDef() when saw != null:
return saw(_that.id,_that.position,_that.radius,_that.movement);case FireDef() when fire != null:
return fire(_that.id,_that.position,_that.size);case ElectricDef() when electric != null:
return electric(_that.id,_that.from,_that.to,_that.period,_that.onTicks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class SpikesDef implements HazardDef {
  const SpikesDef({required this.id, required this.position, required this.size, this.angle = 0,  String? $type}): $type = $type ?? 'spikes';
  factory SpikesDef.fromJson(Map<String, dynamic> json) => _$SpikesDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;
@JsonKey() final  double angle;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpikesDefCopyWith<SpikesDef> get copyWith => _$SpikesDefCopyWithImpl<SpikesDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpikesDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpikesDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.angle, angle) || other.angle == angle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,angle);
}

@override
String toString() {
    return 'HazardDef.spikes(id: $id, position: $position, size: $size, angle: $angle)';
}


}

/// @nodoc
abstract mixin class $SpikesDefCopyWith<$Res> implements $HazardDefCopyWith<$Res> {
  factory $SpikesDefCopyWith(SpikesDef value, $Res Function(SpikesDef) _then) = _$SpikesDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double angle
});




}
/// @nodoc
class _$SpikesDefCopyWithImpl<$Res>
    implements $SpikesDefCopyWith<$Res> {
  _$SpikesDefCopyWithImpl(this._self, this._then);

  final SpikesDef _self;
  final $Res Function(SpikesDef) _then;

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? angle = null,}) {
  return _then(SpikesDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SawDef implements HazardDef {
  const SawDef({required this.id, required this.position, required this.radius, this.movement,  String? $type}): $type = $type ?? 'saw';
  factory SawDef.fromJson(Map<String, dynamic> json) => _$SawDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  double radius;
 final  MovementDef? movement;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SawDefCopyWith<SawDef> get copyWith => _$SawDefCopyWithImpl<SawDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SawDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SawDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.radius, radius) || other.radius == radius)&&(identical(other.movement, movement) || other.movement == movement));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,radius,movement);
}

@override
String toString() {
    return 'HazardDef.saw(id: $id, position: $position, radius: $radius, movement: $movement)';
}


}

/// @nodoc
abstract mixin class $SawDefCopyWith<$Res> implements $HazardDefCopyWith<$Res> {
  factory $SawDefCopyWith(SawDef value, $Res Function(SawDef) _then) = _$SawDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, double radius, MovementDef? movement
});


$MovementDefCopyWith<$Res>? get movement;

}
/// @nodoc
class _$SawDefCopyWithImpl<$Res>
    implements $SawDefCopyWith<$Res> {
  _$SawDefCopyWithImpl(this._self, this._then);

  final SawDef _self;
  final $Res Function(SawDef) _then;

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? radius = null,Object? movement = freezed,}) {
  return _then(SawDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,movement: freezed == movement ? _self.movement : movement // ignore: cast_nullable_to_non_nullable
as MovementDef?,
  ));
}

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementDefCopyWith<$Res>? get movement {
    if (_self.movement == null) {
    return null;
  }

  return $MovementDefCopyWith<$Res>(_self.movement!, (value) {
    return _then(_self.copyWith(movement: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class FireDef implements HazardDef {
  const FireDef({required this.id, required this.position, required this.size,  String? $type}): $type = $type ?? 'fire';
  factory FireDef.fromJson(Map<String, dynamic> json) => _$FireDefFromJson(json);

@override final  String id;
 final  Vec2 position;
 final  Vec2 size;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FireDefCopyWith<FireDef> get copyWith => _$FireDefCopyWithImpl<FireDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FireDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FireDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size);
}

@override
String toString() {
    return 'HazardDef.fire(id: $id, position: $position, size: $size)';
}


}

/// @nodoc
abstract mixin class $FireDefCopyWith<$Res> implements $HazardDefCopyWith<$Res> {
  factory $FireDefCopyWith(FireDef value, $Res Function(FireDef) _then) = _$FireDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size
});




}
/// @nodoc
class _$FireDefCopyWithImpl<$Res>
    implements $FireDefCopyWith<$Res> {
  _$FireDefCopyWithImpl(this._self, this._then);

  final FireDef _self;
  final $Res Function(FireDef) _then;

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,}) {
  return _then(FireDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ElectricDef implements HazardDef {
  const ElectricDef({required this.id, required this.from, required this.to, this.period, this.onTicks,  String? $type}): $type = $type ?? 'electric';
  factory ElectricDef.fromJson(Map<String, dynamic> json) => _$ElectricDefFromJson(json);

@override final  String id;
 final  Vec2 from;
 final  Vec2 to;
 final  double? period;
 final  int? onTicks;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ElectricDefCopyWith<ElectricDef> get copyWith => _$ElectricDefCopyWithImpl<ElectricDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ElectricDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ElectricDef&&(identical(other.id, id) || other.id == id)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.period, period) || other.period == period)&&(identical(other.onTicks, onTicks) || other.onTicks == onTicks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,from,to,period,onTicks);
}

@override
String toString() {
    return 'HazardDef.electric(id: $id, from: $from, to: $to, period: $period, onTicks: $onTicks)';
}


}

/// @nodoc
abstract mixin class $ElectricDefCopyWith<$Res> implements $HazardDefCopyWith<$Res> {
  factory $ElectricDefCopyWith(ElectricDef value, $Res Function(ElectricDef) _then) = _$ElectricDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 from, Vec2 to, double? period, int? onTicks
});




}
/// @nodoc
class _$ElectricDefCopyWithImpl<$Res>
    implements $ElectricDefCopyWith<$Res> {
  _$ElectricDefCopyWithImpl(this._self, this._then);

  final ElectricDef _self;
  final $Res Function(ElectricDef) _then;

/// Create a copy of HazardDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? from = null,Object? to = null,Object? period = freezed,Object? onTicks = freezed,}) {
  return _then(ElectricDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Vec2,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Vec2,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as double?,onTicks: freezed == onTicks ? _self.onTicks : onTicks // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

ZoneDef _$ZoneDefFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'water':
          return WaterZoneDef.fromJson(
            json
          );
                case 'wind':
          return WindZoneDef.fromJson(
            json
          );
                case 'lowGravity':
          return LowGravityZoneDef.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'kind',
  'ZoneDef',
  'Invalid union type "${json['kind']}"!'
);
        }
      
}

/// @nodoc
mixin _$ZoneDef {

 String get id; Vec2 get position; Vec2 get size;
/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneDefCopyWith<ZoneDef> get copyWith => _$ZoneDefCopyWithImpl<ZoneDef>(this as ZoneDef, _$identity);

  /// Serializes this ZoneDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ZoneDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ZoneDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.size, _this.size) || other.size == _this.size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ZoneDef;
  return Object.hash(runtimeType,_this.id,_this.position,_this.size);
}

@override
String toString() {
  final _this = this as ZoneDef;
  return 'ZoneDef(id: ${_this.id}, position: ${_this.position}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $ZoneDefCopyWith<$Res>  {
  factory $ZoneDefCopyWith(ZoneDef value, $Res Function(ZoneDef) _then) = _$ZoneDefCopyWithImpl;
@useResult
$Res call({
 String id, Vec2 position, Vec2 size
});




}
/// @nodoc
class _$ZoneDefCopyWithImpl<$Res>
    implements $ZoneDefCopyWith<$Res> {
  _$ZoneDefCopyWithImpl(this._self, this._then);

  final ZoneDef _self;
  final $Res Function(ZoneDef) _then;

/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? size = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}

}


/// Adds pattern-matching-related methods to [ZoneDef].
extension ZoneDefPatterns on ZoneDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WaterZoneDef value)?  water,TResult Function( WindZoneDef value)?  wind,TResult Function( LowGravityZoneDef value)?  lowGravity,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WaterZoneDef() when water != null:
return water(_that);case WindZoneDef() when wind != null:
return wind(_that);case LowGravityZoneDef() when lowGravity != null:
return lowGravity(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WaterZoneDef value)  water,required TResult Function( WindZoneDef value)  wind,required TResult Function( LowGravityZoneDef value)  lowGravity,}){
final _that = this;
switch (_that) {
case WaterZoneDef():
return water(_that);case WindZoneDef():
return wind(_that);case LowGravityZoneDef():
return lowGravity(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WaterZoneDef value)?  water,TResult? Function( WindZoneDef value)?  wind,TResult? Function( LowGravityZoneDef value)?  lowGravity,}){
final _that = this;
switch (_that) {
case WaterZoneDef() when water != null:
return water(_that);case WindZoneDef() when wind != null:
return wind(_that);case LowGravityZoneDef() when lowGravity != null:
return lowGravity(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  Vec2 position,  Vec2 size,  double drag)?  water,TResult Function( String id,  Vec2 position,  Vec2 size,  double direction,  double strength)?  wind,TResult Function( String id,  Vec2 position,  Vec2 size,  double gravityScale)?  lowGravity,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WaterZoneDef() when water != null:
return water(_that.id,_that.position,_that.size,_that.drag);case WindZoneDef() when wind != null:
return wind(_that.id,_that.position,_that.size,_that.direction,_that.strength);case LowGravityZoneDef() when lowGravity != null:
return lowGravity(_that.id,_that.position,_that.size,_that.gravityScale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  Vec2 position,  Vec2 size,  double drag)  water,required TResult Function( String id,  Vec2 position,  Vec2 size,  double direction,  double strength)  wind,required TResult Function( String id,  Vec2 position,  Vec2 size,  double gravityScale)  lowGravity,}) {final _that = this;
switch (_that) {
case WaterZoneDef():
return water(_that.id,_that.position,_that.size,_that.drag);case WindZoneDef():
return wind(_that.id,_that.position,_that.size,_that.direction,_that.strength);case LowGravityZoneDef():
return lowGravity(_that.id,_that.position,_that.size,_that.gravityScale);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  Vec2 position,  Vec2 size,  double drag)?  water,TResult? Function( String id,  Vec2 position,  Vec2 size,  double direction,  double strength)?  wind,TResult? Function( String id,  Vec2 position,  Vec2 size,  double gravityScale)?  lowGravity,}) {final _that = this;
switch (_that) {
case WaterZoneDef() when water != null:
return water(_that.id,_that.position,_that.size,_that.drag);case WindZoneDef() when wind != null:
return wind(_that.id,_that.position,_that.size,_that.direction,_that.strength);case LowGravityZoneDef() when lowGravity != null:
return lowGravity(_that.id,_that.position,_that.size,_that.gravityScale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class WaterZoneDef implements ZoneDef {
  const WaterZoneDef({required this.id, required this.position, required this.size, this.drag = 2,  String? $type}): $type = $type ?? 'water';
  factory WaterZoneDef.fromJson(Map<String, dynamic> json) => _$WaterZoneDefFromJson(json);

@override final  String id;
@override final  Vec2 position;
@override final  Vec2 size;
@JsonKey() final  double drag;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaterZoneDefCopyWith<WaterZoneDef> get copyWith => _$WaterZoneDefCopyWithImpl<WaterZoneDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WaterZoneDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaterZoneDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.drag, drag) || other.drag == drag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,drag);
}

@override
String toString() {
    return 'ZoneDef.water(id: $id, position: $position, size: $size, drag: $drag)';
}


}

/// @nodoc
abstract mixin class $WaterZoneDefCopyWith<$Res> implements $ZoneDefCopyWith<$Res> {
  factory $WaterZoneDefCopyWith(WaterZoneDef value, $Res Function(WaterZoneDef) _then) = _$WaterZoneDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double drag
});




}
/// @nodoc
class _$WaterZoneDefCopyWithImpl<$Res>
    implements $WaterZoneDefCopyWith<$Res> {
  _$WaterZoneDefCopyWithImpl(this._self, this._then);

  final WaterZoneDef _self;
  final $Res Function(WaterZoneDef) _then;

/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? drag = null,}) {
  return _then(WaterZoneDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,drag: null == drag ? _self.drag : drag // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class WindZoneDef implements ZoneDef {
  const WindZoneDef({required this.id, required this.position, required this.size, required this.direction, required this.strength,  String? $type}): $type = $type ?? 'wind';
  factory WindZoneDef.fromJson(Map<String, dynamic> json) => _$WindZoneDefFromJson(json);

@override final  String id;
@override final  Vec2 position;
@override final  Vec2 size;
 final  double direction;
 final  double strength;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WindZoneDefCopyWith<WindZoneDef> get copyWith => _$WindZoneDefCopyWithImpl<WindZoneDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WindZoneDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WindZoneDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.strength, strength) || other.strength == strength));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,direction,strength);
}

@override
String toString() {
    return 'ZoneDef.wind(id: $id, position: $position, size: $size, direction: $direction, strength: $strength)';
}


}

/// @nodoc
abstract mixin class $WindZoneDefCopyWith<$Res> implements $ZoneDefCopyWith<$Res> {
  factory $WindZoneDefCopyWith(WindZoneDef value, $Res Function(WindZoneDef) _then) = _$WindZoneDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double direction, double strength
});




}
/// @nodoc
class _$WindZoneDefCopyWithImpl<$Res>
    implements $WindZoneDefCopyWith<$Res> {
  _$WindZoneDefCopyWithImpl(this._self, this._then);

  final WindZoneDef _self;
  final $Res Function(WindZoneDef) _then;

/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? direction = null,Object? strength = null,}) {
  return _then(WindZoneDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as double,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class LowGravityZoneDef implements ZoneDef {
  const LowGravityZoneDef({required this.id, required this.position, required this.size, required this.gravityScale,  String? $type}): $type = $type ?? 'lowGravity';
  factory LowGravityZoneDef.fromJson(Map<String, dynamic> json) => _$LowGravityZoneDefFromJson(json);

@override final  String id;
@override final  Vec2 position;
@override final  Vec2 size;
 final  double gravityScale;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LowGravityZoneDefCopyWith<LowGravityZoneDef> get copyWith => _$LowGravityZoneDefCopyWithImpl<LowGravityZoneDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LowGravityZoneDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LowGravityZoneDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.size, size) || other.size == size)&&(identical(other.gravityScale, gravityScale) || other.gravityScale == gravityScale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position,size,gravityScale);
}

@override
String toString() {
    return 'ZoneDef.lowGravity(id: $id, position: $position, size: $size, gravityScale: $gravityScale)';
}


}

/// @nodoc
abstract mixin class $LowGravityZoneDefCopyWith<$Res> implements $ZoneDefCopyWith<$Res> {
  factory $LowGravityZoneDefCopyWith(LowGravityZoneDef value, $Res Function(LowGravityZoneDef) _then) = _$LowGravityZoneDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position, Vec2 size, double gravityScale
});




}
/// @nodoc
class _$LowGravityZoneDefCopyWithImpl<$Res>
    implements $LowGravityZoneDefCopyWith<$Res> {
  _$LowGravityZoneDefCopyWithImpl(this._self, this._then);

  final LowGravityZoneDef _self;
  final $Res Function(LowGravityZoneDef) _then;

/// Create a copy of ZoneDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? size = null,Object? gravityScale = null,}) {
  return _then(LowGravityZoneDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as Vec2,gravityScale: null == gravityScale ? _self.gravityScale : gravityScale // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$GearDef {

 String get id; Vec2 get position;
/// Create a copy of GearDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GearDefCopyWith<GearDef> get copyWith => _$GearDefCopyWithImpl<GearDef>(this as GearDef, _$identity);

  /// Serializes this GearDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GearDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GearDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GearDef;
  return Object.hash(runtimeType,_this.id,_this.position);
}

@override
String toString() {
  final _this = this as GearDef;
  return 'GearDef(id: ${_this.id}, position: ${_this.position})';
}


}

/// @nodoc
abstract mixin class $GearDefCopyWith<$Res>  {
  factory $GearDefCopyWith(GearDef value, $Res Function(GearDef) _then) = _$GearDefCopyWithImpl;
@useResult
$Res call({
 String id, Vec2 position
});




}
/// @nodoc
class _$GearDefCopyWithImpl<$Res>
    implements $GearDefCopyWith<$Res> {
  _$GearDefCopyWithImpl(this._self, this._then);

  final GearDef _self;
  final $Res Function(GearDef) _then;

/// Create a copy of GearDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,}) {
  return _then(GearDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}

}


/// Adds pattern-matching-related methods to [GearDef].
extension GearDefPatterns on GearDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GearDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GearDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GearDef value)  $default,){
final _that = this;
switch (_that) {
case _GearDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GearDef value)?  $default,){
final _that = this;
switch (_that) {
case _GearDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Vec2 position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GearDef() when $default != null:
return $default(_that.id,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Vec2 position)  $default,) {final _that = this;
switch (_that) {
case _GearDef():
return $default(_that.id,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Vec2 position)?  $default,) {final _that = this;
switch (_that) {
case _GearDef() when $default != null:
return $default(_that.id,_that.position);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GearDef implements GearDef {
  const _GearDef({required this.id, required this.position});
  factory _GearDef.fromJson(Map<String, dynamic> json) => _$GearDefFromJson(json);

@override final  String id;
@override final  Vec2 position;

/// Create a copy of GearDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GearDefCopyWith<_GearDef> get copyWith => __$GearDefCopyWithImpl<_GearDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GearDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GearDef&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,position);
}

@override
String toString() {
    return 'GearDef(id: $id, position: $position)';
}


}

/// @nodoc
abstract mixin class _$GearDefCopyWith<$Res> implements $GearDefCopyWith<$Res> {
  factory _$GearDefCopyWith(_GearDef value, $Res Function(_GearDef) _then) = __$GearDefCopyWithImpl;
@override @useResult
$Res call({
 String id, Vec2 position
});




}
/// @nodoc
class __$GearDefCopyWithImpl<$Res>
    implements _$GearDefCopyWith<$Res> {
  __$GearDefCopyWithImpl(this._self, this._then);

  final _GearDef _self;
  final $Res Function(_GearDef) _then;

/// Create a copy of GearDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,}) {
  return _then(_GearDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Vec2,
  ));
}


}


/// @nodoc
mixin _$DeliveryDef {

 String get targetId; String? get payloadId; String? get tag;
/// Create a copy of DeliveryDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeliveryDefCopyWith<DeliveryDef> get copyWith => _$DeliveryDefCopyWithImpl<DeliveryDef>(this as DeliveryDef, _$identity);

  /// Serializes this DeliveryDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeliveryDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeliveryDef&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.payloadId, _this.payloadId) || other.payloadId == _this.payloadId)&&(identical(other.tag, _this.tag) || other.tag == _this.tag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeliveryDef;
  return Object.hash(runtimeType,_this.targetId,_this.payloadId,_this.tag);
}

@override
String toString() {
  final _this = this as DeliveryDef;
  return 'DeliveryDef(targetId: ${_this.targetId}, payloadId: ${_this.payloadId}, tag: ${_this.tag})';
}


}

/// @nodoc
abstract mixin class $DeliveryDefCopyWith<$Res>  {
  factory $DeliveryDefCopyWith(DeliveryDef value, $Res Function(DeliveryDef) _then) = _$DeliveryDefCopyWithImpl;
@useResult
$Res call({
 String targetId, String? payloadId, String? tag
});




}
/// @nodoc
class _$DeliveryDefCopyWithImpl<$Res>
    implements $DeliveryDefCopyWith<$Res> {
  _$DeliveryDefCopyWithImpl(this._self, this._then);

  final DeliveryDef _self;
  final $Res Function(DeliveryDef) _then;

/// Create a copy of DeliveryDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetId = null,Object? payloadId = freezed,Object? tag = freezed,}) {
  return _then(DeliveryDef(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,payloadId: freezed == payloadId ? _self.payloadId : payloadId // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeliveryDef].
extension DeliveryDefPatterns on DeliveryDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeliveryDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeliveryDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeliveryDef value)  $default,){
final _that = this;
switch (_that) {
case _DeliveryDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeliveryDef value)?  $default,){
final _that = this;
switch (_that) {
case _DeliveryDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetId,  String? payloadId,  String? tag)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeliveryDef() when $default != null:
return $default(_that.targetId,_that.payloadId,_that.tag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetId,  String? payloadId,  String? tag)  $default,) {final _that = this;
switch (_that) {
case _DeliveryDef():
return $default(_that.targetId,_that.payloadId,_that.tag);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetId,  String? payloadId,  String? tag)?  $default,) {final _that = this;
switch (_that) {
case _DeliveryDef() when $default != null:
return $default(_that.targetId,_that.payloadId,_that.tag);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeliveryDef implements DeliveryDef {
  const _DeliveryDef({required this.targetId, this.payloadId, this.tag});
  factory _DeliveryDef.fromJson(Map<String, dynamic> json) => _$DeliveryDefFromJson(json);

@override final  String targetId;
@override final  String? payloadId;
@override final  String? tag;

/// Create a copy of DeliveryDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeliveryDefCopyWith<_DeliveryDef> get copyWith => __$DeliveryDefCopyWithImpl<_DeliveryDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeliveryDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeliveryDef&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.payloadId, payloadId) || other.payloadId == payloadId)&&(identical(other.tag, tag) || other.tag == tag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,targetId,payloadId,tag);
}

@override
String toString() {
    return 'DeliveryDef(targetId: $targetId, payloadId: $payloadId, tag: $tag)';
}


}

/// @nodoc
abstract mixin class _$DeliveryDefCopyWith<$Res> implements $DeliveryDefCopyWith<$Res> {
  factory _$DeliveryDefCopyWith(_DeliveryDef value, $Res Function(_DeliveryDef) _then) = __$DeliveryDefCopyWithImpl;
@override @useResult
$Res call({
 String targetId, String? payloadId, String? tag
});




}
/// @nodoc
class __$DeliveryDefCopyWithImpl<$Res>
    implements _$DeliveryDefCopyWith<$Res> {
  __$DeliveryDefCopyWithImpl(this._self, this._then);

  final _DeliveryDef _self;
  final $Res Function(_DeliveryDef) _then;

/// Create a copy of DeliveryDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetId = null,Object? payloadId = freezed,Object? tag = freezed,}) {
  return _then(_DeliveryDef(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,payloadId: freezed == payloadId ? _self.payloadId : payloadId // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StarRules {

 int get maxMoves;
/// Create a copy of StarRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StarRulesCopyWith<StarRules> get copyWith => _$StarRulesCopyWithImpl<StarRules>(this as StarRules, _$identity);

  /// Serializes this StarRules to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StarRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StarRules&&(identical(other.maxMoves, _this.maxMoves) || other.maxMoves == _this.maxMoves));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StarRules;
  return Object.hash(runtimeType,_this.maxMoves);
}

@override
String toString() {
  final _this = this as StarRules;
  return 'StarRules(maxMoves: ${_this.maxMoves})';
}


}

/// @nodoc
abstract mixin class $StarRulesCopyWith<$Res>  {
  factory $StarRulesCopyWith(StarRules value, $Res Function(StarRules) _then) = _$StarRulesCopyWithImpl;
@useResult
$Res call({
 int maxMoves
});




}
/// @nodoc
class _$StarRulesCopyWithImpl<$Res>
    implements $StarRulesCopyWith<$Res> {
  _$StarRulesCopyWithImpl(this._self, this._then);

  final StarRules _self;
  final $Res Function(StarRules) _then;

/// Create a copy of StarRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxMoves = null,}) {
  return _then(StarRules(
maxMoves: null == maxMoves ? _self.maxMoves : maxMoves // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StarRules].
extension StarRulesPatterns on StarRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StarRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StarRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StarRules value)  $default,){
final _that = this;
switch (_that) {
case _StarRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StarRules value)?  $default,){
final _that = this;
switch (_that) {
case _StarRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxMoves)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StarRules() when $default != null:
return $default(_that.maxMoves);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxMoves)  $default,) {final _that = this;
switch (_that) {
case _StarRules():
return $default(_that.maxMoves);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxMoves)?  $default,) {final _that = this;
switch (_that) {
case _StarRules() when $default != null:
return $default(_that.maxMoves);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StarRules implements StarRules {
  const _StarRules({required this.maxMoves});
  factory _StarRules.fromJson(Map<String, dynamic> json) => _$StarRulesFromJson(json);

@override final  int maxMoves;

/// Create a copy of StarRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StarRulesCopyWith<_StarRules> get copyWith => __$StarRulesCopyWithImpl<_StarRules>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StarRulesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StarRules&&(identical(other.maxMoves, maxMoves) || other.maxMoves == maxMoves));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maxMoves);
}

@override
String toString() {
    return 'StarRules(maxMoves: $maxMoves)';
}


}

/// @nodoc
abstract mixin class _$StarRulesCopyWith<$Res> implements $StarRulesCopyWith<$Res> {
  factory _$StarRulesCopyWith(_StarRules value, $Res Function(_StarRules) _then) = __$StarRulesCopyWithImpl;
@override @useResult
$Res call({
 int maxMoves
});




}
/// @nodoc
class __$StarRulesCopyWithImpl<$Res>
    implements _$StarRulesCopyWith<$Res> {
  __$StarRulesCopyWithImpl(this._self, this._then);

  final _StarRules _self;
  final $Res Function(_StarRules) _then;

/// Create a copy of StarRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxMoves = null,}) {
  return _then(_StarRules(
maxMoves: null == maxMoves ? _self.maxMoves : maxMoves // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TutorialStepDef {

 String get id; String get text; String get until; String? get highlight; Map<String, dynamic>? get showWhen;
/// Create a copy of TutorialStepDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TutorialStepDefCopyWith<TutorialStepDef> get copyWith => _$TutorialStepDefCopyWithImpl<TutorialStepDef>(this as TutorialStepDef, _$identity);

  /// Serializes this TutorialStepDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TutorialStepDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TutorialStepDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.until, _this.until) || other.until == _this.until)&&(identical(other.highlight, _this.highlight) || other.highlight == _this.highlight)&&const DeepCollectionEquality().equals(other.showWhen, _this.showWhen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TutorialStepDef;
  return Object.hash(runtimeType,_this.id,_this.text,_this.until,_this.highlight,const DeepCollectionEquality().hash(_this.showWhen));
}

@override
String toString() {
  final _this = this as TutorialStepDef;
  return 'TutorialStepDef(id: ${_this.id}, text: ${_this.text}, until: ${_this.until}, highlight: ${_this.highlight}, showWhen: ${_this.showWhen})';
}


}

/// @nodoc
abstract mixin class $TutorialStepDefCopyWith<$Res>  {
  factory $TutorialStepDefCopyWith(TutorialStepDef value, $Res Function(TutorialStepDef) _then) = _$TutorialStepDefCopyWithImpl;
@useResult
$Res call({
 String id, String text, String until, String? highlight, Map<String, dynamic>? showWhen
});




}
/// @nodoc
class _$TutorialStepDefCopyWithImpl<$Res>
    implements $TutorialStepDefCopyWith<$Res> {
  _$TutorialStepDefCopyWithImpl(this._self, this._then);

  final TutorialStepDef _self;
  final $Res Function(TutorialStepDef) _then;

/// Create a copy of TutorialStepDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? until = null,Object? highlight = freezed,Object? showWhen = freezed,}) {
  return _then(TutorialStepDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as String,highlight: freezed == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as String?,showWhen: freezed == showWhen ? _self.showWhen : showWhen // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [TutorialStepDef].
extension TutorialStepDefPatterns on TutorialStepDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TutorialStepDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TutorialStepDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TutorialStepDef value)  $default,){
final _that = this;
switch (_that) {
case _TutorialStepDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TutorialStepDef value)?  $default,){
final _that = this;
switch (_that) {
case _TutorialStepDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  String until,  String? highlight,  Map<String, dynamic>? showWhen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TutorialStepDef() when $default != null:
return $default(_that.id,_that.text,_that.until,_that.highlight,_that.showWhen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  String until,  String? highlight,  Map<String, dynamic>? showWhen)  $default,) {final _that = this;
switch (_that) {
case _TutorialStepDef():
return $default(_that.id,_that.text,_that.until,_that.highlight,_that.showWhen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  String until,  String? highlight,  Map<String, dynamic>? showWhen)?  $default,) {final _that = this;
switch (_that) {
case _TutorialStepDef() when $default != null:
return $default(_that.id,_that.text,_that.until,_that.highlight,_that.showWhen);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TutorialStepDef implements TutorialStepDef {
  const _TutorialStepDef({required this.id, required this.text, required this.until, this.highlight,  Map<String, dynamic>? showWhen}): _showWhen = showWhen;
  factory _TutorialStepDef.fromJson(Map<String, dynamic> json) => _$TutorialStepDefFromJson(json);

@override final  String id;
@override final  String text;
@override final  String until;
@override final  String? highlight;
 final  Map<String, dynamic>? _showWhen;
@override Map<String, dynamic>? get showWhen {
  final value = _showWhen;
  if (value == null) return null;
  if (_showWhen is EqualUnmodifiableMapView) return _showWhen;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of TutorialStepDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TutorialStepDefCopyWith<_TutorialStepDef> get copyWith => __$TutorialStepDefCopyWithImpl<_TutorialStepDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TutorialStepDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TutorialStepDef&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.until, until) || other.until == until)&&(identical(other.highlight, highlight) || other.highlight == highlight)&&const DeepCollectionEquality().equals(other.showWhen, _showWhen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,text,until,highlight,const DeepCollectionEquality().hash(_showWhen));
}

@override
String toString() {
    return 'TutorialStepDef(id: $id, text: $text, until: $until, highlight: $highlight, showWhen: $showWhen)';
}


}

/// @nodoc
abstract mixin class _$TutorialStepDefCopyWith<$Res> implements $TutorialStepDefCopyWith<$Res> {
  factory _$TutorialStepDefCopyWith(_TutorialStepDef value, $Res Function(_TutorialStepDef) _then) = __$TutorialStepDefCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, String until, String? highlight, Map<String, dynamic>? showWhen
});




}
/// @nodoc
class __$TutorialStepDefCopyWithImpl<$Res>
    implements _$TutorialStepDefCopyWith<$Res> {
  __$TutorialStepDefCopyWithImpl(this._self, this._then);

  final _TutorialStepDef _self;
  final $Res Function(_TutorialStepDef) _then;

/// Create a copy of TutorialStepDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? until = null,Object? highlight = freezed,Object? showWhen = freezed,}) {
  return _then(_TutorialStepDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as String,highlight: freezed == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as String?,showWhen: freezed == showWhen ? _self._showWhen : showWhen // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$TutorialDef {

 List<TutorialStepDef> get steps;
/// Create a copy of TutorialDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TutorialDefCopyWith<TutorialDef> get copyWith => _$TutorialDefCopyWithImpl<TutorialDef>(this as TutorialDef, _$identity);

  /// Serializes this TutorialDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TutorialDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TutorialDef&&const DeepCollectionEquality().equals(other.steps, _this.steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TutorialDef;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.steps));
}

@override
String toString() {
  final _this = this as TutorialDef;
  return 'TutorialDef(steps: ${_this.steps})';
}


}

/// @nodoc
abstract mixin class $TutorialDefCopyWith<$Res>  {
  factory $TutorialDefCopyWith(TutorialDef value, $Res Function(TutorialDef) _then) = _$TutorialDefCopyWithImpl;
@useResult
$Res call({
 List<TutorialStepDef> steps
});




}
/// @nodoc
class _$TutorialDefCopyWithImpl<$Res>
    implements $TutorialDefCopyWith<$Res> {
  _$TutorialDefCopyWithImpl(this._self, this._then);

  final TutorialDef _self;
  final $Res Function(TutorialDef) _then;

/// Create a copy of TutorialDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? steps = null,}) {
  return _then(TutorialDef(
steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<TutorialStepDef>,
  ));
}

}


/// Adds pattern-matching-related methods to [TutorialDef].
extension TutorialDefPatterns on TutorialDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TutorialDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TutorialDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TutorialDef value)  $default,){
final _that = this;
switch (_that) {
case _TutorialDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TutorialDef value)?  $default,){
final _that = this;
switch (_that) {
case _TutorialDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TutorialStepDef> steps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TutorialDef() when $default != null:
return $default(_that.steps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TutorialStepDef> steps)  $default,) {final _that = this;
switch (_that) {
case _TutorialDef():
return $default(_that.steps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TutorialStepDef> steps)?  $default,) {final _that = this;
switch (_that) {
case _TutorialDef() when $default != null:
return $default(_that.steps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TutorialDef implements TutorialDef {
  const _TutorialDef({required  List<TutorialStepDef> steps}): _steps = steps;
  factory _TutorialDef.fromJson(Map<String, dynamic> json) => _$TutorialDefFromJson(json);

 final  List<TutorialStepDef> _steps;
@override List<TutorialStepDef> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}


/// Create a copy of TutorialDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TutorialDefCopyWith<_TutorialDef> get copyWith => __$TutorialDefCopyWithImpl<_TutorialDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TutorialDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TutorialDef&&const DeepCollectionEquality().equals(other.steps, _steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_steps));
}

@override
String toString() {
    return 'TutorialDef(steps: $steps)';
}


}

/// @nodoc
abstract mixin class _$TutorialDefCopyWith<$Res> implements $TutorialDefCopyWith<$Res> {
  factory _$TutorialDefCopyWith(_TutorialDef value, $Res Function(_TutorialDef) _then) = __$TutorialDefCopyWithImpl;
@override @useResult
$Res call({
 List<TutorialStepDef> steps
});




}
/// @nodoc
class __$TutorialDefCopyWithImpl<$Res>
    implements _$TutorialDefCopyWith<$Res> {
  __$TutorialDefCopyWithImpl(this._self, this._then);

  final _TutorialDef _self;
  final $Res Function(_TutorialDef) _then;

/// Create a copy of TutorialDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? steps = null,}) {
  return _then(_TutorialDef(
steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<TutorialStepDef>,
  ));
}


}

// dart format on
