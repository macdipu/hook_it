import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';

List<String> _paths(GoRouter router) => [
  for (final route in router.configuration.routes.whereType<GoRoute>())
    route.path,
];

void main() {
  group('createRouter', () {
    test('registers the sandbox only with debug tools', () {
      final release = createRouter();
      final debug = createRouter(debugTools: true);
      addTearDown(release.dispose);
      addTearDown(debug.dispose);

      expect(_paths(release), isNot(contains(Routes.sandbox)));
      expect(_paths(debug), contains(Routes.sandbox));
    });
  });
}
