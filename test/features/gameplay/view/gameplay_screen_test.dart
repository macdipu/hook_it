import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/view/gameplay_screen.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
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
      await tester.pumpAndSettle();
      expect(shown?.nextLevelId, 'w1_002');
      expect(shown?.reward.total, 50);

      await tester.tap(find.text('retry'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(any(that: isA<ResetPressed>()))).called(1);
    });
  });
}
