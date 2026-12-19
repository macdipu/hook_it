import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/target_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import '../level_fixtures.dart';

/// Checks every scene body in [world] drew from the real atlas.
void _expectSceneArt(Forge2DWorld world, HookItAtlas? atlas) {
  expect(atlas, isNotNull);
  final launchers = world.children.whereType<LauncherComponent>();
  expect(launchers, isNotEmpty);
  for (final l in launchers) {
    expect(l.art, isNotNull, reason: 'launcher');
  }
  for (final a in world.children.whereType<AnchorComponent>()) {
    expect(a.art, isNotNull, reason: 'anchor ${a.id}');
  }
  for (final g in world.children.whereType<GearComponent>()) {
    expect(g.art, isNotNull, reason: 'gear ${g.id}');
  }
  final solids = world.children.whereType<SolidComponent>().toList();
  expect(solids, isNotEmpty);
  for (final s in solids) {
    expect(s.art, isNotNull, reason: 'solid ${s.id} (${s.def.material})');
  }
  for (final kind in TargetKind.values) {
    expect(TargetArt.resolve(atlas, kind), isNotNull, reason: kind.name);
  }
}

void main() {
  FlameTester(
    () => HookItGame(level: loadLevelFile('assets/levels/w1/w1_006.json')),
  ).testGameWidget(
    'w1_006 draws launcher, anchor, gear and solids from the real atlas',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      _expectSceneArt(game.world, game.atlas);
      expect(game.world.children.whereType<AnchorComponent>(), isNotEmpty);
      expect(game.world.children.whereType<GearComponent>(), isNotEmpty);
      await tester.runAsync(game.destroy);
    },
  );

  FlameTester(() => SandboxGame(loadLevelFile('assets/levels/sandbox.json')))
      .testGameWidget(
        'sandbox draws its scene bodies from the real atlas',
        setUp: (game, tester) async {
          await game.ready();
          await game.atlasLoaded;
          game.update(1 / 60);
          await tester.pump();
        },
        verify: (game, tester) async {
          _expectSceneArt(game.world, game.atlas);
          game.world.destroyPhysics();
        },
      );
}
