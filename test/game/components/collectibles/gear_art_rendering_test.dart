import 'dart:math' as math;
import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  GearComponent gear() =>
      GearComponent(const GearDef(id: 'g1', position: Vec2(6, 7)));

  testWithGame<ArtTestGame>(
    'spins the cog sprite cosmetically, never the body',
    () => ArtTestGame(atlas: sceneAtlas(image, [GearComponent.frameName])),
    (game) async {
      final g = gear();
      await game.world.ensureAdd(g);
      expect(g.art, isNotNull);
      g.update(0.5);
      expect(g.spin, closeTo(0.5 * kGearSpinRadPerSecond, 1e-12));
      for (var i = 0; i < 20; i++) {
        g.update(1);
      }
      expect(g.spin, inInclusiveRange(0, 2 * math.pi));
      renderOnce(game);
      expect(g.body.position, Vector2(6, 7));
      expect(g.body.angle, 0);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'without an atlas the placeholder circle is drawn',
    ArtTestGame.new,
    (game) async {
      final g = gear();
      await game.world.ensureAdd(g);
      expect(g.artResolved, isTrue);
      expect(g.art, isNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );
}
