import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/app.dart';
import 'package:hook_it/app/app_scope.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/view/gameplay_screen.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/levels/asset_level_repository.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// No game in these tests: gameplay shows its error view.
HookItGameController _noGame(LevelDefinition level) =>
    throw UnimplementedError('No game in this test.');

/// Pumps the real app with the real router, starting at [location].
Future<GoRouter> _pumpAt(WidgetTester tester, String location) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = createRouter(initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    AppScope(
      progressRepository: PrefsProgressRepository(prefs),
      settingsRepository: PrefsSettingsRepository(prefs),
      levelRepository: AssetLevelRepository(),
      controllerFactory: (_) => _noGame,
      child: HookItApp(router: router),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

/// Presses the Android back button; returns whether the app handled it
/// (`false` means the app would close).
Future<bool> _systemBack(WidgetTester tester) async {
  final handled = await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  return handled;
}

void main() {
  group('Next', () {
    testWidgets('going from one level to the next twice builds a new '
        'gameplay bloc each time', (tester) async {
      final router = await _pumpAt(tester, Routes.play('w1_001'));
      String levelShown() => tester
          .element(find.byType(GameplayScreen))
          .read<GameplayBloc>()
          .state
          .levelId;
      expect(levelShown(), 'w1_001');

      router.go(Routes.play('w1_002'));
      await tester.pumpAndSettle();
      expect(levelShown(), 'w1_002');

      router.go(Routes.play('w1_003'));
      await tester.pumpAndSettle();
      expect(levelShown(), 'w1_003');
    });
  });

  group('back stack', () {
    testWidgets('a deep link to gameplay has Home beneath it', (tester) async {
      final router = await _pumpAt(tester, Routes.play('w1_001'));
      final matches = router.routerDelegate.currentConfiguration.matches;
      expect(
        [for (final m in matches) m.matchedLocation],
        [Routes.home, Routes.play('w1_001')],
      );
    });

    testWidgets('system back from gameplay opens its level select, then '
        'Worlds, then Home, then exits', (tester) async {
      final router = await _pumpAt(tester, Routes.play('w1_001'));

      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.world('w1'));
      expect(find.byKey(const Key('level_w1_001')), findsOneWidget);

      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.worlds);

      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.home);
      expect(find.byKey(const Key('home_title')), findsOneWidget);

      expect(await _systemBack(tester), isFalse);
    });

    testWidgets('"Levels" on Level complete opens the world level select; '
        'back goes Worlds then Home', (tester) async {
      final router = await _pumpAt(tester, Routes.complete('w1_001'));

      await tester.tap(find.text('Levels'));
      await tester.pumpAndSettle();
      expect(_location(router), Routes.world('w1'));

      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.worlds);

      expect(await _systemBack(tester), isTrue);
      expect(find.byKey(const Key('home_title')), findsOneWidget);
    });

    testWidgets('Home > Worlds > Level select > gameplay, back returns to '
        'the level select', (tester) async {
      final router = await _pumpAt(tester, Routes.home);
      await tester.tap(find.byKey(const Key('home_play')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('world_w1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('level_w1_001')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('gameplay_error')), findsOneWidget);

      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.world('w1'));
      expect(await _systemBack(tester), isTrue);
      expect(await _systemBack(tester), isTrue);
      expect(_location(router), Routes.home);
    });
  });
}
