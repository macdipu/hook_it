import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

/// Mock cubit factories with a fixed state.
MockProgressCubit mockProgress(ProgressState state) {
  final cubit = MockProgressCubit();
  when(() => cubit.state).thenReturn(state);
  return cubit;
}

MockSettingsCubit mockSettings(SettingsState state) {
  final cubit = MockSettingsCubit();
  when(() => cubit.state).thenReturn(state);
  return cubit;
}

MockCosmeticsCubit mockCosmetics(CosmeticsState state) {
  final cubit = MockCosmeticsCubit();
  when(() => cubit.state).thenReturn(state);
  return cubit;
}

MockWalletCubit mockWallet(WalletState state) {
  final cubit = MockWalletCubit();
  when(() => cubit.state).thenReturn(state);
  return cubit;
}

extension PumpApp on WidgetTester {
  /// Pumps [child] as the `/test` route of a localised app, with app
  /// cubits (empty mock states by default), a [deviceRam] (unknown RAM by
  /// default) and extra stub [routes].
  Future<GoRouter> pumpRoutedApp(
    Widget child, {
    ProgressCubit? progress,
    SettingsCubit? settings,
    WalletCubit? wallet,
    CosmeticsCubit? cosmetics,
    DeviceRam? deviceRam,
    FeedbackDevice? feedback,
    List<RouteBase> routes = const [],
    double textScale = 1,
  }) async {
    final router = GoRouter(
      initialLocation: '/test',
      routes: [
        GoRoute(path: '/test', builder: (_, _) => child),
        ...routes,
      ],
    );
    addTearDown(router.dispose);
    await pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<DeviceRam>.value(
            value: deviceRam ?? DeviceRam.known(null),
          ),
          RepositoryProvider<FeedbackDevice>.value(
            value: feedback ?? const SilentFeedback(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ProgressCubit>.value(
              value: progress ?? mockProgress(const ProgressState()),
            ),
            BlocProvider<SettingsCubit>.value(
              value: settings ?? mockSettings(const SettingsState()),
            ),
            BlocProvider<CosmeticsCubit>.value(
              value: cosmetics ?? mockCosmetics(const CosmeticsState()),
            ),
            BlocProvider<WalletCubit>.value(
              value: wallet ?? mockWallet(const WalletState()),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            routerConfig: router,
          ),
        ),
      ),
    );
    await pump();
    return router;
  }
}
