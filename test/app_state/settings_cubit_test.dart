import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:mocktail/mocktail.dart';

import '../app/helpers/mocks.dart';

void main() {
  late MockSettingsRepository repo;

  setUpAll(() => registerFallbackValue(const Settings()));

  setUp(() {
    repo = MockSettingsRepository();
    when(() => repo.save(any())).thenAnswer((_) async {});
  });

  SettingsState ready(Settings s) =>
      SettingsState(status: SettingsStatus.ready, settings: s);

  group('SettingsCubit', () {
    blocTest<SettingsCubit, SettingsState>(
      'load emits the saved settings',
      setUp: () =>
          when(repo.load)
              .thenAnswer((_) async => const Settings(haptics: false)),
      build: () => SettingsCubit(repo),
      act: (c) => c.load(),
      expect: () => [ready(const Settings(haptics: false))],
    );

    const base = Settings(sfxVolume: 0.5);
    final cases = <String, (Future<void> Function(SettingsCubit), Settings)>{
      'setSfxVolume clamps to 1': (
        (c) => c.setSfxVolume(2),
        base.copyWith(sfxVolume: 1),
      ),
      'setMusicVolume': (
        (c) => c.setMusicVolume(0.3),
        base.copyWith(musicVolume: 0.3),
      ),
      'setHaptics': (
        (c) => c.setHaptics(enabled: false),
        base.copyWith(haptics: false),
      ),
      'setReduceMotion': (
        (c) => c.setReduceMotion(enabled: true),
        base.copyWith(reduceMotion: true),
      ),
      'setLeftHanded': (
        (c) => c.setLeftHanded(enabled: true),
        base.copyWith(leftHanded: true),
      ),
      'setGraphicsQuality': (
        (c) => c.setGraphicsQuality(GraphicsQuality.low),
        base.copyWith(graphicsQuality: GraphicsQuality.low),
      ),
      'setLanguage': (
        (c) => c.setLanguage('en'),
        base.copyWith(languageCode: 'en'),
      ),
    };
    for (final MapEntry(key: name, value: (act, expected)) in cases.entries) {
      blocTest<SettingsCubit, SettingsState>(
        '$name updates and saves',
        build: () => SettingsCubit(repo),
        seed: () => ready(base),
        act: act,
        expect: () => [ready(expected)],
        verify: (_) => verify(() => repo.save(expected)).called(1),
      );
    }
  });
}
