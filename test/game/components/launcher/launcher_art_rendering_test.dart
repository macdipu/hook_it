import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/render/launcher_art.dart';

import '../../render/art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  LauncherComponent launcher() =>
      LauncherComponent(id: 'L1', position: Vector2(2, 3));

  testWithGame<ArtTestGame>(
    'draws the base and turret from the atlas without moving the body',
    () => ArtTestGame(
      atlas: sceneAtlas(image, [
        LauncherArt.baseFrame,
        LauncherArt.turretFrame,
      ]),
    ),
    (game) async {
      final l = launcher();
      await game.world.ensureAdd(l);
      expect(l.artResolved, isTrue);
      expect(l.art, isNotNull);
      expect(l.art!.base.worldSize.x, closeTo(200 / 128, 1e-12));
      for (final a in [-1.0, 0.5, 2.8]) {
        l.aimAngle = a;
        renderOnce(game);
      }
      expect(l.body.position, Vector2(2, 3));
      expect(l.body.angle, 0);
      expect(l.body.shapes, isEmpty);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'falls back to the placeholder when a frame is missing',
    () => ArtTestGame(atlas: sceneAtlas(image, [LauncherArt.baseFrame])),
    (game) async {
      final l = launcher();
      await game.world.ensureAdd(l);
      expect(l.artResolved, isTrue);
      expect(l.art, isNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'waits for a pending atlas',
    () => ArtTestGame(atlasPending: true),
    (game) async {
      final l = launcher();
      await game.world.ensureAdd(l);
      expect(l.artResolved, isFalse);
      renderOnce(game);
      game
        ..atlas = sceneAtlas(image, [
          LauncherArt.baseFrame,
          LauncherArt.turretFrame,
        ])
        ..atlasPending = false
        ..update(1 / 60);
      expect(l.art, isNotNull);
      game.world.destroyPhysics();
    },
  );
}
