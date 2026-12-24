// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gameplay_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameplayState {

 GameplayStatus get status; String get levelId; String get levelName; RopePhase get rope; int get moves; int get maxMoves; int get gears; int get gearsTotal;/// The attempt number, starting at 1; each `LevelReset` adds one.
 int get attempt; int get hintsUsed;/// Whether the player has started the clock of the first attempt; until
/// then the goal card is shown.
 bool get started;/// What the coach is telling the player to do.
 CoachTip? get coach;/// What the hint flow is asking; the screen shows it, then sends
/// `HintAdRequested` or `HintPromptDismissed`.
 HintPrompt get hintPrompt;/// This attempt's result, set when [status] is [GameplayStatus.won].
 LevelResult? get result;/// The best stars before this win (0 if the level was new).
 int get previousStars;/// Coins earned by this win.
 CoinReward get reward;/// Why loading failed, when [status] is [GameplayStatus.error].
 String? get error;
/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameplayStateCopyWith<GameplayState> get copyWith => _$GameplayStateCopyWithImpl<GameplayState>(this as GameplayState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameplayState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameplayState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.levelId, _this.levelId) || other.levelId == _this.levelId)&&(identical(other.levelName, _this.levelName) || other.levelName == _this.levelName)&&(identical(other.rope, _this.rope) || other.rope == _this.rope)&&(identical(other.moves, _this.moves) || other.moves == _this.moves)&&(identical(other.maxMoves, _this.maxMoves) || other.maxMoves == _this.maxMoves)&&(identical(other.gears, _this.gears) || other.gears == _this.gears)&&(identical(other.gearsTotal, _this.gearsTotal) || other.gearsTotal == _this.gearsTotal)&&(identical(other.attempt, _this.attempt) || other.attempt == _this.attempt)&&(identical(other.hintsUsed, _this.hintsUsed) || other.hintsUsed == _this.hintsUsed)&&(identical(other.started, _this.started) || other.started == _this.started)&&(identical(other.coach, _this.coach) || other.coach == _this.coach)&&(identical(other.hintPrompt, _this.hintPrompt) || other.hintPrompt == _this.hintPrompt)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.previousStars, _this.previousStars) || other.previousStars == _this.previousStars)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as GameplayState;
  return Object.hash(runtimeType,_this.status,_this.levelId,_this.levelName,_this.rope,_this.moves,_this.maxMoves,_this.gears,_this.gearsTotal,_this.attempt,_this.hintsUsed,_this.started,_this.coach,_this.hintPrompt,_this.result,_this.previousStars,_this.reward,_this.error);
}

