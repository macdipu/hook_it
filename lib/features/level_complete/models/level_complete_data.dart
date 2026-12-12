import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:meta/meta.dart';

/// What the player chose on the Level Complete screen.
enum LevelCompleteAction { next, retry, levels }

/// Everything the Level Complete screen shows; passed as the route's
/// `extra`.
@immutable
class LevelCompleteData {
  /// Creates the data.
  const LevelCompleteData({
    required this.result,
    required this.reward,
    required this.maxMoves,
    required this.gearsTotal,
    this.previousStars = 0,
    this.nextLevelId,
  });

  /// This attempt's result.
  final LevelResult result;

  /// Coins earned.
  final CoinReward reward;

  /// The three-star move limit.
  final int maxMoves;

  /// Gears in the level.
  final int gearsTotal;

  /// The best stars before this win.
  final int previousStars;

  /// The next level, or `null` after the last one.
  final String? nextLevelId;

  /// Whether the gears star was missed.
  bool get missedGears => !result.allGears;

  /// Whether the moves star was missed.
  bool get missedMoves => result.bestMoves > maxMoves;
}
