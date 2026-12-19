import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/fx/gear_pop_effect.dart';
import 'package:hook_it/game/fx/steam_puff_effect.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';

import '../level_fixtures.dart';
import '../render/art_test_game.dart';

/// Launcher at (0.5, 17); an anchor up and to the right; a ball that
/// drops straight onto a gear.
final LevelDefinition _level = testLevel(
  anchors: [
    {
      'id': 'a1',
      'position': [5, 10],
    },
  ],
  payloads: [
    {
      'id': 'p1',
      'kind': 'rubberBall',
      'position': [8, 3],
    },
  ],
  gears: [
    {
      'id': 'g1',
      'position': [8, 6],
    },
  ],
);

final double _angleToAnchor = quantiseAngle(math.atan2(10 - 17, 5 - 0.5));

void main() {
  final events = <GameEvent>[];
  setUp(events.clear);

  HookItGame create({bool reduceMotion = false}) => HookItGame(
    level: _level,
    onEvent: events.add,
    presentation: GamePresentation(reduceMotion: reduceMotion),
  )..useAtlas(null);

  void frames(HookItGame game, int n) {
    for (var i = 0; i < n; i++) {
      game.update(1 / 60);
      renderOnce(game);
    }
  }

  testWithGame('a fire recoils the turret and puffs steam', create, (
    game,
  ) async {
    await game.ready();
    final launcher = game.entities.launcher;
    expect(FxProbe.movesOf(launcher), 0);
    expect(game.enqueue(FireCommand(game.tick + 1, _angleToAnchor)), isTrue);
    frames(game, 3);
    await game.ready();
    expect(events.whereType<MoveMade>(), hasLength(1));
    expect(launcher.recoil.active, isTrue);
    expect(game.world.children.whereType<SteamPuffEffect>(), hasLength(1));
    expect(launcher.body.position, launcher.pivot);
    frames(game, 60);
    await game.ready();
    expect(launcher.recoil.active, isFalse);
    expect(game.world.children.whereType<SteamPuffEffect>(), isEmpty);
    await game.destroy();
  });

  testWithGame(
    'reduced motion keeps the puff but not the recoil',
    () => create(reduceMotion: true),
    (game) async {
      await game.ready();
      final launcher = game.entities.launcher;
      expect(FxProbe.reduceMotion(launcher), isTrue);
      game.enqueue(FireCommand(game.tick + 1, _angleToAnchor));
      frames(game, 3);
      await game.ready();
      expect(launcher.recoil.active, isFalse);
      expect(game.world.children.whereType<SteamPuffEffect>(), hasLength(1));
      await game.destroy();
    },
  );

  testWithGame('an anchor glows while the aim line snaps to it', create, (
    game,
  ) async {
    await game.ready();
    final anchor = game.entities.anchors['a1']!;
    frames(game, 5);
    expect(anchor.lit, isFalse);
    expect(anchor.glow.level, 0);
    game.showAimHint(_angleToAnchor);
    expect(FxProbe.aimSnapOf(anchor), const EntityRef(EntityKind.anchor, 'a1'));
    frames(game, 30);
    expect(anchor.lit, isTrue);
    expect(anchor.glow.level, greaterThan(0.9));
    expect(anchor.body.position.x, 5);
    expect(anchor.body.position.y, 10);
    await game.destroy();
  });

  testWithGame(
    'a collected gear pops in place; its body goes on the same tick',
    create,
    (game) async {
      await game.ready();
      final gear = game.entities.gears['g1']!;
      var ticks = 0;
      while (events.whereType<GearCollected>().isEmpty && ticks < 120) {
        frames(game, 1);
        ticks++;
      }
      expect(events.whereType<GearCollected>(), hasLength(1));
      await game.ready();
      expect(gear.isMounted, isFalse);
      final pops = game.world.children.whereType<GearPopEffect>().toList();
      expect(pops, hasLength(1));
      expect(pops.single.position.x, 8);
      expect(pops.single.position.y, 6);
      frames(game, 30);
      await game.ready();
      expect(game.world.children.whereType<GearPopEffect>(), isEmpty);
      await game.destroy();
    },
  );

  testWithGame('a reset leaves no gear pop behind', create, (game) async {
    await game.ready();
    final old = game.world;
    await game.resetLevel();
    await game.ready();
    expect(old.children.whereType<GearPopEffect>(), isEmpty);
    expect(game.world.children.whereType<GearPopEffect>(), isEmpty);
    await game.destroy();
  });
}
