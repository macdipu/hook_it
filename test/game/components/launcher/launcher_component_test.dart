import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/simulation/entity_ref.dart';

void main() {
  testWithGame<Forge2DGame>(
    'is a static, shapeless body tagged with its EntityRef',
    Forge2DGame.new,
    (game) async {
      final launcher = LauncherComponent(
        id: 'L1',
        position: Vector2(5, 15),
        minAngle: -2.5,
        maxAngle: -0.5,
      );
      await game.world.add(launcher);
      await game.ready();
      expect(launcher.body.type, BodyType.static);
      expect(launcher.body.shapes, isEmpty);
      expect(launcher.body.position, Vector2(5, 15));
      expect(
        launcher.body.userData,
        const EntityRef(EntityKind.launcher, 'L1'),
      );
      expect(launcher.pivot, Vector2(5, 15));
      expect(launcher.clamp(0), closeTo(-0.5, 1e-12));
      game.world.physicsWorld.destroy();
    },
  );
}
