import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/app/app.dart';
import 'package:hook_it/app/app_bloc_observer.dart';
import 'package:hook_it/app/app_scope.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:hook_it/data/services/device_feedback.dart';
import 'package:hook_it/data/services/device_memory_service.dart';
import 'package:hook_it/game/game_controller.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/game3d/scene_support.dart';
import 'package:hook_it/levels/asset_level_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SceneSupport.initialize();
  final prefs = await SharedPreferences.getInstance();
  Bloc.observer = const AppBlocObserver();
  final levels = AssetLevelRepository();

  final feedback = DeviceFeedback();
  unawaited(feedback.load());

  // Ads and analytics stay noop until WP G adds the real services
  // (kAdsEnabled / kAnalyticsEnabled).
  runApp(
    AppScope(
      progressRepository: PrefsProgressRepository(prefs),
      settingsRepository: PrefsSettingsRepository(prefs),
      levelRepository: levels,
      // Read once, without blocking the first frame (DeviceRam).
      deviceMemory: DeviceInfoMemoryService(),
      feedback: feedback,
      controllerFactory: (presentation) => GameController.factory(
        levels: levels,
        presentation: presentation,
        guided: true,
        feedback: feedback,
        // Loading a level has loaded the manifest.
        themeOf: (level) => resolveWorldTheme(
          levelId: level.id,
          worldId: level.worldId,
          manifest: levels.loadedManifest,
        ),
      ),
      child: const HookItApp(),
    ),
  );
}
