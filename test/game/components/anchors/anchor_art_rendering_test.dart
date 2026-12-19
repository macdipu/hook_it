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

  testWithGame<ArtTestGame>(
    'draws the ring sprite without moving the body',
    () => ArtTestGame(atlas: sceneAtlas(image, [AnchorComponent.frameName])),
    (game) async {
      final a = AnchorComponent(id: 'a1', position: Vector2(3, 4));
      await game.world.ensureAdd(a);
      expect(a.art, isNotNull);
      expect(a.art!.frame, same(game.atlas!.frame(AnchorComponent.frameName)));
      renderOnce(game);
      expect(a.body.position, Vector2(3, 4));
      expect(a.body.shapes.single.isSensor, isTrue);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'without the frame the placeholder circle is drawn',
    () => ArtTestGame(atlas: sceneAtlas(image, ['other'])),
    (game) async {
      final a = AnchorComponent(id: 'a1', position: Vector2(3, 4));
      await game.world.ensureAdd(a);
      expect(a.artResolved, isTrue);
      expect(a.art, isNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );
}
