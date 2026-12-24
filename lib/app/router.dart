import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/features/debug/view/sandbox_screen.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/view/gameplay_screen.dart';
import 'package:hook_it/features/home/view/home_screen.dart';
import 'package:hook_it/features/level_complete/view/level_complete_screen.dart';
import 'package:hook_it/features/level_select/view/level_select_screen.dart';
import 'package:hook_it/features/settings/view/settings_screen.dart';
import 'package:hook_it/features/shop/view/shop_screen.dart';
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

  /// The shop.
  static const shop = '/shop';

  /// Physics sandbox; only registered with `--dart-define=DEBUG_TOOLS=true`.
  static const sandbox = '/debug/sandbox';

  /// Level select for [worldId].
  static String world(String worldId) => '/worlds/$worldId';

  /// Gameplay for [levelId].
  static String play(String levelId) => '/play/$levelId';

  /// Level complete for [levelId].
  static String complete(String levelId) => '/play/$levelId/complete';
}

/// Level-select navigation shared by gameplay and level complete.
extension LevelSelectNavigation on BuildContext {
  /// Goes to the level select of the world holding [levelId], or to the
  /// world map when the level is in no known world. The stack becomes
  /// Home > World map > Level select (docs/06-controls-and-ux.md §4).
  void goToLevelSelect(String? levelId) {
    final worldId = levelId == null
        ? null
        : read<ProgressCubit>().state.worldOfLevel(levelId)?.id;
    go(worldId == null ? Routes.worlds : Routes.world(worldId));
  }
}

/// Creates the app router.
GoRouter createRouter({
  String initialLocation = Routes.home,
  bool debugTools = kDebugTools,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const _NotFoundScreen(),
    // Every screen is a sub-route of Home, so `go` to any location (a deep
    // link, or "Levels" after a win) still builds Home beneath it and the
    // system back never leaves the app early.
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(debugTools: debugTools),
        routes: [
          GoRoute(
            path: 'worlds',
            builder: (context, state) => const WorldMapScreen(),
            routes: [
              GoRoute(
                path: ':worldId',
                builder: (context, state) => LevelSelectScreen(
                  worldId: state.pathParameters['worldId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'play/:levelId',
            // Keyed by level: "Next" goes from one play route to another,
            // and an unkeyed provider would keep the previous level's bloc.
            builder: (context, state) => BlocProvider(
              key: ValueKey(state.pathParameters['levelId']),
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
                  levelId: state.pathParameters['levelId'],
                  data: state.extra is LevelCompleteData
                      ? state.extra! as LevelCompleteData
                      : null,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'shop',
            builder: (context, state) => const ShopScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          if (debugTools)
            GoRoute(
              path: 'debug/sandbox',
              builder: (context, state) => const SandboxScreen(),
            ),
        ],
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
