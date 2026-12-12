import 'package:hook_it/data/models/settings.dart';

/// Saved player settings (ADR-0010).
abstract interface class SettingsRepository {
  /// Loads settings; corrupted data falls back to the defaults.
  Future<Settings> load();

  /// Saves [settings].
  Future<void> save(Settings settings);
}
