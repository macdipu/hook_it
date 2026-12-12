import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/world_map/view/world_map_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/helpers/fixtures.dart';
import '../../app/helpers/pump_app.dart';

void main() {
  ProgressState state({int stars = 0}) => ProgressState(
    status: ProgressStatus.ready,
    manifest: testManifest,
    results: {if (stars > 0) 'w1_001': testResult('w1_001', stars: stars)},
  );

  final worldRoute = GoRoute(
    path: '/worlds/:id',
    builder: (_, s) => Text('select ${s.pathParameters['id']}'),
  );

  group('WorldMapScreen', () {
    testWidgets('locks worlds below their star requirement', (tester) async {
      await tester.pumpRoutedApp(
        const WorldMapScreen(),
        progress: mockProgress(state(stars: 2)),
        routes: [worldRoute],
      );
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('2 levels'), findsOneWidget);
      expect(find.text('3 ★ to unlock'), findsOneWidget);
      expect(find.byIcon(Icons.lock), findsOneWidget);

      await tester.tap(find.text('Forest'));
      await tester.pumpAndSettle();
      expect(find.text('select w2'), findsNothing);

      await tester.tap(find.text('Workshop'));
      await tester.pumpAndSettle();
      expect(find.text('select w1'), findsOneWidget);
    });

    testWidgets('unlocks a world once enough stars are earned', (tester) async {
      await tester.pumpRoutedApp(
        const WorldMapScreen(),
        progress: mockProgress(state(stars: 3)),
      );
      expect(find.byIcon(Icons.lock), findsNothing);
      expect(find.byKey(const Key('total_stars')), findsOneWidget);
      expect(find.text('1 level'), findsOneWidget);
    });

    testWidgets('shows a spinner until the manifest loads', (tester) async {
      await tester.pumpRoutedApp(const WorldMapScreen());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      await tester.pumpRoutedApp(
        const WorldMapScreen(),
        progress: mockProgress(state()),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
