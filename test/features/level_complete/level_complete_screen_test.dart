import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/features/level_complete/view/level_complete_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/helpers/fixtures.dart';
import '../../app/helpers/pump_app.dart';

void main() {
  LevelCompleteData data({
    int stars = 3,
    int moves = 2,
    bool allGears = true,
    CoinReward reward = const CoinReward(
      completion: 50,
      newStars: 60,
      perfectBonus: 30,
    ),
    String? next = 'w1_002',
  }) => LevelCompleteData(
    result: testResult(
      'w1_001',
      stars: stars,
      bestMoves: moves,
      allGears: allGears,
    ),
    reward: reward,
    maxMoves: 3,
    gearsTotal: 2,
    nextLevelId: next,
  );

  /// Pumps a launcher that pushes the screen and records what it pops.
  Future<List<Object?>> pumpScreen(
    WidgetTester tester,
    LevelCompleteData? value, {
    double textScale = 1,
  }) async {
    final popped = <Object?>[];
    await tester.pumpRoutedApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              popped.add(await context.push<LevelCompleteAction>('/complete')),
          child: const Text('open'),
        ),
      ),
      routes: [
        GoRoute(
          path: '/complete',
          builder: (_, _) => LevelCompleteScreen(data: value),
        ),
      ],
      textScale: textScale,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return popped;
  }

  group('LevelCompleteScreen', () {
    testWidgets('perfect run: three stars, breakdown, no misses', (
      tester,
    ) async {
      await pumpScreen(tester, data());
      expect(find.text('Level complete!'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      expect(find.byKey(const Key('complete_missed_gears')), findsNothing);
      expect(find.byKey(const Key('complete_missed_moves')), findsNothing);
      expect(find.text('Completion'), findsOneWidget);
      expect(find.text('New stars'), findsOneWidget);
      expect(find.text('Perfect bonus'), findsOneWidget);
      expect(find.text('+140'), findsOneWidget);
    });

    testWidgets('explains missed stars', (tester) async {
      await pumpScreen(
        tester,
        data(
          stars: 1,
          moves: 5,
          allGears: false,
          reward: const CoinReward(replay: 5),
        ),
      );
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(find.text('Collect all gears'), findsOneWidget);
      expect(find.text('Finish in 3 moves'), findsOneWidget);
      expect(find.text('Replay'), findsOneWidget);
      expect(find.text('Completion'), findsNothing);
    });

    for (final (key, action) in [
      ('complete_next', LevelCompleteAction.next),
      ('complete_retry', LevelCompleteAction.retry),
      ('complete_levels', LevelCompleteAction.levels),
    ]) {
      testWidgets('$key pops with $action', (tester) async {
        final popped = await pumpScreen(tester, data());
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        expect(popped, [action]);
      });
    }

    testWidgets('hides Next after the last level', (tester) async {
      await pumpScreen(tester, data(next: null));
      expect(find.byKey(const Key('complete_next')), findsNothing);
    });

    testWidgets('handles a missing result', (tester) async {
      await pumpScreen(tester, null);
      expect(find.text('This result is no longer available.'), findsOneWidget);
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      await pumpScreen(tester, data(), textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  });
}
