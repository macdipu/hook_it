import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  final defs = <SolidDef>[
    const SolidDef.box(
      id: 'box',
      position: Vec2(5, 10),
      size: Vec2(10, 0.6),
      angle: 15,
      material: SolidMaterial.stone,
    ),
    const SolidDef.circle(
      id: 'circle',
      position: Vec2(3, 3),
      radius: 0.8,
      material: SolidMaterial.metal,
    ),
    const SolidDef.poly(
      id: 'poly',
      points: [Vec2(1, 1), Vec2(3, 1), Vec2(2, 3)],
      material: SolidMaterial.ice,
    ),
    const SolidDef.chain(
      id: 'chain',
      points: [Vec2(0, 5), Vec2(4, 6), Vec2(8, 5)],
    ),
  ];

  testWithGame<ArtTestGame>(
    'draws every solid type from its material tile without moving bodies',
    () => ArtTestGame(
      atlas: sceneAtlas(image, [
        for (final m in SolidMaterial.values) SolidArt.frameName(m),
      ]),
    ),
    (game) async {
      final solids = [for (final d in defs) SolidComponent(d)];
      await game.world.ensureAddAll(solids);
      final before = [
        for (final s in solids) (s.body.position.clone(), s.body.angle),
      ];
      for (final s in solids) {
        expect(s.art, isNotNull, reason: s.id);
        expect(s.art!.material, s.def.material);
      }
      renderOnce(game);
      renderOnce(game); // the second frame reuses the recorded picture
      for (var i = 0; i < solids.length; i++) {
        expect(solids[i].body.position, before[i].$1);
        expect(solids[i].body.angle, before[i].$2);
        expect(solids[i].body.type, BodyType.static);
      }
      game.world.remove(solids.first);
      await game.ready();
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'a material without a tile keeps the placeholder',
    () => ArtTestGame(
      atlas: sceneAtlas(image, [SolidArt.frameName(SolidMaterial.wood)]),
    ),
    (game) async {
      final s = SolidComponent(defs.first);
      await game.world.ensureAdd(s);
      expect(s.artResolved, isTrue);
      expect(s.art, isNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );
}
