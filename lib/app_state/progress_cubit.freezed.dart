// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgressState {

 ProgressStatus get status; Map<String, LevelResult> get results; Set<String> get seenMechanics; LevelManifest? get manifest;
/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressStateCopyWith<ProgressState> get copyWith => _$ProgressStateCopyWithImpl<ProgressState>(this as ProgressState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProgressState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgressState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.seenMechanics, _this.seenMechanics)&&(identical(other.manifest, _this.manifest) || other.manifest == _this.manifest));
}


@override
int get hashCode {
  final _this = this as ProgressState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.seenMechanics),_this.manifest);
}

@override
String toString() {
  final _this = this as ProgressState;
  return 'ProgressState(status: ${_this.status}, results: ${_this.results}, seenMechanics: ${_this.seenMechanics}, manifest: ${_this.manifest})';
}


}

/// @nodoc
abstract mixin class $ProgressStateCopyWith<$Res>  {
  factory $ProgressStateCopyWith(ProgressState value, $Res Function(ProgressState) _then) = _$ProgressStateCopyWithImpl;
@useResult
$Res call({
 ProgressStatus status, Map<String, LevelResult> results, Set<String> seenMechanics, LevelManifest? manifest
});


$LevelManifestCopyWith<$Res>? get manifest;

}
/// @nodoc
class _$ProgressStateCopyWithImpl<$Res>
    implements $ProgressStateCopyWith<$Res> {
  _$ProgressStateCopyWithImpl(this._self, this._then);

  final ProgressState _self;
  final $Res Function(ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? results = null,Object? seenMechanics = null,Object? manifest = freezed,}) {
  return _then(ProgressState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProgressStatus,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as Map<String, LevelResult>,seenMechanics: null == seenMechanics ? _self.seenMechanics : seenMechanics // ignore: cast_nullable_to_non_nullable
as Set<String>,manifest: freezed == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as LevelManifest?,
  ));
}
/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelManifestCopyWith<$Res>? get manifest {
    if (_self.manifest == null) {
    return null;
  }

  return $LevelManifestCopyWith<$Res>(_self.manifest!, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProgressState].
extension ProgressStatePatterns on ProgressState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgressState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgressState value)  $default,){
final _that = this;
switch (_that) {
case _ProgressState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgressState value)?  $default,){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProgressStatus status,  Map<String, LevelResult> results,  Set<String> seenMechanics,  LevelManifest? manifest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.status,_that.results,_that.seenMechanics,_that.manifest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProgressStatus status,  Map<String, LevelResult> results,  Set<String> seenMechanics,  LevelManifest? manifest)  $default,) {final _that = this;
switch (_that) {
case _ProgressState():
return $default(_that.status,_that.results,_that.seenMechanics,_that.manifest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProgressStatus status,  Map<String, LevelResult> results,  Set<String> seenMechanics,  LevelManifest? manifest)?  $default,) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.status,_that.results,_that.seenMechanics,_that.manifest);case _:
  return null;

}
}

}

/// @nodoc


class _ProgressState extends ProgressState {
  const _ProgressState({this.status = ProgressStatus.initial,  Map<String, LevelResult> results = const <String, LevelResult>{},  Set<String> seenMechanics = const <String>{}, this.manifest}): _results = results,_seenMechanics = seenMechanics,super._();
  

@override@JsonKey() final  ProgressStatus status;
 final  Map<String, LevelResult> _results;
@override@JsonKey() Map<String, LevelResult> get results {
  if (_results is EqualUnmodifiableMapView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_results);
}

 final  Set<String> _seenMechanics;
@override@JsonKey() Set<String> get seenMechanics {
  if (_seenMechanics is EqualUnmodifiableSetView) return _seenMechanics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_seenMechanics);
}

@override final  LevelManifest? manifest;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressStateCopyWith<_ProgressState> get copyWith => __$ProgressStateCopyWithImpl<_ProgressState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgressState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.seenMechanics, _seenMechanics)&&(identical(other.manifest, manifest) || other.manifest == manifest));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_seenMechanics),manifest);
}

@override
String toString() {
    return 'ProgressState(status: $status, results: $results, seenMechanics: $seenMechanics, manifest: $manifest)';
}


}

/// @nodoc
abstract mixin class _$ProgressStateCopyWith<$Res> implements $ProgressStateCopyWith<$Res> {
  factory _$ProgressStateCopyWith(_ProgressState value, $Res Function(_ProgressState) _then) = __$ProgressStateCopyWithImpl;
@override @useResult
$Res call({
 ProgressStatus status, Map<String, LevelResult> results, Set<String> seenMechanics, LevelManifest? manifest
});


@override $LevelManifestCopyWith<$Res>? get manifest;

}
/// @nodoc
class __$ProgressStateCopyWithImpl<$Res>
    implements _$ProgressStateCopyWith<$Res> {
  __$ProgressStateCopyWithImpl(this._self, this._then);

  final _ProgressState _self;
  final $Res Function(_ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? results = null,Object? seenMechanics = null,Object? manifest = freezed,}) {
  return _then(_ProgressState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProgressStatus,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as Map<String, LevelResult>,seenMechanics: null == seenMechanics ? _self._seenMechanics : seenMechanics // ignore: cast_nullable_to_non_nullable
as Set<String>,manifest: freezed == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as LevelManifest?,
  ));
}

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelManifestCopyWith<$Res>? get manifest {
    if (_self.manifest == null) {
    return null;
  }

  return $LevelManifestCopyWith<$Res>(_self.manifest!, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}
}

// dart format on
