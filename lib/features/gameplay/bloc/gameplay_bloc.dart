import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_event.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_state.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/star_calculator.dart';
import 'package:hook_it/simulation/win_status.dart';

export 'gameplay_event.dart';
export 'gameplay_state.dart';

/// One gameplay session, scoped to the `/play/:levelId` route (ADR-0014).
///
/// Owns the [HookItGameController]: UI intents go to the controller and
/// the game reports back through its event stream. The bloc never touches
/// physics.
///
/// **Hints** (docs/09-economy-and-monetization.md §4): the first
/// [kFreeHintsPerLevel] hints of the session (this route, across resets) are
/// free; later ones spend [kHintCoinPrice] coins through [WalletCubit]. When
/// the balance is too low the state asks the player
/// ([HintPrompt.needCoinsOrAd]); a watched rewarded ad then pays for the
/// hint.
class GameplayBloc extends Bloc<GameplayEvent, GameplayState> {
  /// Creates the bloc; [now] stamps results and is injectable for tests.
  GameplayBloc({
    required this._levels,
    required this._controllerFactory,
    required this._progress,
    required this._wallet,
    required this._analytics,
    required this._ads,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const GameplayState()) {
    on<GameplayStarted>(_onStarted, transformer: droppable());
    on<GameEventReceived>(_onGameEvent, transformer: sequential());
    on<ReelPressed>(_onReelPressed);
    on<ReelReleased>(_onReelReleased);
    on<ResetPressed>(_onReset, transformer: droppable());
    on<HintPressed>(_onHint, transformer: droppable());
    on<AutoplayPressed>(_onAutoplay, transformer: droppable());
    on<PauseToggled>(_onPauseToggled);
    on<HintAdRequested>(_onHintAd, transformer: droppable());
    on<HintPromptDismissed>(_onHintPromptDismissed);
    on<PresentationChanged>(_onPresentationChanged);
  }

  final LevelRepository _levels;
  final HookItGameControllerFactory _controllerFactory;
  final ProgressCubit _progress;
  final WalletCubit _wallet;
  final AnalyticsService _analytics;
  final AdsService _ads;
  final DateTime Function() _now;

  HookItGameController? _controller;
  StreamSubscription<GameEvent>? _subscription;
  DateTime? _startedAt;
  bool _resetRequested = false;

  /// An Auto-play restart is on its way: its `LevelReset` starts an
  /// auto-played attempt.
  bool _autoplayRequested = false;

  /// The current attempt is auto-played (debug): a win records nothing.
  bool _autoplaying = false;

  /// The controller of the running level; `null` until it has loaded.
  HookItGameController? get controller => _controller;

  Future<void> _onStarted(
    GameplayStarted event,
    Emitter<GameplayState> emit,
  ) async {
    emit(GameplayState(levelId: event.levelId));
    try {
      final level = await _levels.load(event.levelId);
      final controller = _controller = _controllerFactory(level);
      _subscription = controller.events.listen(
        (e) => add(GameEventReceived(e)),
      );
      _startedAt = _now();
      emit(
        state.copyWith(
          status: GameplayStatus.playing,
          levelName: level.name,
          maxMoves: level.stars.maxMoves,
          gearsTotal: level.gears.length,
        ),
      );
      unawaited(
        _analytics.log(AnalyticsEvents.levelStart, {
          'level_id': event.levelId,
          'attempt_no': state.attempt,
          'is_replay': _progress.state.resultFor(event.levelId) != null,
        }),
      );
    } on Object catch (error, stackTrace) {
      emit(
        state.copyWith(status: GameplayStatus.error, error: error.toString()),
      );
      addError(error, stackTrace);
    }
  }

  Future<void> _onGameEvent(
    GameEventReceived event,
    Emitter<GameplayState> emit,
  ) async {
    switch (event.event) {
      case MoveMade(:final moves):
        emit(state.copyWith(moves: moves));
      case GearCollected(:final collected, :final total):
        emit(state.copyWith(gears: collected, gearsTotal: total));
      case RopeChanged(:final phase):
        emit(state.copyWith(rope: phase));
      case final LevelWon won:
        await _onWon(won, emit);
      case LevelFailed(:final reason):
        if (state.status != GameplayStatus.playing) return;
        emit(state.copyWith(status: GameplayStatus.failed));
        unawaited(
          _analytics.log(AnalyticsEvents.levelFail, {
            'level_id': state.levelId,
            'reason': switch (reason) {
              FailReason.requiredPayloadDestroyed => 'destroyed',
              FailReason.outOfBounds => 'out_of_bounds',
            },
          }),
        );
      case LevelReset():
        final manual = _resetRequested;
        _resetRequested = false;
        _autoplaying = _autoplayRequested;
        _autoplayRequested = false;
        unawaited(
          _analytics.log(AnalyticsEvents.levelReset, {
            'level_id': state.levelId,
            'attempt_no': state.attempt,
            'moves': state.moves,
            'reason': manual ? 'manual' : 'auto_fail',
          }),
        );
        emit(
          state.copyWith(
            status: state.status == GameplayStatus.paused
                ? GameplayStatus.paused
                : GameplayStatus.playing,
            attempt: state.attempt + 1,
            moves: 0,
            gears: 0,
            rope: RopePhase.idle,
            coach: null,
            result: null,
            reward: CoinReward.none,
          ),
        );
      case LevelStarted():
        emit(state.copyWith(started: true));
      case CoachChanged(:final tip):
        emit(state.copyWith(coach: tip));
      case AimChanged() || PayloadLost():
        break;
    }
  }

  Future<void> _onWon(LevelWon won, Emitter<GameplayState> emit) async {
    if (state.status != GameplayStatus.playing) return;
    final stars = calculateStars(
      won: true,
      gearsCollected: won.gears,
      gearsTotal: state.gearsTotal,
      moves: won.moves,
      maxMoves: state.maxMoves,
    );
    final previous = _progress.state.resultFor(state.levelId);
    final result = LevelResult(
      levelId: state.levelId,
      stars: stars,
      bestMoves: won.moves,
      allGears: won.gears >= state.gearsTotal,
      completedAt: _now(),
    );
    if (_autoplaying) {
      // Debug Auto-play: show the result, but save no stars, coins or
      // unlocks and log nothing.
      emit(
        state.copyWith(
          status: GameplayStatus.won,
          moves: won.moves,
          gears: won.gears,
          result: result,
          previousStars: previous?.stars ?? 0,
          reward: CoinReward.none,
        ),
      );
      return;
    }
    final reward = calculateCoinReward(stars: stars, previous: previous);
    await _progress.recordResult(result);
    await _wallet.earnReward(reward);
    final startedAt = _startedAt;
    unawaited(
      _analytics.log(AnalyticsEvents.levelComplete, {
        'level_id': state.levelId,
        'stars': stars,
        'moves': won.moves,
        'gears': won.gears,
        'attempts': state.attempt,
        'seconds_total': startedAt == null
            ? 0
            : _now().difference(startedAt).inSeconds,
      }),
    );
    emit(
      state.copyWith(
        status: GameplayStatus.won,
        moves: won.moves,
        gears: won.gears,
        result: result,
        previousStars: previous?.stars ?? 0,
        reward: reward,
      ),
    );
  }

  void _onReelPressed(ReelPressed event, Emitter<GameplayState> emit) {
    if (state.canReel) _controller?.reel(on: true);
  }

  void _onReelReleased(ReelReleased event, Emitter<GameplayState> emit) {
    _controller?.reel(on: false);
  }

  Future<void> _onReset(ResetPressed event, Emitter<GameplayState> emit) async {
    final controller = _controller;
    if (controller == null) return;
    _resetRequested = true;
    if (state.status == GameplayStatus.paused) {
      controller.resume();
      emit(state.copyWith(status: GameplayStatus.playing));
    }
    await controller.reset();
  }

  Future<void> _onAutoplay(
    AutoplayPressed event,
    Emitter<GameplayState> emit,
  ) async {
    final controller = _controller;
    if (controller == null) return;
    _resetRequested = true;
    _autoplayRequested = true;
    if (state.status == GameplayStatus.paused) {
      controller.resume();
      emit(state.copyWith(status: GameplayStatus.playing));
    }
    await controller.autoplay();
  }

  Future<void> _onHint(HintPressed event, Emitter<GameplayState> emit) async {
    final controller = _controller;
    if (controller == null ||
        state.status != GameplayStatus.playing ||
        state.hintPrompt != HintPrompt.none) {
      return;
    }
    if (state.nextHintFree) {
      await _giveHint(controller, emit, source: _HintSource.free);
    } else if (await _wallet.spendCoins(kHintCoinPrice, kHintSpendReason)) {
      await _giveHint(controller, emit, source: _HintSource.coins);
    } else {
      emit(state.copyWith(hintPrompt: HintPrompt.needCoinsOrAd));
    }
  }

  Future<void> _onHintAd(
    HintAdRequested event,
    Emitter<GameplayState> emit,
  ) async {
    if (state.hintPrompt != HintPrompt.needCoinsOrAd) return;
    final result = await _ads.showRewarded(kHintAdPlacement);
    final controller = _controller;
    if (result != AdResult.rewarded || controller == null) {
      emit(state.copyWith(hintPrompt: HintPrompt.adUnavailable));
      return;
    }
    emit(state.copyWith(hintPrompt: HintPrompt.none));
    await _giveHint(controller, emit, source: _HintSource.ad);
  }

  void _onHintPromptDismissed(
    HintPromptDismissed event,
    Emitter<GameplayState> emit,
  ) {
    if (state.hintPrompt == HintPrompt.none) return;
    emit(state.copyWith(hintPrompt: HintPrompt.none));
  }

  /// Shows the hint, counts it and logs where it came from.
  Future<void> _giveHint(
    HookItGameController controller,
    Emitter<GameplayState> emit, {
    required _HintSource source,
  }) async {
    await controller.showHint();
    final hintIndex = state.hintsUsed + 1;
    emit(state.copyWith(hintsUsed: hintIndex));
    unawaited(
      _analytics.log(AnalyticsEvents.hintUsed, {
        'level_id': state.levelId,
        'hint_index': hintIndex,
        'source': source.name,
      }),
    );
  }

  void _onPresentationChanged(
    PresentationChanged event,
    Emitter<GameplayState> emit,
  ) {
    // Only controllers that draw a real game take presentation changes.
    if (_controller case final GamePresentationTarget target) {
      target.applyPresentation(event.presentation);
    }
  }

  void _onPauseToggled(PauseToggled event, Emitter<GameplayState> emit) {
    final controller = _controller;
    if (controller == null) return;
    switch (state.status) {
      case GameplayStatus.playing:
        controller.pause();
        emit(state.copyWith(status: GameplayStatus.paused));
      case GameplayStatus.paused:
        controller.resume();
        emit(state.copyWith(status: GameplayStatus.playing));
      case GameplayStatus.loading ||
          GameplayStatus.won ||
          GameplayStatus.failed ||
          GameplayStatus.error:
        break;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _controller?.dispose();
    return await super.close();
  }
}

/// Where a hint came from; the name is the analytics `source`
/// (docs/12-analytics.md).
enum _HintSource { free, coins, ad }
