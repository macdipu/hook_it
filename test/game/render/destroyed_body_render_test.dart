import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/mechanisms/falling_platform_component.dart';
import 'package:hook_it/game/hook_it_game.dart';

import '../level_fixtures.dart';
import 'art_test_game.dart';

/// w2_007 drops both rotten planks out of the level; a platform's body is
/// destroyed in the tick it leaves, and drawing it before the component is
/// removed used to crash in native Box2D (b2Body_GetPosition).
void main() {
  FlameTester(
    () => HookItGame(level: loadLevelFile('assets/levels/w2/w2_007.json')),
  ).testGameWidget(
    'a falling platform that leaves the level is never drawn after its body '
    'is destroyed',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
    },
    verify: (game, tester) async {
      var gone = 0;
      for (var i = 0; i < 600; i++) {
        game.update(1 / 60);
        renderOnce(game);
        gone = game.world.children
            .whereType<FallingPlatformComponent>()
            .where((p) => p.isGone)
            .length;
        if (gone > 0) break;
      }
      expect(gone, greaterThan(0), reason: 'a plank should leave the level');
      renderOnce(game);
      await tester.runAsync(game.destroy);
    },
  );
}
