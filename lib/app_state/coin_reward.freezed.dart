// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coin_reward.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CoinReward {

 int get completion; int get newStars; int get perfectBonus; int get replay;
/// Create a copy of CoinReward
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoinRewardCopyWith<CoinReward> get copyWith => _$CoinRewardCopyWithImpl<CoinReward>(this as CoinReward, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CoinReward;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoinReward&&(identical(other.completion, _this.completion) || other.completion == _this.completion)&&(identical(other.newStars, _this.newStars) || other.newStars == _this.newStars)&&(identical(other.perfectBonus, _this.perfectBonus) || other.perfectBonus == _this.perfectBonus)&&(identical(other.replay, _this.replay) || other.replay == _this.replay));
}


@override
int get hashCode {
  final _this = this as CoinReward;
  return Object.hash(runtimeType,_this.completion,_this.newStars,_this.perfectBonus,_this.replay);
}

@override
String toString() {
  final _this = this as CoinReward;
  return 'CoinReward(completion: ${_this.completion}, newStars: ${_this.newStars}, perfectBonus: ${_this.perfectBonus}, replay: ${_this.replay})';
}


}

/// @nodoc
abstract mixin class $CoinRewardCopyWith<$Res>  {
  factory $CoinRewardCopyWith(CoinReward value, $Res Function(CoinReward) _then) = _$CoinRewardCopyWithImpl;
@useResult
$Res call({
 int completion, int newStars, int perfectBonus, int replay
});




}
/// @nodoc
class _$CoinRewardCopyWithImpl<$Res>
    implements $CoinRewardCopyWith<$Res> {
  _$CoinRewardCopyWithImpl(this._self, this._then);

  final CoinReward _self;
  final $Res Function(CoinReward) _then;

/// Create a copy of CoinReward
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completion = null,Object? newStars = null,Object? perfectBonus = null,Object? replay = null,}) {
  return _then(CoinReward(
completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as int,newStars: null == newStars ? _self.newStars : newStars // ignore: cast_nullable_to_non_nullable
as int,perfectBonus: null == perfectBonus ? _self.perfectBonus : perfectBonus // ignore: cast_nullable_to_non_nullable
as int,replay: null == replay ? _self.replay : replay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CoinReward].
extension CoinRewardPatterns on CoinReward {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoinReward value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoinReward() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoinReward value)  $default,){
final _that = this;
switch (_that) {
case _CoinReward():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoinReward value)?  $default,){
final _that = this;
switch (_that) {
case _CoinReward() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int completion,  int newStars,  int perfectBonus,  int replay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoinReward() when $default != null:
return $default(_that.completion,_that.newStars,_that.perfectBonus,_that.replay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int completion,  int newStars,  int perfectBonus,  int replay)  $default,) {final _that = this;
switch (_that) {
case _CoinReward():
return $default(_that.completion,_that.newStars,_that.perfectBonus,_that.replay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int completion,  int newStars,  int perfectBonus,  int replay)?  $default,) {final _that = this;
switch (_that) {
case _CoinReward() when $default != null:
return $default(_that.completion,_that.newStars,_that.perfectBonus,_that.replay);case _:
  return null;

}
}

}

/// @nodoc


class _CoinReward extends CoinReward {
  const _CoinReward({this.completion = 0, this.newStars = 0, this.perfectBonus = 0, this.replay = 0}): super._();
  

@override@JsonKey() final  int completion;
@override@JsonKey() final  int newStars;
@override@JsonKey() final  int perfectBonus;
@override@JsonKey() final  int replay;

/// Create a copy of CoinReward
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoinRewardCopyWith<_CoinReward> get copyWith => __$CoinRewardCopyWithImpl<_CoinReward>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoinReward&&(identical(other.completion, completion) || other.completion == completion)&&(identical(other.newStars, newStars) || other.newStars == newStars)&&(identical(other.perfectBonus, perfectBonus) || other.perfectBonus == perfectBonus)&&(identical(other.replay, replay) || other.replay == replay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,completion,newStars,perfectBonus,replay);
}

@override
String toString() {
    return 'CoinReward(completion: $completion, newStars: $newStars, perfectBonus: $perfectBonus, replay: $replay)';
}


}

/// @nodoc
abstract mixin class _$CoinRewardCopyWith<$Res> implements $CoinRewardCopyWith<$Res> {
  factory _$CoinRewardCopyWith(_CoinReward value, $Res Function(_CoinReward) _then) = __$CoinRewardCopyWithImpl;
@override @useResult
$Res call({
 int completion, int newStars, int perfectBonus, int replay
});




}
/// @nodoc
class __$CoinRewardCopyWithImpl<$Res>
    implements _$CoinRewardCopyWith<$Res> {
  __$CoinRewardCopyWithImpl(this._self, this._then);

  final _CoinReward _self;
  final $Res Function(_CoinReward) _then;

/// Create a copy of CoinReward
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completion = null,Object? newStars = null,Object? perfectBonus = null,Object? replay = null,}) {
  return _then(_CoinReward(
completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as int,newStars: null == newStars ? _self.newStars : newStars // ignore: cast_nullable_to_non_nullable
as int,perfectBonus: null == perfectBonus ? _self.perfectBonus : perfectBonus // ignore: cast_nullable_to_non_nullable
as int,replay: null == replay ? _self.replay : replay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
