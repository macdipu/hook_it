import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/features/settings/view/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../app/helpers/mocks.dart';
import '../../app/helpers/pump_app.dart';

void main() {
  late MockSettingsCubit cubit;

  setUp(() {
    cubit = mockSettings(const SettingsState(status: SettingsStatus.ready));
    when(() => cubit.setHaptics(enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
    when(() => cubit.setReduceMotion(enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
    when(() => cubit.setLeftHanded(enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
    when(() => cubit.setSfxVolume(any())).thenAnswer((_) async {});
    when(() => cubit.setMusicVolume(any())).thenAnswer((_) async {});
  });

  group('SettingsScreen', () {
    testWidgets('shows current values', (tester) async {
      await tester.pumpRoutedApp(const SettingsScreen(), settings: cubit);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('settings_haptics')))
            .value,
        isTrue,
      );
      expect(
        tester.widget<Slider>(find.byKey(const Key('settings_music'))).value,
        const Settings().musicVolume,
      );
      await tester.scrollUntilVisible(
        find.text('English'),
        100,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('toggles call the cubit', (tester) async {
      await tester.pumpRoutedApp(const SettingsScreen(), settings: cubit);
      await tester.tap(find.byKey(const Key('settings_haptics')));
      await tester.tap(find.byKey(const Key('settings_reduce_motion')));
      await tester.tap(find.byKey(const Key('settings_left_handed')));
      verify(() => cubit.setHaptics(enabled: false)).called(1);
      verify(() => cubit.setReduceMotion(enabled: true)).called(1);
      verify(() => cubit.setLeftHanded(enabled: true)).called(1);
    });

    testWidgets('sliders call the cubit', (tester) async {
      await tester.pumpRoutedApp(const SettingsScreen(), settings: cubit);
      await tester.tap(find.byKey(const Key('settings_sfx')));
      await tester.tap(find.byKey(const Key('settings_music')));
      verify(() => cubit.setSfxVolume(any())).called(1);
      verify(() => cubit.setMusicVolume(any())).called(1);
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      await tester.pumpRoutedApp(
        const SettingsScreen(),
        settings: cubit,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
