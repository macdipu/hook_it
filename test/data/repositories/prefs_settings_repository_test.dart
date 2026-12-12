import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<PrefsSettingsRepository> create([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return PrefsSettingsRepository(await SharedPreferences.getInstance());
  }

  group('PrefsSettingsRepository', () {
    test('loads defaults when nothing is saved', () async {
      expect(await (await create()).load(), const Settings());
    });

    test('round-trips settings', () async {
      final repo = await create();
      const settings = Settings(leftHanded: true, sfxVolume: 0.5);
      await repo.save(settings);
      expect(await repo.load(), settings);
    });

    test('falls back to defaults on corrupted data', () async {
      final repo = await create({PrefsSettingsRepository.storageKey: '[]'});
      expect(await repo.load(), const Settings());
    });
  });
}