@override
String toString() {
  final _this = this as GameplayState;
  return 'GameplayState(status: ${_this.status}, levelId: ${_this.levelId}, levelName: ${_this.levelName}, rope: ${_this.rope}, moves: ${_this.moves}, maxMoves: ${_this.maxMoves}, gears: ${_this.gears}, gearsTotal: ${_this.gearsTotal}, attempt: ${_this.attempt}, hintsUsed: ${_this.hintsUsed}, started: ${_this.started}, coach: ${_this.coach}, hintPrompt: ${_this.hintPrompt}, result: ${_this.result}, previousStars: ${_this.previousStars}, reward: ${_this.reward}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $GameplayStateCopyWith<$Res>  {
  factory $GameplayStateCopyWith(GameplayState value, $Res Function(GameplayState) _then) = _$GameplayStateCopyWithImpl;
@useResult
$Res call({
 GameplayStatus status, String levelId, String levelName, RopePhase rope, int moves, int maxMoves, int gears, int gearsTotal, int attempt, int hintsUsed, bool started, CoachTip? coach, HintPrompt hintPrompt, LevelResult? result, int previousStars, CoinReward reward, String? error
});


$LevelResultCopyWith<$Res>? get result;$CoinRewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$GameplayStateCopyWithImpl<$Res>
    implements $GameplayStateCopyWith<$Res> {
  _$GameplayStateCopyWithImpl(this._self, this._then);

  final GameplayState _self;
  final $Res Function(GameplayState) _then;

/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? levelId = null,Object? levelName = null,Object? rope = null,Object? moves = null,Object? maxMoves = null,Object? gears = null,Object? gearsTotal = null,Object? attempt = null,Object? hintsUsed = null,Object? started = null,Object? coach = freezed,Object? hintPrompt = null,Object? result = freezed,Object? previousStars = null,Object? reward = null,Object? error = freezed,}) {
  return _then(GameplayState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GameplayStatus,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,levelName: null == levelName ? _self.levelName : levelName // ignore: cast_nullable_to_non_nullable
as String,rope: null == rope ? _self.rope : rope // ignore: cast_nullable_to_non_nullable
as RopePhase,moves: null == moves ? _self.moves : moves // ignore: cast_nullable_to_non_nullable
as int,maxMoves: null == maxMoves ? _self.maxMoves : maxMoves // ignore: cast_nullable_to_non_nullable
as int,gears: null == gears ? _self.gears : gears // ignore: cast_nullable_to_non_nullable
as int,gearsTotal: null == gearsTotal ? _self.gearsTotal : gearsTotal // ignore: cast_nullable_to_non_nullable
as int,attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,hintsUsed: null == hintsUsed ? _self.hintsUsed : hintsUsed // ignore: cast_nullable_to_non_nullable
as int,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,coach: freezed == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as CoachTip?,hintPrompt: null == hintPrompt ? _self.hintPrompt : hintPrompt // ignore: cast_nullable_to_non_nullable
as HintPrompt,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as LevelResult?,previousStars: null == previousStars ? _self.previousStars : previousStars // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as CoinReward,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $LevelResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoinRewardCopyWith<$Res> get reward {
  
  return $CoinRewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameplayState].
extension GameplayStatePatterns on GameplayState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameplayState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameplayState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameplayState value)  $default,){
final _that = this;
switch (_that) {
case _GameplayState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameplayState value)?  $default,){
final _that = this;
switch (_that) {
case _GameplayState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GameplayStatus status,  String levelId,  String levelName,  RopePhase rope,  int moves,  int maxMoves,  int gears,  int gearsTotal,  int attempt,  int hintsUsed,  bool started,  CoachTip? coach,  HintPrompt hintPrompt,  LevelResult? result,  int previousStars,  CoinReward reward,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameplayState() when $default != null:
return $default(_that.status,_that.levelId,_that.levelName,_that.rope,_that.moves,_that.maxMoves,_that.gears,_that.gearsTotal,_that.attempt,_that.hintsUsed,_that.started,_that.coach,_that.hintPrompt,_that.result,_that.previousStars,_that.reward,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GameplayStatus status,  String levelId,  String levelName,  RopePhase rope,  int moves,  int maxMoves,  int gears,  int gearsTotal,  int attempt,  int hintsUsed,  bool started,  CoachTip? coach,  HintPrompt hintPrompt,  LevelResult? result,  int previousStars,  CoinReward reward,  String? error)  $default,) {final _that = this;
switch (_that) {
case _GameplayState():
return $default(_that.status,_that.levelId,_that.levelName,_that.rope,_that.moves,_that.maxMoves,_that.gears,_that.gearsTotal,_that.attempt,_that.hintsUsed,_that.started,_that.coach,_that.hintPrompt,_that.result,_that.previousStars,_that.reward,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GameplayStatus status,  String levelId,  String levelName,  RopePhase rope,  int moves,  int maxMoves,  int gears,  int gearsTotal,  int attempt,  int hintsUsed,  bool started,  CoachTip? coach,  HintPrompt hintPrompt,  LevelResult? result,  int previousStars,  CoinReward reward,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _GameplayState() when $default != null:
return $default(_that.status,_that.levelId,_that.levelName,_that.rope,_that.moves,_that.maxMoves,_that.gears,_that.gearsTotal,_that.attempt,_that.hintsUsed,_that.started,_that.coach,_that.hintPrompt,_that.result,_that.previousStars,_that.reward,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _GameplayState extends GameplayState {
  const _GameplayState({this.status = GameplayStatus.loading, this.levelId = '', this.levelName = '', this.rope = RopePhase.idle, this.moves = 0, this.maxMoves = 0, this.gears = 0, this.gearsTotal = 0, this.attempt = 1, this.hintsUsed = 0, this.started = false, this.coach, this.hintPrompt = HintPrompt.none, this.result, this.previousStars = 0, this.reward = CoinReward.none, this.error}): super._();
  

@override@JsonKey() final  GameplayStatus status;
@override@JsonKey() final  String levelId;
@override@JsonKey() final  String levelName;
@override@JsonKey() final  RopePhase rope;
@override@JsonKey() final  int moves;
@override@JsonKey() final  int maxMoves;
@override@JsonKey() final  int gears;
@override@JsonKey() final  int gearsTotal;
/// The attempt number, starting at 1; each `LevelReset` adds one.
@override@JsonKey() final  int attempt;
@override@JsonKey() final  int hintsUsed;
/// Whether the player has started the clock of the first attempt; until
/// then the goal card is shown.
@override@JsonKey() final  bool started;
/// What the coach is telling the player to do.
@override final  CoachTip? coach;
/// What the hint flow is asking; the screen shows it, then sends
/// `HintAdRequested` or `HintPromptDismissed`.
@override@JsonKey() final  HintPrompt hintPrompt;
/// This attempt's result, set when [status] is [GameplayStatus.won].
@override final  LevelResult? result;
/// The best stars before this win (0 if the level was new).
@override@JsonKey() final  int previousStars;
/// Coins earned by this win.
@override@JsonKey() final  CoinReward reward;
/// Why loading failed, when [status] is [GameplayStatus.error].
@override final  String? error;

/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameplayStateCopyWith<_GameplayState> get copyWith => __$GameplayStateCopyWithImpl<_GameplayState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameplayState&&(identical(other.status, status) || other.status == status)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.levelName, levelName) || other.levelName == levelName)&&(identical(other.rope, rope) || other.rope == rope)&&(identical(other.moves, moves) || other.moves == moves)&&(identical(other.maxMoves, maxMoves) || other.maxMoves == maxMoves)&&(identical(other.gears, gears) || other.gears == gears)&&(identical(other.gearsTotal, gearsTotal) || other.gearsTotal == gearsTotal)&&(identical(other.attempt, attempt) || other.attempt == attempt)&&(identical(other.hintsUsed, hintsUsed) || other.hintsUsed == hintsUsed)&&(identical(other.started, started) || other.started == started)&&(identical(other.coach, coach) || other.coach == coach)&&(identical(other.hintPrompt, hintPrompt) || other.hintPrompt == hintPrompt)&&(identical(other.result, result) || other.result == result)&&(identical(other.previousStars, previousStars) || other.previousStars == previousStars)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,levelId,levelName,rope,moves,maxMoves,gears,gearsTotal,attempt,hintsUsed,started,coach,hintPrompt,result,previousStars,reward,error);
}

@override
String toString() {
    return 'GameplayState(status: $status, levelId: $levelId, levelName: $levelName, rope: $rope, moves: $moves, maxMoves: $maxMoves, gears: $gears, gearsTotal: $gearsTotal, attempt: $attempt, hintsUsed: $hintsUsed, started: $started, coach: $coach, hintPrompt: $hintPrompt, result: $result, previousStars: $previousStars, reward: $reward, error: $error)';
}


}

/// @nodoc
abstract mixin class _$GameplayStateCopyWith<$Res> implements $GameplayStateCopyWith<$Res> {
  factory _$GameplayStateCopyWith(_GameplayState value, $Res Function(_GameplayState) _then) = __$GameplayStateCopyWithImpl;
@override @useResult
$Res call({
 GameplayStatus status, String levelId, String levelName, RopePhase rope, int moves, int maxMoves, int gears, int gearsTotal, int attempt, int hintsUsed, bool started, CoachTip? coach, HintPrompt hintPrompt, LevelResult? result, int previousStars, CoinReward reward, String? error
});


@override $LevelResultCopyWith<$Res>? get result;@override $CoinRewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$GameplayStateCopyWithImpl<$Res>
    implements _$GameplayStateCopyWith<$Res> {
  __$GameplayStateCopyWithImpl(this._self, this._then);

  final _GameplayState _self;
  final $Res Function(_GameplayState) _then;

/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? levelId = null,Object? levelName = null,Object? rope = null,Object? moves = null,Object? maxMoves = null,Object? gears = null,Object? gearsTotal = null,Object? attempt = null,Object? hintsUsed = null,Object? started = null,Object? coach = freezed,Object? hintPrompt = null,Object? result = freezed,Object? previousStars = null,Object? reward = null,Object? error = freezed,}) {
  return _then(_GameplayState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GameplayStatus,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,levelName: null == levelName ? _self.levelName : levelName // ignore: cast_nullable_to_non_nullable
as String,rope: null == rope ? _self.rope : rope // ignore: cast_nullable_to_non_nullable
as RopePhase,moves: null == moves ? _self.moves : moves // ignore: cast_nullable_to_non_nullable
as int,maxMoves: null == maxMoves ? _self.maxMoves : maxMoves // ignore: cast_nullable_to_non_nullable
as int,gears: null == gears ? _self.gears : gears // ignore: cast_nullable_to_non_nullable
as int,gearsTotal: null == gearsTotal ? _self.gearsTotal : gearsTotal // ignore: cast_nullable_to_non_nullable
as int,attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,hintsUsed: null == hintsUsed ? _self.hintsUsed : hintsUsed // ignore: cast_nullable_to_non_nullable
as int,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,coach: freezed == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as CoachTip?,hintPrompt: null == hintPrompt ? _self.hintPrompt : hintPrompt // ignore: cast_nullable_to_non_nullable
as HintPrompt,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as LevelResult?,previousStars: null == previousStars ? _self.previousStars : previousStars // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as CoinReward,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $LevelResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of GameplayState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoinRewardCopyWith<$Res> get reward {
  
  return $CoinRewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}

// dart format on
