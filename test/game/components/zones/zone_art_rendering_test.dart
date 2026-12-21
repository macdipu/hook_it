import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/zones/zone_component.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

List<ZoneComponent> _zones() => [
  ZoneComponent(
    const WaterZoneDef(
      id: 'water',
      position: Vec2(4.5, 16.3),
      size: Vec2(3, 1.8),
    ),
  ),
  ZoneComponent(
    const WindZoneDef(
      id: 'wind',
      position: Vec2(8.5, 7),
      size: Vec2(2, 5),
      direction: -90,
      strength: 6,
    ),
  ),
  ZoneComponent(
    const LowGravityZoneDef(
      id: 'low',
      position: Vec2(2, 2),
      size: Vec2(2, 2),
      gravityScale: 0.3,
    ),
  ),
];

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  testWithGame<ArtTestGame>(
    'water and wind draw their art in metres without moving bodies',
    () => ArtTestGame(atlas: sceneAtlas(image, [kWaterSurfaceFrame])),
    (game) async {
      final zones = _zones();
      await game.world.ensureAddAll(zones);
      final water = zones[0].waterArt!;
      expect(water.surface, isNotNull);
      expect(water.rect, const Rect.fromLTWH(-1.5, -0.9, 3, 1.8));
      final wind = zones[1].windArt!;
      expect(wind.rect, const Rect.fromLTWH(-1, -2.5, 2, 5));
      expect(wind.direction.dx, closeTo(0, 1e-9));
      expect(wind.direction.dy, closeTo(-1, 1e-9));
      expect(zones[2].waterArt, isNull);
      expect(zones[2].windArt, isNull);
      final before = [for (final z in zones) z.body.position.clone()];
      renderOnce(game);
      game.update(0.25);
      renderOnce(game);
      expect(zones[0].seconds, closeTo(0.25, 1e-9));
      for (var i = 0; i < zones.length; i++) {
        expect(zones[i].body.position, before[i]);
        expect(zones[i].body.type, BodyType.static);
      }
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'without the strip water draws a code wave line',
    ArtTestGame.new,
    (game) async {
      final zones = _zones();
      await game.world.ensureAddAll(zones);
      expect(zones[0].waterArt, isNotNull);
      expect(zones[0].waterArt!.surface, isNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );
}
