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

    test('registers the app screens (docs/03 §4.2)', () {
      final router = createRouter();
      addTearDown(router.dispose);
      expect(
        _paths(router),
        containsAll([Routes.home, Routes.worlds, Routes.settings]),
      );
      for (final path in [
        Routes.world('w1'),
        Routes.play('w1_001'),
        Routes.complete('w1_001'),
      ]) {
        final match = router.configuration.findMatch(Uri.parse(path));
        expect(match.isError, isFalse, reason: path);
        expect(match.uri.path, path);
      }
    });
  });

  test('Routes build paths', () {
    expect(Routes.world('w2'), '/worlds/w2');
    expect(Routes.play('w1_007'), '/play/w1_007');
    expect(Routes.complete('w1_007'), '/play/w1_007/complete');
  });
}
