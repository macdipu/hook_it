import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

void main() {
  testWithGame<Forge2DGame>(
    'is a static ANCHOR sensor that collides with nothing but rays find',
    Forge2DGame.new,
    (game) async {
      final anchor = AnchorComponent(id: 'a1', position: Vector2(3, 3));
      await game.world.add(anchor);
      await game.ready();
      final physics = game.world.physicsWorld;

      expect(anchor.body.type, BodyType.static);
      expect(anchor.body.userData, const EntityRef(EntityKind.anchor, 'a1'));
      final shape = anchor.body.shapes.single;
      expect(shape.isSensor, isTrue);
      expect(shape.userData, const EntityRef(EntityKind.anchor, 'a1'));
      expect(shape.filter.categoryBits, kCategoryAnchor);
      expect(shape.filter.maskBits, kMaskAnchor);

      // A ball dropped onto it falls straight through.
      final ball = physics.createBody(
        BodyDef(type: BodyType.dynamic, position: Vector2(3, 1)),
      )..createShape(Circle(radius: 0.3));
      for (var i = 0; i < 60; i++) {
        physics.step(kFixedDt);
      }
      expect(ball.position.y, greaterThan(5));

      // The hook still finds it.
      final r = HookSweep(physics).trace(Vector2(0, 3), 0).result as HookHit;
      expect(r.hit, const HitInfo(HitKind.anchor, 'a1'));
      physics.destroy();
    },
  );
}
