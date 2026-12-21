import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/zones/zone_component.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/hazard_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/mechanism_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import '../level_fixtures.dart';

/// Checks every lever, gate, spike strip and zone in [world] drew from the
/// real atlas, and that the other mechanism art resolves from it too.
void _expectMechanismArt(Forge2DWorld world, HookItAtlas? atlas) {
  expect(atlas, isNotNull);
  final levers = world.children.whereType<LeverComponent>().toList();
  final gates = world.children.whereType<GateComponent>().toList();
  expect(levers, isNotEmpty);
  expect(gates, isNotEmpty);
  for (final l in levers) {
    expect(l.art, isNotNull, reason: 'lever ${l.id}');
  }
  for (final g in gates) {
    expect(g.art, isNotNull, reason: 'gate ${g.id}');
  }
  for (final h in world.children.whereType<HazardComponent>()) {
    if (h.def is SpikesDef) expect(h.spikesArt, isNotNull, reason: h.id);
  }
  for (final z in world.children.whereType<ZoneComponent>()) {
    switch (z.def) {
      case WaterZoneDef():
        expect(z.waterArt?.surface, isNotNull, reason: z.id);
      case WindZoneDef():
        expect(z.windArt, isNotNull, reason: z.id);
      case LowGravityZoneDef():
        break;
    }
  }
  expect(ButtonArt.resolve(atlas), isNotNull, reason: 'button');
  expect(SeesawArt.resolve(atlas), isNotNull, reason: 'seesaw');
  expect(SpringArt.resolve(atlas)?.frames.length, 3, reason: 'spring');
  expect(SpikesArt.resolve(atlas), isNotNull, reason: 'spikes');
}

void main() {
  for (final level in ['w1_006', 'w1_010']) {
    FlameTester(
      () => HookItGame(level: loadLevelFile('assets/levels/w1/$level.json')),
    ).testGameWidget(
      '$level draws its lever, gate and hazards from the real atlas',
      setUp: (game, tester) async {
        await game.ready();
        await game.atlasLoaded;
        await tester.pump(const Duration(milliseconds: 100));
      },
      verify: (game, tester) async {
        _expectMechanismArt(game.world, game.atlas);
        await tester.runAsync(game.destroy);
      },
    );
  }

  FlameTester(() => SandboxGame(loadLevelFile('assets/levels/sandbox.json')))
      .testGameWidget(
        'sandbox draws its lever, gate, water and wind from the real atlas',
        setUp: (game, tester) async {
          await game.ready();
          await game.atlasLoaded;
          game.update(1 / 60);
          await tester.pump();
        },
        verify: (game, tester) async {
          _expectMechanismArt(game.world, game.atlas);
          expect(game.world.children.whereType<ZoneComponent>(), hasLength(2));
          game.world.destroyPhysics();
        },
      );
}
