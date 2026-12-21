import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app/helpers/fixtures.dart';
import '../../../app/helpers/mocks.dart';

void main() {
  late MockLevelRepository levels;
  late MockGameController controller;
  late StreamController<GameEvent> events;
  late MockProgressCubit progress;
  late MockWalletCubit wallet;
  late MockAnalyticsService analytics;
  late MockAdsService ads;
  late List<LevelDefinition> created;
  late List<MockPresentableController> controllers;
  final now = DateTime.utc(2026, 12, 12);

  setUpAll(() {
    registerFallbackValue(testResult('x'));
    registerFallbackValue(CoinReward.none);
  });

  setUp(() {
    levels = MockLevelRepository();
    controller = MockGameController();
    events = StreamController<GameEvent>.broadcast();
    progress = MockProgressCubit();
    wallet = MockWalletCubit();
    analytics = MockAnalyticsService();
    ads = MockAdsService();
    created = [];
    controllers = [];

    when(() => levels.load('w1_001')).thenAnswer((_) async => testLevel());
    when(() => controller.events).thenAnswer((_) => events.stream);
    when(controller.reset).thenAnswer((_) async {});
    when(controller.showHint).thenAnswer((_) async {});
    when(controller.autoplay).thenAnswer((_) async {});
    when(controller.dispose).thenAnswer((_) => events.close());
    when(() => progress.state).thenReturn(const ProgressState());
    when(() => progress.recordResult(any())).thenAnswer((_) async {});
    when(() => wallet.earnReward(any())).thenAnswer((_) async {});
    when(() => analytics.log(any(), any())).thenAnswer((_) async {});
  });

  GameplayBloc build() => GameplayBloc(
    levels: levels,
    controllerFactory: (level) {
      created.add(level);
      return controller;
    },
    progress: progress,
    wallet: wallet,
    analytics: analytics,
    ads: ads,
    now: () => now,
  );

  const playing = GameplayState(
    status: GameplayStatus.playing,
    levelId: 'w1_001',
    levelName: 'First Hook',
    maxMoves: 3,
    gearsTotal: 2,
  );

  /// Starts the bloc and lets the level load.
  Future<void> start(GameplayBloc bloc) async {
    bloc.add(const GameplayStarted('w1_001'));
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> send(GameEvent event) async {
    events.add(event);
    await Future<void>.delayed(Duration.zero);
  }

  group('GameplayBloc', () {
    test('starts loading', () {
      final bloc = build();
      expect(bloc.state, const GameplayState());
      expect(bloc.controller, isNull);
      unawaited(bloc.close());
    });

    blocTest<GameplayBloc, GameplayState>(
      'GameplayStarted loads the level and creates the controller',
      build: build,
      act: start,
      expect: () => [const GameplayState(levelId: 'w1_001'), playing],
      verify: (bloc) {
        expect(created.single.id, 'w1_001');
        expect(bloc.controller, controller);
        verify(
          () => analytics.log(AnalyticsEvents.levelStart, {
            'level_id': 'w1_001',
            'attempt_no': 1,
            'is_replay': false,
          }),
        ).called(1);
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'GameplayStarted reports a load failure as error',
      setUp: () =>
          when(() => levels.load('w1_001')).thenThrow(StateError('missing')),
      build: build,
      act: start,
      expect: () => [
        const GameplayState(levelId: 'w1_001'),
        isA<GameplayState>()
            .having((s) => s.status, 'status', GameplayStatus.error)
            .having((s) => s.error, 'error', contains('missing')),
      ],
      errors: () => [isA<StateError>()],
    );

    blocTest<GameplayBloc, GameplayState>(
      'a throwing controller factory becomes the error status',
      build: () => GameplayBloc(
        levels: levels,
        controllerFactory: (_) => throw UnimplementedError(),
        progress: progress,
        wallet: wallet,
        analytics: analytics,
        ads: ads,
      ),
      act: start,
      skip: 1,
      expect: () => [
        isA<GameplayState>().having(
          (s) => s.status,
          'status',
          GameplayStatus.error,
        ),
      ],
      errors: () => [isA<UnimplementedError>()],
    );

    group('GameEventReceived', () {
      blocTest<GameplayBloc, GameplayState>(
        'MoveMade, GearCollected and RopeChanged update the HUD fields',
        build: build,
        act: (bloc) async {
          await start(bloc);
          await send(const MoveMade(1));
          await send(const GearCollected(1, 2));
          await send(const RopeChanged(RopePhase.tethered));
          await send(const AimChanged(0.5));
        },
        skip: 2,
        expect: () => [
          playing.copyWith(moves: 1),
          playing.copyWith(moves: 1, gears: 1),
          playing.copyWith(moves: 1, gears: 1, rope: RopePhase.tethered),
        ],
      );

      blocTest<GameplayBloc, GameplayState>(
        'LevelWon computes stars, records the result and pays coins',
        build: build,
        act: (bloc) async {
          await start(bloc);
          await send(const LevelWon(moves: 4, gears: 2, tick: 300));
        },
        skip: 2,
        expect: () => [
          playing.copyWith(
            status: GameplayStatus.won,
            moves: 4,
            gears: 2,
            result: LevelResult(
              levelId: 'w1_001',
              stars: 2,
              bestMoves: 4,
              allGears: true,
              completedAt: now,
            ),
            reward: const CoinReward(completion: 50, newStars: 40),
          ),
        ],
        verify: (_) {
          verify(() => progress.recordResult(any())).called(1);
          verify(
            () => wallet.earnReward(
              const CoinReward(completion: 50, newStars: 40),
            ),
          ).called(1);
          verify(() => analytics.log(AnalyticsEvents.levelComplete, any()))
              .called(1);
        },
      );

      blocTest<GameplayBloc, GameplayState>(
        'LevelWon on a replay keeps the previous stars for the sheet',
        setUp: () => when(() => progress.state).thenReturn(
          ProgressState(results: {'w1_001': testResult('w1_001', stars: 1)}),
        ),
        build: build,
        act: (bloc) async {
          await start(bloc);
          await send(const LevelWon(moves: 2, gears: 2, tick: 300));
          await send(const LevelWon(moves: 2, gears: 2, tick: 301));
        },
        skip: 2,
        expect: () => [
          isA<GameplayState>()
              .having((s) => s.result?.stars, 'stars', 3)
              .having((s) => s.previousStars, 'previousStars', 1)
              .having(
                (s) => s.reward,
                'reward',
                const CoinReward(replay: 5, newStars: 40, perfectBonus: 30),
              ),
        ],
        verify: (_) => verify(() => progress.recordResult(any())).called(1),
      );

      blocTest<GameplayBloc, GameplayState>(
        'LevelFailed sets failed; LevelReset starts a new attempt',
        build: build,
        act: (bloc) async {
          await start(bloc);
          await send(const MoveMade(2));
          await send(const LevelFailed(FailReason.outOfBounds, 'crate'));
          await send(const LevelReset());
        },
        skip: 3,
        expect: () => [
          playing.copyWith(moves: 2, status: GameplayStatus.failed),
          playing.copyWith(attempt: 2),
        ],
        verify: (_) {
          verify(
            () => analytics.log(AnalyticsEvents.levelFail, {
              'level_id': 'w1_001',
              'reason': 'out_of_bounds',
            }),
          ).called(1);
          verify(
            () => analytics.log(
              AnalyticsEvents.levelReset,
              any(that: containsPair('reason', 'auto_fail')),
            ),
          ).called(1);
        },
      );
    });

    group('reel', () {
      blocTest<GameplayBloc, GameplayState>(
        'ReelPressed reels only with an attached rope; release always stops',
        build: build,
        act: (bloc) async {
          await start(bloc);
          bloc.add(const ReelPressed());
          await Future<void>.delayed(Duration.zero);
          await send(const RopeChanged(RopePhase.anchored));
          bloc
            ..add(const ReelPressed())
            ..add(const ReelReleased());
        },
        verify: (_) {
          verify(() => controller.reel(on: true)).called(1);
          verify(() => controller.reel(on: false)).called(1);
        },
      );
    });

    blocTest<GameplayBloc, GameplayState>(
      'ResetPressed resets the controller; its LevelReset counts as manual',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const ResetPressed());
        await Future<void>.delayed(Duration.zero);
        await send(const LevelReset());
      },
      skip: 2,
      expect: () => [playing.copyWith(attempt: 2)],
      verify: (_) {
        verify(controller.reset).called(1);
        verify(
          () => analytics.log(
            AnalyticsEvents.levelReset,
            any(that: containsPair('reason', 'manual')),
          ),
        ).called(1);
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'ResetPressed while paused resumes first',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const PauseToggled());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ResetPressed());
      },
      skip: 2,
      expect: () => [playing.copyWith(status: GameplayStatus.paused), playing],
      verify: (_) {
        verify(controller.resume).called(1);
        verify(controller.reset).called(1);
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'AutoplayPressed asks the controller to play the solution; its '
      'LevelReset starts a new attempt',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const AutoplayPressed());
        await Future<void>.delayed(Duration.zero);
        await send(const LevelReset());
      },
      skip: 2,
      expect: () => [playing.copyWith(attempt: 2)],
      verify: (_) {
        verify(controller.autoplay).called(1);
        verifyNever(controller.reset);
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'an auto-played win shows the result but saves nothing',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const AutoplayPressed());
        await Future<void>.delayed(Duration.zero);
        await send(const LevelReset());
        await send(const LevelWon(moves: 2, gears: 2, tick: 300));
      },
      verify: (bloc) {
        expect(bloc.state.status, GameplayStatus.won);
        expect(bloc.state.reward, CoinReward.none);
        verifyNever(() => progress.recordResult(any()));
        verifyNever(() => wallet.earnReward(any()));
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'after a manual reset an auto-played level saves wins again',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const AutoplayPressed());
        await Future<void>.delayed(Duration.zero);
        await send(const LevelReset());
        bloc.add(const ResetPressed());
        await Future<void>.delayed(Duration.zero);
        await send(const LevelReset());
        await send(const LevelWon(moves: 2, gears: 2, tick: 300));
      },
      verify: (_) => verify(() => progress.recordResult(any())).called(1),
    );

    blocTest<GameplayBloc, GameplayState>(
      'ResetPressed before loading does nothing',
      build: build,
      act: (bloc) => bloc.add(const ResetPressed()),
      expect: () => <GameplayState>[],
    );

    blocTest<GameplayBloc, GameplayState>(
      'HintPressed shows a hint and counts it',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const HintPressed());
      },
      skip: 2,
      expect: () => [playing.copyWith(hintsUsed: 1)],
      verify: (_) {
        verify(controller.showHint).called(1);
        verify(
          () => analytics.log(AnalyticsEvents.hintUsed, {
            'level_id': 'w1_001',
            'hint_index': 1,
            'source': 'free',
          }),
        ).called(1);
      },
    );

    group('paid hints', () {
      /// Starts the bloc and uses the free hint.
      Future<void> startWithFreeHintUsed(GameplayBloc bloc) async {
        await start(bloc);
        bloc.add(const HintPressed());
        await Future<void>.delayed(Duration.zero);
      }

      void verifyHintLogged(int index, String source) => verify(
        () => analytics.log(AnalyticsEvents.hintUsed, {
          'level_id': 'w1_001',
          'hint_index': index,
          'source': source,
        }),
      ).called(1);

      blocTest<GameplayBloc, GameplayState>(
        'the second hint spends coins when the balance allows',
        setUp: () =>
            when(() => wallet.spendCoins(kHintCoinPrice, kHintSpendReason))
                .thenAnswer((_) async => true),
        build: build,
        act: (bloc) async {
          await startWithFreeHintUsed(bloc);
          bloc.add(const HintPressed());
        },
        skip: 3,
        expect: () => [playing.copyWith(hintsUsed: 2)],
        verify: (_) {
          verify(controller.showHint).called(2);
          verify(() => wallet.spendCoins(kHintCoinPrice, kHintSpendReason))
              .called(1);
          verifyHintLogged(1, 'free');
          verifyHintLogged(2, 'coins');
        },
      );

      blocTest<GameplayBloc, GameplayState>(
        'the free hint never spends coins',
        build: build,
        act: (bloc) async {
          await start(bloc);
          bloc.add(const HintPressed());
        },
        verify: (_) => verifyNever(() => wallet.spendCoins(any(), any())),
      );

      blocTest<GameplayBloc, GameplayState>(
        'too few coins asks for an ad instead of showing a hint',
        setUp: () =>
            when(() => wallet.spendCoins(any(), any()))
                .thenAnswer((_) async => false),
        build: build,
        act: (bloc) async {
          await startWithFreeHintUsed(bloc);
          bloc.add(const HintPressed());
          await Future<void>.delayed(Duration.zero);
          // A second press while the prompt is open is ignored.
          bloc.add(const HintPressed());
        },
        skip: 3,
        expect: () => [
          playing.copyWith(hintsUsed: 1, hintPrompt: HintPrompt.needCoinsOrAd),
        ],
        verify: (_) {
          verify(controller.showHint).called(1);
          verify(() => wallet.spendCoins(any(), any())).called(1);
        },
      );

      blocTest<GameplayBloc, GameplayState>(
        'a watched rewarded ad pays for the hint',
        setUp: () {
          when(() => wallet.spendCoins(any(), any()))
              .thenAnswer((_) async => false);
          when(() => ads.showRewarded(kHintAdPlacement))
              .thenAnswer((_) async => AdResult.rewarded);
        },
        build: build,
        act: (bloc) async {
          await startWithFreeHintUsed(bloc);
          bloc.add(const HintPressed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const HintAdRequested());
        },
        skip: 4,
        expect: () => [
          playing.copyWith(hintsUsed: 1),
          playing.copyWith(hintsUsed: 2),
        ],
        verify: (_) {
          verify(controller.showHint).called(2);
          verify(() => ads.showRewarded(kHintAdPlacement)).called(1);
          verifyHintLogged(2, 'ad');
        },
      );

      blocTest<GameplayBloc, GameplayState>(
        'an ad that is not shown gives no hint and says so',
        setUp: () {
          when(() => wallet.spendCoins(any(), any()))
              .thenAnswer((_) async => false);
          when(() => ads.showRewarded(any()))
              .thenAnswer((_) async => AdResult.notShown);
        },
        build: build,
        act: (bloc) async {
          await startWithFreeHintUsed(bloc);
          bloc.add(const HintPressed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const HintAdRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const HintPromptDismissed());
        },
        skip: 4,
        expect: () => [
          playing.copyWith(hintsUsed: 1, hintPrompt: HintPrompt.adUnavailable),
          playing.copyWith(hintsUsed: 1),
        ],
        verify: (_) => verify(controller.showHint).called(1),
      );

      blocTest<GameplayBloc, GameplayState>(
        'cancelling the prompt closes it without a hint or an ad',
        setUp: () =>
            when(() => wallet.spendCoins(any(), any()))
                .thenAnswer((_) async => false),
        build: build,
        act: (bloc) async {
          await startWithFreeHintUsed(bloc);
          bloc.add(const HintPressed());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const HintPromptDismissed());
        },
        skip: 4,
        expect: () => [playing.copyWith(hintsUsed: 1)],
        verify: (_) {
          verify(controller.showHint).called(1);
          verifyNever(() => ads.showRewarded(any()));
        },
      );

      blocTest<GameplayBloc, GameplayState>(
        'HintAdRequested without a prompt does nothing',
        build: build,
        act: (bloc) async {
          await start(bloc);
          bloc.add(const HintAdRequested());
        },
        skip: 2,
        expect: () => <GameplayState>[],
        verify: (_) => verifyNever(() => ads.showRewarded(any())),
      );
    });

    group('PresentationChanged', () {
      const presentation = GamePresentation(
        artTier: ArtTier.low,
        reduceMotion: true,
      );

      blocTest<GameplayBloc, GameplayState>(
        'is applied to a controller that accepts it',
        build: () => GameplayBloc(
          levels: levels,
          controllerFactory: (_) {
            final presentable = MockPresentableController();
            when(() => presentable.events).thenAnswer((_) => events.stream);
            when(presentable.dispose).thenAnswer((_) => events.close());
            controllers.add(presentable);
            return presentable;
          },
          progress: progress,
          wallet: wallet,
          analytics: analytics,
          ads: ads,
        ),
        act: (bloc) async {
          await start(bloc);
          bloc.add(const PresentationChanged(presentation));
        },
        skip: 2,
        expect: () => <GameplayState>[],
        verify: (_) =>
            verify(() => controllers.single.applyPresentation(presentation))
                .called(1),
      );

      blocTest<GameplayBloc, GameplayState>(
        'is ignored by other controllers and before loading',
        build: build,
        act: (bloc) async {
          bloc.add(const PresentationChanged(presentation));
          await start(bloc);
          bloc.add(const PresentationChanged(presentation));
        },
        skip: 2,
        expect: () => <GameplayState>[],
      );
    });

    blocTest<GameplayBloc, GameplayState>(
      'PauseToggled pauses and resumes the controller',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const PauseToggled());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PauseToggled());
      },
      skip: 2,
      expect: () => [playing.copyWith(status: GameplayStatus.paused), playing],
      verify: (_) {
        verify(controller.pause).called(1);
        verify(controller.resume).called(1);
      },
    );

    blocTest<GameplayBloc, GameplayState>(
      'PauseToggled is ignored after a win',
      build: build,
      act: (bloc) async {
        await start(bloc);
        await send(const LevelWon(moves: 1, gears: 2, tick: 10));
        bloc.add(const PauseToggled());
      },
      skip: 3,
      expect: () => <GameplayState>[],
      verify: (_) => verifyNever(controller.pause),
    );

    test('close cancels the subscription and disposes', () async {
      final bloc = build();
      await start(bloc);
      expect(events.hasListener, isTrue);
      await bloc.close();
      verify(controller.dispose).called(1);
      expect(events.hasListener, isFalse);
    });
  });
}
