// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelResult {

 String get levelId; int get stars; int get bestMoves; bool get allGears; DateTime get completedAt;
/// Create a copy of LevelResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelResultCopyWith<LevelResult> get copyWith => _$LevelResultCopyWithImpl<LevelResult>(this as LevelResult, _$identity);

  /// Serializes this LevelResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelResult&&(identical(other.levelId, _this.levelId) || other.levelId == _this.levelId)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.bestMoves, _this.bestMoves) || other.bestMoves == _this.bestMoves)&&(identical(other.allGears, _this.allGears) || other.allGears == _this.allGears)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelResult;
  return Object.hash(runtimeType,_this.levelId,_this.stars,_this.bestMoves,_this.allGears,_this.completedAt);
}

@override
String toString() {
  final _this = this as LevelResult;
  return 'LevelResult(levelId: ${_this.levelId}, stars: ${_this.stars}, bestMoves: ${_this.bestMoves}, allGears: ${_this.allGears}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $LevelResultCopyWith<$Res>  {
  factory $LevelResultCopyWith(LevelResult value, $Res Function(LevelResult) _then) = _$LevelResultCopyWithImpl;
@useResult
$Res call({
 String levelId, int stars, int bestMoves, bool allGears, DateTime completedAt
});




}
/// @nodoc
class _$LevelResultCopyWithImpl<$Res>
    implements $LevelResultCopyWith<$Res> {
  _$LevelResultCopyWithImpl(this._self, this._then);

  final LevelResult _self;
  final $Res Function(LevelResult) _then;

/// Create a copy of LevelResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? levelId = null,Object? stars = null,Object? bestMoves = null,Object? allGears = null,Object? completedAt = null,}) {
  return _then(LevelResult(
levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,bestMoves: null == bestMoves ? _self.bestMoves : bestMoves // ignore: cast_nullable_to_non_nullable
as int,allGears: null == allGears ? _self.allGears : allGears // ignore: cast_nullable_to_non_nullable
as bool,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelResult].
extension LevelResultPatterns on LevelResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelResult value)  $default,){
final _that = this;
switch (_that) {
case _LevelResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelResult value)?  $default,){
final _that = this;
switch (_that) {
case _LevelResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String levelId,  int stars,  int bestMoves,  bool allGears,  DateTime completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelResult() when $default != null:
return $default(_that.levelId,_that.stars,_that.bestMoves,_that.allGears,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String levelId,  int stars,  int bestMoves,  bool allGears,  DateTime completedAt)  $default,) {final _that = this;
switch (_that) {
case _LevelResult():
return $default(_that.levelId,_that.stars,_that.bestMoves,_that.allGears,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String levelId,  int stars,  int bestMoves,  bool allGears,  DateTime completedAt)?  $default,) {final _that = this;
switch (_that) {
case _LevelResult() when $default != null:
return $default(_that.levelId,_that.stars,_that.bestMoves,_that.allGears,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelResult implements LevelResult {
  const _LevelResult({required this.levelId, required this.stars, required this.bestMoves, required this.allGears, required this.completedAt});
  factory _LevelResult.fromJson(Map<String, dynamic> json) => _$LevelResultFromJson(json);

@override final  String levelId;
@override final  int stars;
@override final  int bestMoves;
@override final  bool allGears;
@override final  DateTime completedAt;

/// Create a copy of LevelResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelResultCopyWith<_LevelResult> get copyWith => __$LevelResultCopyWithImpl<_LevelResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelResult&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.bestMoves, bestMoves) || other.bestMoves == bestMoves)&&(identical(other.allGears, allGears) || other.allGears == allGears)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,levelId,stars,bestMoves,allGears,completedAt);
}

@override
String toString() {
    return 'LevelResult(levelId: $levelId, stars: $stars, bestMoves: $bestMoves, allGears: $allGears, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$LevelResultCopyWith<$Res> implements $LevelResultCopyWith<$Res> {
  factory _$LevelResultCopyWith(_LevelResult value, $Res Function(_LevelResult) _then) = __$LevelResultCopyWithImpl;
@override @useResult
$Res call({
 String levelId, int stars, int bestMoves, bool allGears, DateTime completedAt
});




}
/// @nodoc
class __$LevelResultCopyWithImpl<$Res>
    implements _$LevelResultCopyWith<$Res> {
  __$LevelResultCopyWithImpl(this._self, this._then);

  final _LevelResult _self;
  final $Res Function(_LevelResult) _then;

/// Create a copy of LevelResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? levelId = null,Object? stars = null,Object? bestMoves = null,Object? allGears = null,Object? completedAt = null,}) {
  return _then(_LevelResult(
levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,bestMoves: null == bestMoves ? _self.bestMoves : bestMoves // ignore: cast_nullable_to_non_nullable
as int,allGears: null == allGears ? _self.allGears : allGears // ignore: cast_nullable_to_non_nullable
as bool,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
