import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/features/debug/view/sandbox_screen.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/view/gameplay_screen.dart';
import 'package:hook_it/features/home/view/home_screen.dart';
import 'package:hook_it/features/level_complete/view/level_complete_screen.dart';
import 'package:hook_it/features/level_select/view/level_select_screen.dart';
import 'package:hook_it/features/settings/view/settings_screen.dart';
import 'package:hook_it/features/world_map/view/world_map_screen.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Route paths (docs/03-low-level-design.md §4.2).
abstract final class Routes {
  /// Home.
  static const home = '/';

  /// World map.
  static const worlds = '/worlds';

  /// Settings.
  static const settings = '/settings';

  /// Physics sandbox; only registered with `--dart-define=DEBUG_TOOLS=true`.
  static const sandbox = '/debug/sandbox';

  /// Level select for [worldId].
  static String world(String worldId) => '/worlds/$worldId';

  /// Gameplay for [levelId].
  static String play(String levelId) => '/play/$levelId';

  /// Level complete for [levelId].
  static String complete(String levelId) => '/play/$levelId/complete';
}

/// Creates the app router.
GoRouter createRouter({
  String initialLocation = Routes.home,
  bool debugTools = kDebugTools,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const _NotFoundScreen(),
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(debugTools: debugTools),
      ),
      GoRoute(
        path: Routes.worlds,
        builder: (context, state) => const WorldMapScreen(),
        routes: [
          GoRoute(
            path: ':worldId',
            builder: (context, state) =>
                LevelSelectScreen(worldId: state.pathParameters['worldId']!),
          ),
        ],
      ),
      GoRoute(
        path: '/play/:levelId',
        builder: (context, state) => BlocProvider(
          create: (c) => GameplayBloc(
            levels: c.read(),
            controllerFactory: c.read(),
            progress: c.read(),
            wallet: c.read(),
            analytics: c.read(),
            ads: c.read(),
          )..add(GameplayStarted(state.pathParameters['levelId']!)),
          child: const GameplayScreen(),
        ),
        routes: [
          GoRoute(
            path: 'complete',
            builder: (context, state) => LevelCompleteScreen(
              data: state.extra is LevelCompleteData
                  ? state.extra! as LevelCompleteData
                  : null,
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      if (debugTools)
        GoRoute(
          path: Routes.sandbox,
          builder: (context, state) => const SandboxScreen(),
        ),
    ],
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(l10n.notFound),
              FilledButton(
                onPressed: () => context.go(Routes.home),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
