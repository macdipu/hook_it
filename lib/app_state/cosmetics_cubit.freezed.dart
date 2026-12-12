// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cosmetics_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CosmeticsState {

 CosmeticsStatus get status; Set<String> get owned; CosmeticLoadout get loadout;
/// Create a copy of CosmeticsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CosmeticsStateCopyWith<CosmeticsState> get copyWith => _$CosmeticsStateCopyWithImpl<CosmeticsState>(this as CosmeticsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CosmeticsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CosmeticsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.owned, _this.owned)&&(identical(other.loadout, _this.loadout) || other.loadout == _this.loadout));
}


@override
int get hashCode {
  final _this = this as CosmeticsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.owned),_this.loadout);
}

@override
String toString() {
  final _this = this as CosmeticsState;
  return 'CosmeticsState(status: ${_this.status}, owned: ${_this.owned}, loadout: ${_this.loadout})';
}


}

/// @nodoc
abstract mixin class $CosmeticsStateCopyWith<$Res>  {
  factory $CosmeticsStateCopyWith(CosmeticsState value, $Res Function(CosmeticsState) _then) = _$CosmeticsStateCopyWithImpl;
@useResult
$Res call({
 CosmeticsStatus status, Set<String> owned, CosmeticLoadout loadout
});


$CosmeticLoadoutCopyWith<$Res> get loadout;

}
/// @nodoc
class _$CosmeticsStateCopyWithImpl<$Res>
    implements $CosmeticsStateCopyWith<$Res> {
  _$CosmeticsStateCopyWithImpl(this._self, this._then);

  final CosmeticsState _self;
  final $Res Function(CosmeticsState) _then;

/// Create a copy of CosmeticsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? owned = null,Object? loadout = null,}) {
  return _then(CosmeticsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CosmeticsStatus,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as Set<String>,loadout: null == loadout ? _self.loadout : loadout // ignore: cast_nullable_to_non_nullable
as CosmeticLoadout,
  ));
}
/// Create a copy of CosmeticsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CosmeticLoadoutCopyWith<$Res> get loadout {
  
  return $CosmeticLoadoutCopyWith<$Res>(_self.loadout, (value) {
    return _then(_self.copyWith(loadout: value));
  });
}
}


/// Adds pattern-matching-related methods to [CosmeticsState].
extension CosmeticsStatePatterns on CosmeticsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CosmeticsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CosmeticsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CosmeticsState value)  $default,){
final _that = this;
switch (_that) {
case _CosmeticsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CosmeticsState value)?  $default,){
final _that = this;
switch (_that) {
case _CosmeticsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CosmeticsStatus status,  Set<String> owned,  CosmeticLoadout loadout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CosmeticsState() when $default != null:
return $default(_that.status,_that.owned,_that.loadout);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CosmeticsStatus status,  Set<String> owned,  CosmeticLoadout loadout)  $default,) {final _that = this;
switch (_that) {
case _CosmeticsState():
return $default(_that.status,_that.owned,_that.loadout);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CosmeticsStatus status,  Set<String> owned,  CosmeticLoadout loadout)?  $default,) {final _that = this;
switch (_that) {
case _CosmeticsState() when $default != null:
return $default(_that.status,_that.owned,_that.loadout);case _:
  return null;

}
}

}

/// @nodoc


class _CosmeticsState extends CosmeticsState {
  const _CosmeticsState({this.status = CosmeticsStatus.initial,  Set<String> owned = const <String>{}, this.loadout = const CosmeticLoadout()}): _owned = owned,super._();
  

@override@JsonKey() final  CosmeticsStatus status;
 final  Set<String> _owned;
@override@JsonKey() Set<String> get owned {
  if (_owned is EqualUnmodifiableSetView) return _owned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_owned);
}

@override@JsonKey() final  CosmeticLoadout loadout;

/// Create a copy of CosmeticsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CosmeticsStateCopyWith<_CosmeticsState> get copyWith => __$CosmeticsStateCopyWithImpl<_CosmeticsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CosmeticsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.owned, _owned)&&(identical(other.loadout, loadout) || other.loadout == loadout));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_owned),loadout);
}

@override
String toString() {
    return 'CosmeticsState(status: $status, owned: $owned, loadout: $loadout)';
}


}

/// @nodoc
abstract mixin class _$CosmeticsStateCopyWith<$Res> implements $CosmeticsStateCopyWith<$Res> {
  factory _$CosmeticsStateCopyWith(_CosmeticsState value, $Res Function(_CosmeticsState) _then) = __$CosmeticsStateCopyWithImpl;
@override @useResult
$Res call({
 CosmeticsStatus status, Set<String> owned, CosmeticLoadout loadout
});


@override $CosmeticLoadoutCopyWith<$Res> get loadout;

}
/// @nodoc
class __$CosmeticsStateCopyWithImpl<$Res>
    implements _$CosmeticsStateCopyWith<$Res> {
  __$CosmeticsStateCopyWithImpl(this._self, this._then);

  final _CosmeticsState _self;
  final $Res Function(_CosmeticsState) _then;

/// Create a copy of CosmeticsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? owned = null,Object? loadout = null,}) {
  return _then(_CosmeticsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CosmeticsStatus,owned: null == owned ? _self._owned : owned // ignore: cast_nullable_to_non_nullable
as Set<String>,loadout: null == loadout ? _self.loadout : loadout // ignore: cast_nullable_to_non_nullable
as CosmeticLoadout,
  ));
}

/// Create a copy of CosmeticsState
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
