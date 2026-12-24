import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/models/player_progress.dart';

/// Where coins came from (docs/09-economy-and-monetization.md §2).
enum CoinSource {
  levelComplete,
  newStar,
  perfectBonus,
  replay,
  rewardedAd,
  dailyLogin,
}

/// Saved player progress (ADR-0010). Every write is a full save.
abstract interface class ProgressRepository {
  /// Loads progress; corrupted data is backed up and replaced by a fresh
  /// [PlayerProgress].
  Future<PlayerProgress> load();

  /// Saves [result], keeping the best stars, the fewest moves and
  /// `allGears` if it was ever true.
  Future<PlayerProgress> saveResult(LevelResult result);

  /// Adds [amount] coins from [source].
  Future<PlayerProgress> addCoins(int amount, CoinSource source);

  /// Spends [amount] coins on [reason] (for example `hint`) in one write.
  ///
  /// Returns `null` without saving when the balance is too low.
  Future<PlayerProgress?> spendCoins(int amount, String reason);

  /// Spends [price] coins on cosmetic [itemId] and grants it in one write.
  ///
  /// Returns `null` without saving when the balance is too low or the item
  /// is already owned.
  Future<PlayerProgress?> purchase(String itemId, int price);

  /// Remembers that the player was told about [mechanics].
  Future<PlayerProgress> markMechanicsSeen(Set<String> mechanics);

  /// Equips [loadout].
  Future<PlayerProgress> saveLoadout(CosmeticLoadout loadout);
}
