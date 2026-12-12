import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/interstitial_policy.dart';

import '../app/helpers/fixtures.dart';

void main() {
  group('calculateCoinReward', () {
    test('first completion with one star: 50 + 20', () {
      final r = calculateCoinReward(stars: 1, previous: null);
      expect(r, const CoinReward(completion: 50, newStars: 20));
      expect(r.total, 70);
    });

    test('first completion with three stars: 50 + 60 + 30', () {
      final r = calculateCoinReward(stars: 3, previous: null);
      expect(r.total, 140);
      expect(r.perfectBonus, 30);
    });

    test('replay with no new stars: 5', () {
      final r = calculateCoinReward(stars: 2, previous: testResult('a'));
      expect(r, const CoinReward(replay: 5));
    });

    test('replay reaching three stars: 5 + new stars + perfect', () {
      final r = calculateCoinReward(
        stars: 3,
        previous: testResult('a', stars: 1),
      );
      expect(r, const CoinReward(replay: 5, newStars: 40, perfectBonus: 30));
    });

    test('perfect bonus only the first time', () {
      final r = calculateCoinReward(stars: 3, previous: testResult('a'));
      expect(r.perfectBonus, 0);
    });
  });

  group('canShowInterstitial', () {
    bool check({
      int levels = 10,
      int since = 3,
      Duration? sinceLast = const Duration(minutes: 5),
      Duration session = const Duration(minutes: 10),
      bool failOrReset = false,
    }) => canShowInterstitial(
      levelsCompleted: levels,
      completionsSinceLast: since,
      sinceLast: sinceLast,
      sessionAge: session,
      afterFailOrReset: failOrReset,
    );

    test('allows when every rule passes', () => expect(check(), isTrue));
    test('allows the first one ever', () {
      expect(check(sinceLast: null), isTrue);
    });
    test('blocks before level 6', () => expect(check(levels: 5), isFalse));
    test('blocks within 3 completions', () {
      expect(check(since: 2), isFalse);
    });
    test('blocks within 4 minutes', () {
      expect(check(sinceLast: const Duration(minutes: 3)), isFalse);
    });
    test('blocks in the first 3 minutes of a session', () {
      expect(check(session: const Duration(minutes: 2)), isFalse);
    });
    test('blocks after a fail or reset', () {
      expect(check(failOrReset: true), isFalse);
    });
  });
}
