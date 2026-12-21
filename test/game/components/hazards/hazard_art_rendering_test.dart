import 'dart:ui';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

List<HazardComponent> _hazards() => [
  HazardComponent(
    const SpikesDef(
      id: 'spikes',
      position: Vec2(5, 16.9),
      size: Vec2(9.4, 0.6),
    ),
  ),
  HazardComponent(
    const SpikesDef(id: 'wall', position: Vec2(9.5, 7), size: Vec2(0.4, 2.9)),
  ),
  HazardComponent(const SawDef(id: 'saw', position: Vec2(3, 3), radius: 0.6)),
  HazardComponent(
    const ElectricDef(id: 'zap', from: Vec2(1, 8), to: Vec2(4, 8), period: 1),
  ),
  HazardComponent(
    const FireDef(id: 'fire', position: Vec2(6, 12), size: Vec2(2, 0.8)),
  ),
];

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  testWithGame<ArtTestGame>(
    'draws every hazard without moving bodies',
    () => ArtTestGame(
      atlas: sceneAtlas(image, [kSpikesFrame, kSawFrame, kElectricNodeFrame]),
    ),
    (game) async {
      final hazards = _hazards();
      await game.world.ensureAddAll(hazards);
      expect(hazards[0].spikesArt, isNotNull);
      expect(hazards[1].spikesArt, isNotNull);
      expect(hazards[2].sawArt, isNotNull);
      expect(hazards[3].electricArt?.node, isNotNull);
      expect(hazards[4].fireArt, isNotNull);
      final before = [
        for (final h in hazards) (h.body.position.clone(), h.body.angle),
      ];
      renderOnce(game);
      game.update(0.5);
      hazards[3].isLive = false;
      renderOnce(game);
      expect(hazards[2].spin, closeTo(0.5 * kSawSpinRadPerSecond, 1e-9));
      for (var i = 0; i < hazards.length; i++) {
        expect(hazards[i].body.position, before[i].$1, reason: hazards[i].id);
        expect(hazards[i].body.angle, before[i].$2, reason: hazards[i].id);
      }
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'without the atlas spikes and saws keep the placeholder',
    ArtTestGame.new,
    (game) async {
      final hazards = _hazards();
      await game.world.ensureAddAll(hazards);
      expect(hazards[0].spikesArt, isNull);
      expect(hazards[2].sawArt, isNull);
      // Electric and fire are drawn in code; the emitters fall back to dots.
      expect(hazards[3].electricArt, isNotNull);
      expect(hazards[3].electricArt!.node, isNull);
      expect(hazards[4].fireArt, isNotNull);
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );
}
