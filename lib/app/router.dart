import 'package:go_router/go_router.dart';
import 'package:hook_it/features/home/view/home_screen.dart';

/// Route paths (docs/03-low-level-design.md §4.2). Routes are added as the
/// screens are built; only Home exists in M0.
abstract final class Routes {
  static const home = '/';
}

GoRouter createRouter({String initialLocation = Routes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
}
