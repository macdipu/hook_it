import 'package:bloc/bloc.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/app/app.dart';
import 'package:hook_it/app/app_bloc_observer.dart';
import 'package:hook_it/app/app_scope.dart';
import 'package:hook_it/app/placeholders/placeholder_game_controller_factory.dart';
import 'package:hook_it/app/placeholders/placeholder_level_repository.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final prefs = await SharedPreferences.getInstance();
  Bloc.observer = const AppBlocObserver();

  // Ads and analytics stay noop until WP G adds the real services
  // (kAdsEnabled / kAnalyticsEnabled).
  runApp(
    AppScope(
      progressRepository: PrefsProgressRepository(prefs),
      settingsRepository: PrefsSettingsRepository(prefs),
      // PLACEHOLDER: swap for WP B's AssetLevelRepository.
      levelRepository: const PlaceholderLevelRepository(),
      // PLACEHOLDER: swap for WP F's HookItGameController factory.
      controllerFactory: placeholderGameControllerFactory,
      child: const HookItApp(),
    ),
  );
}
