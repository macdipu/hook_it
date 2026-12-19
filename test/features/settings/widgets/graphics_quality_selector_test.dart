import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/features/settings/view/settings_screen.dart';
import 'package:hook_it/features/settings/widgets/graphics_quality_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app/helpers/mocks.dart';
import '../../../app/helpers/pump_app.dart';

void main() {
  late MockSettingsCubit cubit;

  setUpAll(() => registerFallbackValue(GraphicsQuality.auto));

  setUp(() {
    cubit = mockSettings(
      const SettingsState(
        status: SettingsStatus.ready,
        settings: Settings(graphicsQuality: GraphicsQuality.standard),
      ),
    );
    when(() => cubit.setGraphicsQuality(any())).thenAnswer((_) async {});
  });

  Future<void> showScreen(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpRoutedApp(
      const SettingsScreen(),
      settings: cubit,
      textScale: textScale,
    );
    await tester.scrollUntilVisible(
      find.byKey(GraphicsQualitySelector.keyOf(GraphicsQuality.high)),
      100,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(
      find.byKey(GraphicsQualitySelector.keyOf(GraphicsQuality.high)),
    );
    await tester.pumpAndSettle();
  }

  group('GraphicsQualitySelector', () {
    testWidgets('shows every tier, the hint and the current tier', (
      tester,
    ) async {
      await showScreen(tester);
      expect(find.text('Graphics quality'), findsOneWidget);
      expect(find.text('Applies from the next level'), findsOneWidget);
      for (final label in ['Auto', 'Low', 'Standard', 'High']) {
        expect(find.text(label), findsOneWidget);
      }
      final group = tester.widget<RadioGroup<GraphicsQuality>>(
        find.byType(RadioGroup<GraphicsQuality>),
      );
      expect(group.groupValue, GraphicsQuality.standard);
    });

    testWidgets('picking a tier calls the cubit', (tester) async {
      await showScreen(tester);
      await tester.tap(
        find.byKey(GraphicsQualitySelector.keyOf(GraphicsQuality.high)),
      );
      await tester.pump();
      verify(() => cubit.setGraphicsQuality(GraphicsQuality.high)).called(1);
    });

    testWidgets('rows are at least 48 dp tall', (tester) async {
      await showScreen(tester);
      for (final quality in GraphicsQuality.values) {
        final finder = find.byKey(GraphicsQualitySelector.keyOf(quality));
        if (finder.evaluate().isEmpty) continue;
        expect(
          tester.getSize(finder).height,
          greaterThanOrEqualTo(kMinInteractiveDimension),
        );
      }
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      await showScreen(tester, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  });
}
