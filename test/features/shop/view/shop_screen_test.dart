import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/features/shop/view/shop_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app/helpers/mocks.dart';
import '../../../app/helpers/pump_app.dart';

void main() {
  late RecordingFeedback feedback;
  setUpAll(() => registerFallbackValue(CosmeticSlot.hook));
  setUp(() => feedback = RecordingFeedback());

  Future<MockCosmeticsCubit> pump(
    WidgetTester tester, {
    int coins = 1000,
    CosmeticsState state = const CosmeticsState(),
    bool pays = true,
    double textScale = 1,
  }) async {
    final cubit = mockCosmetics(state);
    when(() => cubit.purchase(any(), any())).thenAnswer((_) async => pays);
    when(() => cubit.equip(any(), any())).thenAnswer((_) async => true);
    await tester.pumpRoutedApp(
      const ShopScreen(),
      cosmetics: cubit,
      wallet: mockWallet(WalletState(coins: coins)),
      feedback: feedback,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('buys after asking, then wears it', (tester) async {
    final cubit = await pump(tester);
    await tap(tester, 'shop_outfit_hat_party');
    verifyNever(() => cubit.purchase(any(), any()));
    await tap(tester, 'shop_buy_confirm');
    verify(() => cubit.purchase('hat_party', 800)).called(1);
    verify(() => cubit.equip(CosmeticSlot.outfit, 'hat_party')).called(1);
    expect(feedback.played, contains(Sfx.purchase));
  });

  testWidgets('cancel spends nothing', (tester) async {
    final cubit = await pump(tester);
    await tap(tester, 'shop_outfit_hat_party');
    await tap(tester, 'shop_buy_cancel');
    verifyNever(() => cubit.purchase(any(), any()));
  });

  testWidgets('says how many coins are missing', (tester) async {
    await pump(tester, coins: 750);
    await tap(tester, 'shop_outfit_hat_party');
    expect(find.byKey(const Key('shop_buy_confirm')), findsNothing);
    expect(find.textContaining('50 more coins'), findsOneWidget);
    expect(feedback.played, contains(Sfx.denied));
  });

  testWidgets('a refused purchase is not worn', (tester) async {
    final cubit = await pump(tester, pays: false);
    await tap(tester, 'shop_outfit_hat_party');
    await tap(tester, 'shop_buy_confirm');
    verifyNever(() => cubit.equip(any(), any()));
  });

  testWidgets('an owned item is worn at a tap; the worn one is marked', (
    tester,
  ) async {
    final cubit = await pump(
      tester,
      state: const CosmeticsState(
        owned: {'rope_bee', 'rope_candy'},
        loadout: CosmeticLoadout(rope: 'rope_candy'),
      ),
    );
    await tap(tester, 'shop_tab_rope');
    expect(find.text('In use'), findsOneWidget);
    await tap(tester, 'shop_rope_rope_candy');
    verifyNever(() => cubit.equip(any(), any()));
    await tap(tester, 'shop_rope_rope_bee');
    verify(() => cubit.equip(CosmeticSlot.rope, 'rope_bee')).called(1);
    verifyNever(() => cubit.purchase(any(), any()));
  });

  testWidgets('every shelf fits a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, textScale: 1.6);
    for (final slot in CosmeticSlot.values) {
      await tap(tester, 'shop_tab_${slot.name}');
    }
    await tap(tester, 'shop_tab_outfit');
    await tap(tester, 'shop_outfit_hat_party');
    expect(find.byKey(const Key('shop_buy')), findsOneWidget);
  });
}
