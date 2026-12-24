import 'dart:convert';
import 'dart:math' as math;

import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [ProgressRepository] storing one JSON blob in `SharedPreferences`
/// (ADR-0010).
///
/// Progress is cached in memory after the first [load]; every write is a
/// full save of the blob under [storageKey].
///
/// Corrupted data (bad JSON or a shape that does not parse) is copied to
/// `progress.corrupt.<epochMs>` and replaced by a fresh [PlayerProgress],
/// so the app never crashes on a bad save.
class PrefsProgressRepository implements ProgressRepository {
  /// Creates the repository over `prefs`; [now] gives the backup timestamp.
  PrefsProgressRepository(this._prefs, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// The key holding the progress blob.
  static const storageKey = 'progress.v1';

  /// The prefix of backup keys for corrupted blobs.
  static const corruptKeyPrefix = 'progress.corrupt.';

  final SharedPreferences _prefs;
  final DateTime Function() _now;
  PlayerProgress? _cache;

  @override
  Future<PlayerProgress> load() async => _cache ??= await _read();

  Future<PlayerProgress> _read() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const PlayerProgress();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return PlayerProgress.fromJson(json);
    } on Object {
      final backupKey = '$corruptKeyPrefix${_now().millisecondsSinceEpoch}';
      await _prefs.setString(backupKey, raw);
      await _prefs.remove(storageKey);
      return const PlayerProgress();
    }
  }

  Future<PlayerProgress> _write(PlayerProgress progress) async {
    await _prefs.setString(storageKey, jsonEncode(progress.toJson()));
    return _cache = progress;
  }

  /// Saves [result], merged with any earlier result for the same level.
  ///
  /// The merge keeps the most stars, the fewest moves and `allGears` once
  /// it was ever true. `completedAt` moves to the new result's time only if
  /// the new result improved one of those fields; otherwise it keeps the
  /// time of the earlier best.
  @override
  Future<PlayerProgress> saveResult(LevelResult result) async {
    final progress = await load();
    final merged = mergeResults(progress.results[result.levelId], result);
    return await _write(
      progress.copyWith(results: {...progress.results, result.levelId: merged}),
    );
  }

  @override
  Future<PlayerProgress> addCoins(int amount, CoinSource source) async {
    assert(amount >= 0, 'Use purchase to spend coins');
    final progress = await load();
    return await _write(progress.copyWith(coins: progress.coins + amount));
  }

  @override
  Future<PlayerProgress?> spendCoins(int amount, String reason) async {
    assert(amount >= 0, 'Spend a positive amount');
    final progress = await load();
    if (progress.coins < amount) return null;
    return await _write(progress.copyWith(coins: progress.coins - amount));
  }

  @override
  Future<PlayerProgress?> purchase(String itemId, int price) async {
    final progress = await load();
    if (progress.ownedCosmetics.contains(itemId) || progress.coins < price) {
      return null;
    }
    return await _write(
      progress.copyWith(
        coins: progress.coins - price,
        ownedCosmetics: {...progress.ownedCosmetics, itemId},
      ),
    );
  }

  @override
  Future<PlayerProgress> markMechanicsSeen(Set<String> mechanics) async {
    final progress = await load();
    if (progress.seenMechanics.containsAll(mechanics)) return progress;
    return await _write(
      progress.copyWith(
        seenMechanics: {...progress.seenMechanics, ...mechanics},
      ),
    );
  }

  @override
  Future<PlayerProgress> saveLoadout(CosmeticLoadout loadout) async {
    final progress = await load();
    return await _write(progress.copyWith(loadout: loadout));
  }
}

/// Merges [next] into the earlier best [previous] for the same level.
///
/// See [PrefsProgressRepository.saveResult] for the rules.
LevelResult mergeResults(LevelResult? previous, LevelResult next) {
  if (previous == null) return next;
  final improved =
      next.stars > previous.stars ||
      next.bestMoves < previous.bestMoves ||
      (next.allGears && !previous.allGears);
  return LevelResult(
    levelId: next.levelId,
    stars: math.max(previous.stars, next.stars),
    bestMoves: math.min(previous.bestMoves, next.bestMoves),
    allGears: previous.allGears || next.allGears,
    completedAt: improved ? next.completedAt : previous.completedAt,
  );
}
