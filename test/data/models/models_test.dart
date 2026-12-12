import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/models/settings.dart';

Map<String, dynamic> _viaString(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

void main() {
  final result = LevelResult(
    levelId: 'w1_001',
    stars: 3,
    bestMoves: 2,
    allGears: true,
    completedAt: DateTime.utc(2026, 12, 12, 10),
  );

  test('LevelResult round-trips', () {
    expect(LevelResult.fromJson(_viaString(result.toJson())), result);
  });

  test('PlayerProgress round-trips, including the cosmetics set', () {
    final progress = PlayerProgress(
      results: {'w1_001': result},
      coins: 140,
      ownedCosmetics: {'hook_gold'},
      loadout: const CosmeticLoadout(hook: 'hook_gold'),
    );
    expect(PlayerProgress.fromJson(_viaString(progress.toJson())), progress);
  });

  test('PlayerProgress defaults to an empty fresh install', () {
    final fresh = PlayerProgress.fromJson(const {});
    expect(fresh.coins, 0);
    expect(fresh.loadout, const CosmeticLoadout());
    expect(fresh.schemaVersion, 1);
  });

  test('Settings round-trips and has install defaults', () {
    const settings = Settings(reduceMotion: true, languageCode: 'en');
    expect(Settings.fromJson(_viaString(settings.toJson())), settings);
    expect(const Settings().musicVolume, 0.8);
  });
}
