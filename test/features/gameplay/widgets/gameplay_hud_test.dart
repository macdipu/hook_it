import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/widgets/gameplay_hud.dart';
import 'package:hook_it/features/gameplay/widgets/reel_button.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app/helpers/mocks.dart';
import '../../../app/helpers/pump_app.dart';

void main() {
  late MockGameplayBloc bloc;

  setUpAll(() => registerFallbackValue(const ReelPressed()));

  setUp(() => bloc = MockGameplayBloc());

  const playing = GameplayState(
    status: GameplayStatus.playing,
    levelId: 'w1_007',
    levelName: 'Gatekeeper',
    maxMoves: 3,
    gearsTotal: 2,
  );

  Future<void> pumpHud(
    WidgetTester tester,
    GameplayState state, {
    bool leftHanded = false,
    double textScale = 1,
  }) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpRoutedApp(
      BlocProvider<GameplayBloc>.value(
        value: bloc,
        child: const Scaffold(body: GameplayHud()),
      ),
      settings: mockSettings(
        SettingsState(settings: Settings(leftHanded: leftHanded)),
      ),
      textScale: textScale,
    );
  }

  Color? movesColor(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('hud_moves'))).style?.color;

  group('GameplayHud', () {
    testWidgets('shows title, gears and moves', (tester) async {
      await pumpHud(tester, playing.copyWith(moves: 2, gears: 1));
      expect(find.text('Gatekeeper'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('Moves: 2'), findsOneWidget);
    });

    testWidgets('hides gears when the level has none', (tester) async {
      await pumpHud(tester, playing.copyWith(gearsTotal: 0));
      expect(find.byKey(const Key('hud_gears')), findsNothing);
    });

    testWidgets('moves are gold up to maxMoves, grey after', (tester) async {
      await pumpHud(tester, playing.copyWith(moves: 3));
      expect(movesColor(tester), HookItColors.gold);

      await pumpHud(tester, playing.copyWith(moves: 4));
      expect(movesColor(tester), HookItColors.spent);
    });

    testWidgets('reel is disabled while the rope is idle', (tester) async {
      await pumpHud(tester, playing);
      final reel = find.byKey(const Key('hud_reel'));
      expect(tester.widget<ReelButton>(reel).enabled, isFalse);
      await tester.tap(reel);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('holding reel sends pressed then released', (tester) async {
      await pumpHud(tester, playing.copyWith(rope: RopePhase.tethered));
      final reel = find.byKey(const Key('hud_reel'));
      expect(tester.widget<ReelButton>(reel).enabled, isTrue);

      final gesture = await tester.startGesture(tester.getCenter(reel));
      verify(() => bloc.add(any(that: isA<ReelPressed>()))).called(1);
      await gesture.up();
      verify(() => bloc.add(any(that: isA<ReelReleased>()))).called(1);
    });

    testWidgets('buttons send pause, hint and reset', (tester) async {
      await pumpHud(tester, playing);
      await tester.tap(find.byKey(const Key('hud_pause')));
      await tester.tap(find.byKey(const Key('hud_hint')));
      await tester.tap(find.byKey(const Key('hud_reset')));
      verify(() => bloc.add(any(that: isA<PauseToggled>()))).called(1);
      verify(() => bloc.add(any(that: isA<HintPressed>()))).called(1);
      verify(() => bloc.add(any(that: isA<ResetPressed>()))).called(1);
    });

    testWidgets('the hint tooltip shows the price once the free hint is used', (
      tester,
    ) async {
      String? tooltip() => tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('hud_hint')),
              matching: find.byType(IconButton),
            ),
          )
          .tooltip;
      await pumpHud(tester, playing);
      expect(tooltip(), 'Hint');
      await pumpHud(tester, playing.copyWith(hintsUsed: 1));
      expect(tooltip(), 'Hint (100 coins)');
    });

    testWidgets('left-hand mode moves the reel button to the left', (
      tester,
    ) async {
      double reelX() => tester.getCenter(find.byKey(const Key('hud_reel'))).dx;
      double hintX() => tester.getCenter(find.byKey(const Key('hud_hint'))).dx;

      await pumpHud(tester, playing);
      expect(reelX(), greaterThan(hintX()));

      await pumpHud(tester, playing, leftHanded: true);
      expect(reelX(), lessThan(hintX()));
    });

    testWidgets('buttons are at least 48 dp', (tester) async {
      await pumpHud(tester, playing);
      for (final key in ['hud_pause', 'hud_hint', 'hud_reset', 'hud_reel']) {
        final size = tester.getSize(find.byKey(Key(key)));
        expect(size.width, greaterThanOrEqualTo(48), reason: key);
        expect(size.height, greaterThanOrEqualTo(48), reason: key);
      }
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      await pumpHud(
        tester,
        playing.copyWith(levelName: 'A very long level name indeed'),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
