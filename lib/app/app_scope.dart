import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app_state/app_cubit.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:hook_it/data/repositories/settings_repository.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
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
    super.key,
  });

  /// Saved progress, coins and cosmetics.
  final ProgressRepository progressRepository;

  /// Saved settings.
  final SettingsRepository settingsRepository;

  /// Levels and the manifest.
  final LevelRepository levelRepository;

  /// Creates a game controller per gameplay route.
  final HookItGameControllerFactory controllerFactory;

  /// Analytics sink.
  final AnalyticsService analytics;

  /// Ads.
  final AdsService ads;

  /// Usually `HookItApp`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProgressRepository>.value(value: progressRepository),
        RepositoryProvider<SettingsRepository>.value(value: settingsRepository),
        RepositoryProvider<LevelRepository>.value(value: levelRepository),
        RepositoryProvider<HookItGameControllerFactory>.value(
          value: controllerFactory,
        ),
        RepositoryProvider<AnalyticsService>.value(value: analytics),
        RepositoryProvider<AdsService>.value(value: ads),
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
        child: child,
      ),
    );
  }
}

/// Starts [cubit]'s initial load without awaiting it and returns [cubit].
T _started<T>(T cubit, Future<void> Function(T) start) {
  unawaited(start(cubit));
  return cubit;
}
