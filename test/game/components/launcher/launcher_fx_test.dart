import 'dart:math' as math;
import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/fx/steam_puff_effect.dart';
import 'package:hook_it/game/render/launcher_art.dart';

import '../../render/art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  for (final withArt in [true, false]) {
    testWithGame<ArtTestGame>(
      'onFired recoils and puffs at the muzzle (art: $withArt)',
      () => ArtTestGame(
        atlas: withArt
            ? sceneAtlas(image, [
                LauncherArt.baseFrame,
                LauncherArt.turretFrame,
              ])
            : null,
      ),
      (game) async {
        final l = LauncherComponent(id: 'L1', position: Vector2(2, 3))
          ..aimAngle = -math.pi / 2;
        await game.world.ensureAdd(l);
        expect(l.art != null, withArt);
        // Outside a HookItGame level nothing fires by itself.
        game.update(1 / 60);
        expect(l.recoil.active, isFalse);

        l.onFired();
        await game.ready();
        final puff = game.world.children.whereType<SteamPuffEffect>().single;
        expect(puff.position.x, closeTo(2, 1e-6));
        expect(puff.position.y, closeTo(3 - kLauncherMuzzleDistance, 1e-6));
        expect(puff.angle, -math.pi / 2);

        game.update(kLauncherRecoilSeconds * kLauncherRecoilKickFraction);
        // Kicked back = down, away from the barrel pointing up.
        expect(l.recoilShift.dx, closeTo(0, 1e-9));
        expect(l.recoilShift.dy, greaterThan(0));
        renderOnce(game);
        expect(l.body.position, Vector2(2, 3));
        expect(l.body.angle, 0);

        for (var i = 0; i < 60; i++) {
          game.update(1 / 60);
        }
        await game.ready();
        expect(l.recoilShift, Offset.zero);
        expect(game.world.children.whereType<SteamPuffEffect>(), isEmpty);
        game.world.destroyPhysics();
      },
    );
  }
}
