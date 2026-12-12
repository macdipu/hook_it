import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';

void main() {
  FlameTester(SandboxGame.new)
    ..testGameWidget(
      'spawns one payload of each kind plus the swinging ball',
      setUp: (game, _) => game.ready(),
      verify: (game, _) async {
        final payloads = game.world.children.whereType<PayloadComponent>();
        expect(payloads.length, PayloadKind.values.length + 1);
        expect(payloads.map((p) => p.kind).toSet(), PayloadKind.values.toSet());
        game.world.destroyPhysics();
      },
    )
    ..testGameWidget(
      'balloon rises and the others fall',
      setUp: (game, _) => game.ready(),
      verify: (game, _) async {
        final byKind = {
          for (final p in game.world.children.whereType<PayloadComponent>())
            if (p.id != 'swing') p.kind: p,
        };
        final startY = {
          for (final e in byKind.entries) e.key: e.value.body.position.y,
        };
        for (var i = 0; i < 30; i++) {
          game.world.stepOneTick();
        }
        expect(
          byKind[PayloadKind.balloon]!.body.position.y,
          lessThan(startY[PayloadKind.balloon]!),
        );
        expect(
          byKind[PayloadKind.ironBall]!.body.position.y,
          greaterThan(startY[PayloadKind.ironBall]!),
        );
        game.world.destroyPhysics();
      },
    );
}
