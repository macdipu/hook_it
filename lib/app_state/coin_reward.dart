import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/data/models/level_result.dart';

part 'coin_reward.freezed.dart';

/// The coins earned for one level completion, by source
/// (docs/09-economy-and-monetization.md §2).
@freezed
abstract class CoinReward with _$CoinReward {
  /// Creates a reward.
  const factory CoinReward({
    @Default(0) int completion,
    @Default(0) int newStars,
    @Default(0) int perfectBonus,
    @Default(0) int replay,
  }) = _CoinReward;

  const CoinReward._();

  /// No coins.
  static const none = CoinReward();

  /// All coins in this reward.
  int get total => completion + newStars + perfectBonus + replay;
}

/// Coins earned for finishing a level with [stars], given the earlier best
/// [previous] (`null` when the level was never completed).
///
/// - First completion: [kCoinsFirstCompletion].
/// - Replay (already completed): [kCoinsReplay].
/// - Each star above the earlier best: [kCoinsPerNewStar].
/// - Reaching [kMaxStars] for the first time: [kCoinsPerfectBonus].
///
/// A replay that earns new stars gets both the replay coins and the
/// new-star coins.
CoinReward calculateCoinReward({
  required int stars,
  required LevelResult? previous,
}) {
  final previousStars = previous?.stars ?? 0;
  final gained = math.max(0, stars - previousStars);
  return CoinReward(
    completion: previous == null ? kCoinsFirstCompletion : 0,
    replay: previous == null ? 0 : kCoinsReplay,
    newStars: gained * kCoinsPerNewStar,
    perfectBonus: stars >= kMaxStars && previousStars < kMaxStars
        ? kCoinsPerfectBonus
        : 0,
  );
}
