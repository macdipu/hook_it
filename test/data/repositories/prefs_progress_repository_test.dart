import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/helpers/fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12);

  Future<(PrefsProgressRepository, SharedPreferences)> create([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    return (PrefsProgressRepository(prefs, now: () => now), prefs);
  }

  group('PrefsProgressRepository', () {
    test('loads fresh progress when nothing is saved', () async {
      final (repo, _) = await create();
      expect(await repo.load(), const PlayerProgress());
    });

    test('round-trips through the progress.v1 blob', () async {
      final (repo, prefs) = await create();
      await repo.saveResult(testResult('w1_001'));
      await repo.addCoins(70, CoinSource.levelComplete);

      final progress = await PrefsProgressRepository(prefs).load();
      expect(progress.coins, 70);
      expect(progress.results['w1_001'], testResult('w1_001'));
      expect(prefs.getString(PrefsProgressRepository.storageKey), isNotNull);
    });

    test('backs up corrupted JSON and starts fresh', () async {
      final (repo, prefs) = await create({
        PrefsProgressRepository.storageKey: '{not json',
      });
      expect(await repo.load(), const PlayerProgress());
      final backupKey =
          '${PrefsProgressRepository.corruptKeyPrefix}'
          '${now.millisecondsSinceEpoch}';
      expect(prefs.getString(backupKey), '{not json');
      expect(prefs.getString(PrefsProgressRepository.storageKey), isNull);
    });

    test('backs up JSON of the wrong shape', () async {
      final (repo, prefs) = await create({
        PrefsProgressRepository.storageKey: jsonEncode({'coins': 'many'}),
      });
      expect(await repo.load(), const PlayerProgress());
      expect(
        prefs.getKeys().where(
          (k) => k.startsWith(PrefsProgressRepository.corruptKeyPrefix),
        ),
        hasLength(1),
      );
    });

    group('saveResult merge', () {
      test('keeps max stars, min moves, sticky allGears', () async {
        final (repo, _) = await create();
        await repo.saveResult(testResult('a', bestMoves: 5));
        final progress = await repo.saveResult(
          testResult('a', stars: 1, allGears: false),
        );
        final merged = progress.results['a']!;
        expect(merged.stars, 3);
        expect(merged.bestMoves, 2);
        expect(merged.allGears, isTrue);
      });

      test('moves completedAt only when improved', () {
        final first = testResult('a', stars: 2, bestMoves: 3);
        final later = DateTime.utc(2027);
        final same = first.copyWith(completedAt: later);
        expect(mergeResults(first, same).completedAt, first.completedAt);
        final better = first.copyWith(stars: 3, completedAt: later);
        expect(mergeResults(first, better).completedAt, later);
      });

      test('takes the new result when there is none', () {
        final r = testResult('a');
        expect(mergeResults(null, r), r);
      });
    });

    group('spendCoins', () {
      test('deducts and saves', () async {
        final (repo, prefs) = await create();
        await repo.addCoins(150, CoinSource.levelComplete);
        final progress = await repo.spendCoins(100, 'hint');
        expect(progress!.coins, 50);
        expect(await PrefsProgressRepository(prefs).load(), progress);
      });

      test('returns null when too poor', () async {
        final (repo, _) = await create();
        await repo.addCoins(40, CoinSource.replay);
        expect(await repo.spendCoins(100, 'hint'), isNull);
        expect((await repo.load()).coins, 40);
      });
    });

    group('purchase', () {
      test('spends and grants in one write', () async {
        final (repo, prefs) = await create();
        await repo.addCoins(500, CoinSource.levelComplete);
        final progress = await repo.purchase('hook_gold', 400);
        expect(progress!.coins, 100);
        expect(progress.ownedCosmetics, {'hook_gold'});
        expect(await PrefsProgressRepository(prefs).load(), progress);
      });

      test('returns null when too poor', () async {
        final (repo, _) = await create();
        await repo.addCoins(10, CoinSource.replay);
        expect(await repo.purchase('hook_gold', 400), isNull);
        expect((await repo.load()).coins, 10);
      });

      test('returns null when already owned', () async {
        final (repo, _) = await create();
        await repo.addCoins(1000, CoinSource.replay);
        await repo.purchase('hook_gold', 400);
        expect(await repo.purchase('hook_gold', 400), isNull);
        expect((await repo.load()).coins, 600);
      });
    });

    test('remembers which mechanics were explained', () async {
      final (repo, prefs) = await create();
      await repo.markMechanicsSeen({'lever'});
      await repo.markMechanicsSeen({'gate', 'lever'});
      final saved = await PrefsProgressRepository(prefs).load();
      expect(saved.seenMechanics, {'lever', 'gate'});
    });

    test('saves the loadout', () async {
      final (repo, prefs) = await create();
      await repo.saveLoadout(const CosmeticLoadout(hook: 'gold'));
      final saved = await PrefsProgressRepository(prefs).load();
      expect(saved.loadout.hook, 'gold');
    });
  });
}
