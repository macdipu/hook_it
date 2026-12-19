import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';

import '../../render/art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  for (final withArt in [true, false]) {
    testWithGame<ArtTestGame>(
      'draws the glow behind the anchor without moving it (art: $withArt)',
      () => ArtTestGame(
        atlas: withArt ? sceneAtlas(image, [AnchorComponent.frameName]) : null,
      ),
      (game) async {
        final a = AnchorComponent(id: 'a1', position: Vector2(4, 5));
        await game.world.ensureAdd(a);
        // Outside a HookItGame level nothing lights it.
        game.update(1 / 60);
        expect(a.lit, isFalse);
        expect(a.glow.level, 0);
        a.glow.update(0.5, lit: true);
        expect(a.glow.brightness(), greaterThan(0));
        renderOnce(game);
        expect(a.body.position, Vector2(4, 5));
        // The game's own update fades it out again.
        for (var i = 0; i < 120; i++) {
          game.update(1 / 60);
        }
        expect(a.glow.level, 0);
        game.world.destroyPhysics();
      },
    );
  }
}
