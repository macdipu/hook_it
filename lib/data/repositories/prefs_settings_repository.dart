import 'dart:convert';

import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [SettingsRepository] storing one JSON blob in [SharedPreferences]
/// (ADR-0010). Corrupted data falls back to the default [Settings].
class PrefsSettingsRepository implements SettingsRepository {
  /// Creates the repository over `prefs`.
  PrefsSettingsRepository(this._prefs);

  /// The key holding the settings blob.
  static const storageKey = 'settings.v1';

  final SharedPreferences _prefs;

  @override
  Future<Settings> load() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const Settings();
    try {
      return Settings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return const Settings();
    }
  }

  @override
  Future<void> save(Settings settings) async {
    await _prefs.setString(storageKey, jsonEncode(settings.toJson()));
  }
}
