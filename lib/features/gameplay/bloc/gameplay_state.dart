import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';

part 'gameplay_state.freezed.dart';

/// The phase of the gameplay session.
enum GameplayStatus { loading, playing, paused, won, failed, error }

/// What the hint flow is asking the player, if anything
/// (docs/09-economy-and-monetization.md §4).
enum HintPrompt {
  /// Nothing to ask.
  none,

  /// The hint is not free and the balance is too low: offer a rewarded ad
  /// or cancel.
  needCoinsOrAd,

  /// The rewarded ad could not be shown (or was not watched to the end);
  /// tell the player no hint was given.
  adUnavailable,
}

/// The gameplay session as the HUD sees it
/// (docs/03-low-level-design.md §4.1).
@freezed
abstract class GameplayState with _$GameplayState {
  /// Creates the state.
  const factory GameplayState({
    @Default(GameplayStatus.loading) GameplayStatus status,
    @Default('') String levelId,
    @Default('') String levelName,
    @Default(RopePhase.idle) RopePhase rope,
    @Default(0) int moves,
    @Default(0) int maxMoves,
    @Default(0) int gears,
    @Default(0) int gearsTotal,

    /// The attempt number, starting at 1; each `LevelReset` adds one.
    @Default(1) int attempt,
    @Default(0) int hintsUsed,

    /// Whether the player has started the clock of the first attempt; until
    /// then the goal card is shown.
    @Default(false) bool started,

    /// What the coach is telling the player to do.
    CoachTip? coach,

    /// What the hint flow is asking; the screen shows it, then sends
    /// `HintAdRequested` or `HintPromptDismissed`.
    @Default(HintPrompt.none) HintPrompt hintPrompt,

    /// This attempt's result, set when [status] is [GameplayStatus.won].
    LevelResult? result,

    /// The best stars before this win (0 if the level was new).
    @Default(0) int previousStars,

    /// Coins earned by this win.
    @Default(CoinReward.none) CoinReward reward,

    /// Why loading failed, when [status] is [GameplayStatus.error].
    String? error,
  }) = _GameplayState;

  const GameplayState._();

  /// Whether the moves are still within the three-star limit.
  bool get withinMoveLimit => moves <= maxMoves;

  /// Whether the next hint is free (the first [kFreeHintsPerLevel] of the
  /// session).
  bool get nextHintFree => hintsUsed < kFreeHintsPerLevel;

  /// Whether there is a rope to reel in.
  bool get canReel =>
      status == GameplayStatus.playing &&
      (rope == RopePhase.tethered ||
          rope == RopePhase.anchored ||
          rope == RopePhase.mechanism);
}
