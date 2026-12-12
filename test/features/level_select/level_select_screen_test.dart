import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/level_select/view/level_select_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/helpers/fixtures.dart';
import '../../app/helpers/pump_app.dart';

void main() {
  final playRoute = GoRoute(
    path: '/play/:id',
    builder: (_, s) => Text('play ${s.pathParameters['id']}'),
  );

  int filledStars(WidgetTester tester, String levelId) => tester
      .widgetList<Icon>(
        find.descendant(
          of: find.byKey(Key('level_$levelId')),
          matching: find.byIcon(Icons.star_rounded),
        ),
      )
      .length;

  group('LevelSelectScreen', () {
    testWidgets('shows best stars and locks levels in order', (tester) async {
      await tester.pumpRoutedApp(
        const LevelSelectScreen(worldId: 'w1'),
        progress: mockProgress(
          const ProgressState(
            status: ProgressStatus.ready,
            manifest: testManifest,
          ),
        ),
        routes: [playRoute],
      );
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.byKey(const Key('level_locked')), findsOneWidget);

      await tester.tap(find.byKey(const Key('level_w1_002')));
      await tester.pumpAndSettle();
      expect(find.text('play w1_002'), findsNothing);

      await tester.tap(find.byKey(const Key('level_w1_001')));
      await tester.pumpAndSettle();
      expect(find.text('play w1_001'), findsOneWidget);
    });

    testWidgets('a completed level shows its stars and unlocks the next', (
      tester,
    ) async {
      await tester.pumpRoutedApp(
        const LevelSelectScreen(worldId: 'w1'),
        progress: mockProgress(
          ProgressState(
            status: ProgressStatus.ready,
            manifest: testManifest,
            results: {'w1_001': testResult('w1_001', stars: 2)},
          ),
        ),
      );
      expect(filledStars(tester, 'w1_001'), 2);
      expect(filledStars(tester, 'w1_002'), 0);
      expect(find.byKey(const Key('level_locked')), findsNothing);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('unknown world shows a message', (tester) async {
      await tester.pumpRoutedApp(
        const LevelSelectScreen(worldId: 'nope'),
        progress: mockProgress(
          const ProgressState(
            status: ProgressStatus.ready,
            manifest: testManifest,
          ),
        ),
      );
      expect(find.text('World not found.'), findsOneWidget);
    });
  });
}
