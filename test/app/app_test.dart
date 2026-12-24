import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/app.dart';
import 'package:hook_it/app/app_scope.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/levels/asset_level_repository.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A factory that always fails, to check the gameplay error screen.
HookItGameController _failingControllerFactory(LevelDefinition level) =>
    throw UnimplementedError('No game in this test.');

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    AppScope(
      progressRepository: PrefsProgressRepository(prefs),
      settingsRepository: PrefsSettingsRepository(prefs),
      levelRepository: AssetLevelRepository(),
      controllerFactory: (_) => _failingControllerFactory,
      child: const HookItApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('boots to the Home screen', (tester) async {
    await _pumpApp(tester);
    expect(find.byKey(const Key('home_title')), findsOneWidget);
    // The letters and their dark outline.
    expect(find.text('Hook It'), findsNWidgets(2));
    expect(find.byKey(const Key('home_coins')), findsOneWidget);
  });

  testWidgets('Play opens the world map; the first world is open', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pumpAndSettle();
    expect(find.text('Worlds'), findsOneWidget);
    expect(find.text('Workshop'), findsOneWidget);
    expect(find.text('20 ★ to unlock'), findsOneWidget);
  });

  testWidgets('Settings opens from Home', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_left_handed')), findsOneWidget);
  });

  testWidgets('Shop opens from Home', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('home_shop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop_outfit_hat_party')), findsOneWidget);
  });

  testWidgets('a level without a controller shows a friendly error', (
    tester,
  ) async {
    await _pumpApp(tester);
    final context = tester.element(find.byKey(const Key('home_title')));
    unawaited(GoRouterHelper(context).push('/play/w1_001'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gameplay_error')), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level_w1_001')), findsOneWidget);
  });
}
