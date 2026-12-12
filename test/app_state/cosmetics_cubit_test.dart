import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:mocktail/mocktail.dart';

import '../app/helpers/mocks.dart';

void main() {
  late MockProgressRepository repo;
  late MockWalletCubit wallet;

  setUpAll(() => registerFallbackValue(const CosmeticLoadout()));

  setUp(() {
    repo = MockProgressRepository();
    wallet = MockWalletCubit();
    when(() => repo.saveLoadout(any())).thenAnswer(
      (i) async =>
          PlayerProgress(loadout: i.positionalArguments[0] as CosmeticLoadout),
    );
  });

  CosmeticsCubit build() => CosmeticsCubit(repository: repo, wallet: wallet);
  const ready = CosmeticsState(status: CosmeticsStatus.ready);

  group('CosmeticsCubit', () {
    blocTest<CosmeticsCubit, CosmeticsState>(
      'load emits owned items and loadout',
      setUp: () => when(repo.load).thenAnswer(
        (_) async => const PlayerProgress(
          ownedCosmetics: {'gold'},
          loadout: CosmeticLoadout(hook: 'gold'),
        ),
      ),
      build: build,
      act: (c) => c.load(),
      expect: () => [
        const CosmeticsState(
          status: CosmeticsStatus.ready,
          owned: {'gold'},
          loadout: CosmeticLoadout(hook: 'gold'),
        ),
      ],
    );

    blocTest<CosmeticsCubit, CosmeticsState>(
      'purchase adds the item when the wallet pays',
      setUp: () =>
          when(() => wallet.spend('gold', 400)).thenAnswer((_) async => true),
      build: build,
      seed: () => ready,
      act: (c) async => expect(await c.purchase('gold', 400), isTrue),
      expect: () => [
        ready.copyWith(owned: {'gold'}),
      ],
    );

    blocTest<CosmeticsCubit, CosmeticsState>(
      'purchase fails when the wallet refuses',
      setUp: () =>
          when(() => wallet.spend('gold', 400)).thenAnswer((_) async => false),
      build: build,
      seed: () => ready,
      act: (c) async => expect(await c.purchase('gold', 400), isFalse),
      expect: () => <CosmeticsState>[],
    );

    blocTest<CosmeticsCubit, CosmeticsState>(
      'equip sets every slot for owned items and saves',
      build: build,
      seed: () => ready.copyWith(owned: {'x'}),
      act: (c) async {
        for (final slot in CosmeticSlot.values) {
          expect(await c.equip(slot, 'x'), isTrue);
        }
      },
      skip: CosmeticSlot.values.length - 1,
      expect: () => [
        ready.copyWith(
          owned: {'x'},
          loadout: const CosmeticLoadout(
            hook: 'x',
            rope: 'x',
            launcher: 'x',
            outfit: 'x',
            deliveryEffect: 'x',
          ),
        ),
      ],
      verify: (_) => verify(() => repo.saveLoadout(any())).called(5),
    );

    blocTest<CosmeticsCubit, CosmeticsState>(
      'equip refuses unowned items but allows the default',
      build: build,
      seed: () => ready.copyWith(loadout: const CosmeticLoadout(hook: 'x')),
      act: (c) async {
        expect(await c.equip(CosmeticSlot.rope, 'gold'), isFalse);
        expect(await c.equip(CosmeticSlot.hook, kDefaultCosmeticId), isTrue);
      },
      expect: () => [ready],
    );
  });
}
