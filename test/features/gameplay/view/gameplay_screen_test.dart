import 'package:bloc_test/bloc_test.dart';
import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/constants/feedback_constants.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/view/gameplay_screen.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app/helpers/fixtures.dart';
import '../../../app/helpers/mocks.dart';
import '../../../app/helpers/pump_app.dart';

void main() {
  late MockGameplayBloc bloc;

  setUpAll(() => registerFallbackValue(const ResetPressed()));

  setUp(() {
    bloc = MockGameplayBloc();
    when(() => bloc.controller).thenReturn(null);
  });

  const playing = GameplayState(
    status: GameplayStatus.playing,
    levelId: 'w1_001',
    levelName: 'First Hook',
    maxMoves: 3,
  );

  Future<void> pump(
    WidgetTester tester,
    GameplayState state, {
    List<RouteBase> routes = const [],
    SettingsCubit? settings,
    WalletCubit? wallet,
  }) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpRoutedApp(
      BlocProvider<GameplayBloc>.value(
        value: bloc,
        child: const GameplayScreen(),
      ),
      progress: mockProgress(
        const ProgressState(
          status: ProgressStatus.ready,
          manifest: testManifest,
        ),
      ),
      routes: routes,
      settings: settings,
      wallet: wallet,
    );
  }

  group('GameplayScreen', () {
    testWidgets('shows a spinner while loading', (tester) async {
      await pump(tester, const GameplayState());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a friendly error', (tester) async {
      await pump(tester, const GameplayState(status: GameplayStatus.error));
      expect(find.byKey(const Key('gameplay_error')), findsOneWidget);
    });

    testWidgets('shows the HUD while playing', (tester) async {
      await pump(tester, playing);
      expect(find.byKey(const Key('hud_moves')), findsOneWidget);
    });

    testWidgets('shows the pause menu when paused', (tester) async {
      await pump(tester, playing.copyWith(status: GameplayStatus.paused));
      expect(find.byKey(const Key('pause_menu')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pause_resume')));
      verify(() => bloc.add(any(that: isA<PauseToggled>()))).called(1);
    });

    testWidgets('shows a banner when an attempt fails', (tester) async {
      await pump(tester, playing.copyWith(status: GameplayStatus.failed));
      expect(find.byKey(const Key('gameplay_failed')), findsOneWidget);
    });

    testWidgets('a win opens Level Complete; Retry resets', (tester) async {
      LevelCompleteData? shown;
      whenListen(
        bloc,
        Stream.value(
          playing.copyWith(
            status: GameplayStatus.won,
            result: testResult('w1_001'),
            reward: const CoinReward(completion: 50),
          ),
        ),
        initialState: playing,
      );
      await pump(
        tester,
        playing,
        routes: [
          GoRoute(
            path: '/play/:id/complete',
            builder: (context, state) {
              shown = state.extra! as LevelCompleteData;
              return TextButton(
                onPressed: () => context.pop(LevelCompleteAction.retry),
                child: const Text('retry'),
              );
            },
          ),
        ],
      );
      when(() => bloc.state)
          .thenReturn(playing.copyWith(status: GameplayStatus.won));
      // The delivery is seen first.
      await tester.pump(const Duration(milliseconds: 500));
      expect(shown, isNull);
      await tester.pump(kWinCelebration);
      await tester.pumpAndSettle();
      expect(shown?.nextLevelId, 'w1_002');
      expect(shown?.reward.total, 50);

      await tester.tap(find.text('retry'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(any(that: isA<ResetPressed>()))).called(1);
    });

    testWidgets("a win then Levels opens the level's world level select", (
      tester,
    ) async {
      whenListen(
        bloc,
        Stream.value(
          playing.copyWith(
            status: GameplayStatus.won,
            result: testResult('w1_001'),
          ),
        ),
        initialState: playing,
      );
      await pump(
        tester,
        playing,
        routes: [
          GoRoute(
            path: '/play/:id/complete',
            builder: (context, state) => TextButton(
              onPressed: () => context.pop(LevelCompleteAction.levels),
              child: const Text('levels'),
            ),
          ),
          GoRoute(
            path: '/worlds/:worldId',
            builder: (context, state) =>
                Text('select ${state.pathParameters['worldId']}'),
          ),
        ],
      );
      when(() => bloc.state)
          .thenReturn(playing.copyWith(status: GameplayStatus.won));
      await tester.pump(kWinCelebration);
      await tester.pumpAndSettle();
      await tester.tap(find.text('levels'));
      await tester.pumpAndSettle();
      expect(find.text('select w1'), findsOneWidget);
    });

    testWidgets('a reset during the celebration skips Level Complete', (
      tester,
    ) async {
      whenListen(
        bloc,
        Stream.value(
          playing.copyWith(
            status: GameplayStatus.won,
            result: testResult('w1_001'),
          ),
        ),
        initialState: playing,
      );
      // No complete route: pushing it would throw.
      await pump(tester, playing);
      when(() => bloc.state).thenReturn(playing);
      await tester.pump(kWinCelebration);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GameplayScreen), findsOneWidget);
    });

    testWidgets('system back opens the level select', (tester) async {
      await pump(
        tester,
        playing,
        routes: [
          GoRoute(
            path: '/worlds/:worldId',
            builder: (context, state) =>
                Text('select ${state.pathParameters['worldId']}'),
          ),
        ],
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('select w1'), findsOneWidget);
    });

    group('hint prompt', () {
      testWidgets('offers an ad when coins are short; Watch ad asks for it', (
        tester,
      ) async {
        whenListen(
          bloc,
          Stream.value(playing.copyWith(hintPrompt: HintPrompt.needCoinsOrAd)),
          initialState: playing,
        );
        await pump(
          tester,
          playing,
          wallet: mockWallet(const WalletState(coins: 40)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('hint_prompt')), findsOneWidget);
        expect(find.textContaining('100 coins'), findsOneWidget);
        expect(find.textContaining('you have 40'), findsOneWidget);

        await tester.tap(find.byKey(const Key('hint_prompt_ad')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('hint_prompt')), findsNothing);
        verify(() => bloc.add(any(that: isA<HintAdRequested>()))).called(1);
      });

      testWidgets('Cancel dismisses the prompt', (tester) async {
        whenListen(
          bloc,
          Stream.value(playing.copyWith(hintPrompt: HintPrompt.needCoinsOrAd)),
          initialState: playing,
        );
        await pump(tester, playing);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('hint_prompt_cancel')));
        await tester.pumpAndSettle();
        verify(() => bloc.add(any(that: isA<HintPromptDismissed>()))).called(1);
        verifyNever(() => bloc.add(any(that: isA<HintAdRequested>())));
      });

      testWidgets('an unavailable ad shows a message and dismisses', (
        tester,
      ) async {
        whenListen(
          bloc,
          Stream.value(playing.copyWith(hintPrompt: HintPrompt.adUnavailable)),
          initialState: playing,
        );
        await pump(tester, playing);
        await tester.pump();
        expect(find.byKey(const Key('hint_ad_unavailable')), findsOneWidget);
        verify(() => bloc.add(any(that: isA<HintPromptDismissed>()))).called(1);
      });
    });

    testWidgets('a settings change is sent to the game as a presentation', (
      tester,
    ) async {
      final settings = MockSettingsCubit();
      const changed = SettingsState(
        settings: Settings(
          reduceMotion: true,
          graphicsQuality: GraphicsQuality.low,
        ),
      );
      whenListen(
        settings,
        Stream.value(changed),
        initialState: const SettingsState(),
      );
      await pump(tester, playing, settings: settings);
      await tester.pump();
      verify(
        () => bloc.add(
          any(
            that: isA<PresentationChanged>().having(
              (e) => e.presentation,
              'presentation',
              const GamePresentation(artTier: ArtTier.low, reduceMotion: true),
            ),
          ),
        ),
      ).called(1);
    });

    testWidgets('preloads the common atlas before mounting the game', (
      tester,
    ) async {
      final game = _AtlasGame();
      final controller = MockGameController();
      when(() => controller.game).thenReturn(game);
      when(() => controller.level).thenReturn(testLevel());
      when(() => bloc.controller).thenReturn(controller);

      await pump(tester, playing);
      expect(game.atlasLoaded, isNull);
      expect(find.byType(GameWidget<Game>), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Asset reads and image decoding need real async time.
      for (var i = 0; i < 50 && game.atlasLoaded == null; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(game.atlasLoaded, isNotNull);
      expect(game.atlasPending, isFalse);
      await tester.pump();
      expect(find.byType(GameWidget<Game>), findsOneWidget);
    });
  });
}

class _AtlasGame extends FlameGame with HasCommonAtlas;
