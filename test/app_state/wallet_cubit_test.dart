import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../app/helpers/mocks.dart';

void main() {
  late MockProgressRepository repo;
  var balance = 0;

  setUpAll(() => registerFallbackValue(CoinSource.replay));

  setUp(() {
    repo = MockProgressRepository();
    balance = 100;
    when(() => repo.addCoins(any(), any())).thenAnswer((i) async {
      balance += i.positionalArguments[0] as int;
      return PlayerProgress(coins: balance);
    });
  });

  group('WalletCubit', () {
    blocTest<WalletCubit, WalletState>(
      'load emits the balance',
      setUp: () =>
          when(repo.load)
              .thenAnswer((_) async => const PlayerProgress(coins: 42)),
      build: () => WalletCubit(repo),
      act: (c) => c.load(),
      expect: () => [const WalletState(status: WalletStatus.ready, coins: 42)],
    );

    blocTest<WalletCubit, WalletState>(
      'earn adds coins; zero is ignored',
      build: () => WalletCubit(repo),
      act: (c) async {
        await c.earn(0, CoinSource.replay);
        await c.earn(5, CoinSource.replay);
      },
      expect: () => [const WalletState(coins: 105)],
      verify: (_) =>
          verify(() => repo.addCoins(5, CoinSource.replay)).called(1),
    );

    blocTest<WalletCubit, WalletState>(
      'earnReward adds each part with its source',
      build: () => WalletCubit(repo),
      act: (c) => c.earnReward(
        const CoinReward(completion: 50, newStars: 40, perfectBonus: 30),
      ),
      expect: () => [
        const WalletState(coins: 150),
        const WalletState(coins: 190),
        const WalletState(coins: 220),
      ],
      verify: (_) {
        verify(() => repo.addCoins(50, CoinSource.levelComplete)).called(1);
        verify(() => repo.addCoins(40, CoinSource.newStar)).called(1);
        verify(() => repo.addCoins(30, CoinSource.perfectBonus)).called(1);
        verifyNever(() => repo.addCoins(any(), CoinSource.replay));
      },
    );

    blocTest<WalletCubit, WalletState>(
      'spend returns true and emits the new balance',
      setUp: () =>
          when(() => repo.purchase('hook', 80))
              .thenAnswer((_) async => const PlayerProgress(coins: 20)),
      build: () => WalletCubit(repo),
      act: (c) async => expect(await c.spend('hook', 80), isTrue),
      expect: () => [const WalletState(coins: 20)],
    );

    blocTest<WalletCubit, WalletState>(
      'spend returns false when refused',
      setUp: () =>
          when(() => repo.purchase('hook', 80)).thenAnswer((_) async => null),
      build: () => WalletCubit(repo),
      act: (c) async => expect(await c.spend('hook', 80), isFalse),
      expect: () => <WalletState>[],
    );

    blocTest<WalletCubit, WalletState>(
      'spendCoins returns true and emits the new balance',
      setUp: () =>
          when(() => repo.spendCoins(100, 'hint'))
              .thenAnswer((_) async => const PlayerProgress(coins: 30)),
      build: () => WalletCubit(repo),
      act: (c) async => expect(await c.spendCoins(100, 'hint'), isTrue),
      expect: () => [const WalletState(coins: 30)],
    );

    blocTest<WalletCubit, WalletState>(
      'spendCoins returns false when the balance is too low',
      setUp: () =>
          when(() => repo.spendCoins(100, 'hint'))
              .thenAnswer((_) async => null),
      build: () => WalletCubit(repo),
      act: (c) async => expect(await c.spendCoins(100, 'hint'), isFalse),
      expect: () => <WalletState>[],
    );
  });
}
