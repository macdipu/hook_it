import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/payload_art.dart';

import '../level_fixtures.dart';

void main() {
  FlameTester(() => SandboxGame(loadLevelFile('assets/levels/sandbox.json')))
      .testGameWidget(
        'sandbox draws every payload kind from the real atlas',
        setUp: (game, tester) async {
          await game.ready();
          await game.atlasLoaded;
          game.update(1 / 60);
          await tester.pump();
        },
        verify: (game, tester) async {
          expect(game.atlas, isNotNull);
          final payloads = game.world.children
              .whereType<PayloadComponent>()
              .toList();
          expect(payloads, hasLength(PayloadKind.values.length));
          for (final p in payloads) {
            final expected = p.spec.shape == PayloadShape.box
                ? isA<BoxyPayloadArt>()
                : isA<RoundPayloadArt>();
            expect(p.art, expected, reason: p.kind.name);
          }
          game.world.destroyPhysics();
        },
      );

  FlameTester(
    () => HookItGame(level: loadLevelFile('assets/levels/w1/w1_002.json')),
  ).testGameWidget(
    'a level builds and renders with the real atlas, and reset reuses it',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      final atlas = game.atlas;
      expect(atlas, isNotNull);
      expect(
        game.world.children.whereType<PayloadComponent>().every(
          (p) => p.art != null,
        ),
        isTrue,
      );
      await game.resetLevel();
      await tester.pump(const Duration(milliseconds: 50));
      expect(identical(game.atlas, atlas), isTrue);
      expect(
        game.world.children.whereType<PayloadComponent>().every(
          (p) => p.artResolved && p.art != null,
        ),
        isTrue,
      );
      await tester.runAsync(game.destroy);
    },
  );
}
