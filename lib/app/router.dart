import 'package:go_router/go_router.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/features/debug/view/sandbox_screen.dart';
import 'package:hook_it/features/home/view/home_screen.dart';

/// Route paths (docs/03-low-level-design.md §4.2). Routes are added as the
/// screens are built.
abstract final class Routes {
  static const home = '/';

  /// Physics sandbox; only registered with `--dart-define=DEBUG_TOOLS=true`.
  static const sandbox = '/debug/sandbox';
}

GoRouter createRouter({
  String initialLocation = Routes.home,
  bool debugTools = kDebugTools,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(debugTools: debugTools),
      ),
      if (debugTools)
        GoRoute(
          path: Routes.sandbox,
          builder: (context, state) => const SandboxScreen(),
        ),
    ],
  );
}
