import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/game/fx/gear_pop_effect.dart';
import 'package:hook_it/game/fx/steam_puff_effect.dart';
import 'package:hook_it/game/fx/timed_effect.dart';
import 'package:hook_it/game/render/sprite_art.dart';

import '../render/art_test_game.dart';

/// Runs [effect] in [game] frame by frame, rendering each frame, until it
/// is removed; returns the seconds it lived.
Future<double> _runOut(ArtTestGame game, TimedEffect effect) async {
  await game.world.ensureAdd(effect);
  var seconds = 0.0;
  while (effect.isMounted && seconds < 5) {
    renderOnce(game);
    game.update(1 / 60);
    await game.ready();
    seconds += 1 / 60;
  }
  return seconds;
}

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  testWithGame<ArtTestGame>(
    'a steam puff draws for its lifetime, then removes itself',
    ArtTestGame.new,
    (game) async {
      final puff = SteamPuffEffect(muzzle: Vector2(1, 2), barrelAngle: -1);
      expect(puff.position, Vector2(1, 2));
      final lived = await _runOut(game, puff);
      expect(lived, closeTo(kSteamPuffSeconds, 2 / 60));
      expect(game.world.children.whereType<SteamPuffEffect>(), isEmpty);
      game.world.destroyPhysics();
    },
  );

  for (final reduceMotion in [false, true]) {
    testWithGame<ArtTestGame>(
      'a gear pop (reduceMotion: $reduceMotion) runs out and removes itself',
      ArtTestGame.new,
      (game) async {
        final atlas = sceneAtlas(image, [GearComponent.frameName]);
        final pop = GearPopEffect(
          position: Vector2(3, 4),
          art: SpriteArt.resolve(atlas, GearComponent.frameName),
          spin: 0.7,
          reduceMotion: reduceMotion,
        );
        final lived = await _runOut(game, pop);
        expect(lived, closeTo(kGearPopSeconds, 2 / 60));
        expect(game.world.children.whereType<GearPopEffect>(), isEmpty);
        game.world.destroyPhysics();
      },
    );
  }

  testWithGame<ArtTestGame>(
    'a gear pop without art draws the placeholder',
    ArtTestGame.new,
    (game) async {
      final pop = GearPopEffect(position: Vector2(3, 4), art: null, spin: 0);
      await _runOut(game, pop);
      expect(pop.isMounted, isFalse);
      game.world.destroyPhysics();
    },
  );
}
