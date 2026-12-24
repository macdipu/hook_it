import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app_state/app_cubit.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:hook_it/data/repositories/settings_repository.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';
import 'package:hook_it/data/services/device_memory_service.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:hook_it/features/gameplay/models/game_presentation_mapping.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the repositories, services and app-wide cubits
/// (docs/15-project-setup.md §6) to [child].
class AppScope extends StatelessWidget {
  /// Creates the scope.
  const AppScope({
    required this.progressRepository,
    required this.settingsRepository,
    required this.levelRepository,
    required this.controllerFactory,
    required this.child,
    this.analytics = const NoopAnalyticsService(),
    this.ads = const NoopAdsService(),
    this.deviceMemory = const UnknownDeviceMemoryService(),
    this.feedback = const SilentFeedback(),
    super.key,
  });

  /// Saved progress, coins and cosmetics.
  final ProgressRepository progressRepository;

  /// Saved settings.
  final SettingsRepository settingsRepository;

  /// Levels and the manifest.
  final LevelRepository levelRepository;

  /// Builds the factory that creates a game controller per gameplay route.
  ///
  /// It gets a function that reads the player's current
  /// [GamePresentation] (settings and equipped cosmetics), to capture in the
  /// factory closure.
  final GameControllerFactoryBuilder controllerFactory;

  /// Analytics sink.
  final AnalyticsService analytics;

  /// Ads.
  final AdsService ads;

  /// Reads the device RAM once, when the scope is first built; provided
  /// as a cached [DeviceRam] that picks the atlas tier on auto.
  final DeviceMemoryService deviceMemory;

  /// Sounds, music and vibration.
  final FeedbackDevice feedback;

  /// Usually `HookItApp`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProgressRepository>.value(value: progressRepository),
        RepositoryProvider<SettingsRepository>.value(value: settingsRepository),
        RepositoryProvider<LevelRepository>.value(value: levelRepository),
        RepositoryProvider<AnalyticsService>.value(value: analytics),
        RepositoryProvider<AdsService>.value(value: ads),
        RepositoryProvider<FeedbackDevice>.value(value: feedback),
        RepositoryProvider<DeviceRam>(
          create: (_) => DeviceRam(deviceMemory),
          lazy: false,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                _started(AppCubit(progressRepository), (c) => c.boot()),
          ),
          BlocProvider(
            create: (_) =>
                _started(SettingsCubit(settingsRepository), (c) => c.load()),
          ),
          BlocProvider(
            create: (_) => _started(
              ProgressCubit(
                progress: progressRepository,
                levels: levelRepository,
              ),
              (c) => c.load(),
            ),
          ),
          BlocProvider(
            create: (_) =>
                _started(WalletCubit(progressRepository), (c) => c.load()),
          ),
          BlocProvider(
            create: (c) => _started(
              CosmeticsCubit(
                repository: progressRepository,
                wallet: c.read<WalletCubit>(),
              ),
              (c) => c.load(),
            ),
          ),
        ],
        child: RepositoryProvider<HookItGameControllerFactory>(
          create: (c) {
            final settings = c.read<SettingsCubit>();
            final cosmetics = c.read<CosmeticsCubit>();
            final ram = c.read<DeviceRam>();
            return controllerFactory(
              () => gamePresentationFrom(
                settings: settings.state.settings,
                loadout: cosmetics.state.loadout,
                deviceRamMb: ram.mb,
              ),
            );
          },
          child: child,
        ),
      ),
    );
  }
}

/// Starts [cubit]'s initial load without awaiting it and returns [cubit].
T _started<T>(T cubit, Future<void> Function(T) start) {
  unawaited(start(cubit));
  return cubit;
}

/// Builds a [HookItGameControllerFactory] whose controllers read the
/// player's visual choices from [presentation] when they are created.
typedef GameControllerFactoryBuilder = HookItGameControllerFactory Function(
  GamePresentation Function() presentation,
);
