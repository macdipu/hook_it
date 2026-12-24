import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/mechanisms/cog_component.dart';
import 'package:hook_it/game/components/mechanisms/conveyor_component.dart';
import 'package:hook_it/game/components/mechanisms/pulley_component.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/hazard_art.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

/// w1_002 moved to [world], with one of each World 3 element added.
LevelDefinition _level(String world) {
  final json = jsonDecode(
    File('assets/levels/w1/w1_002.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return const LevelParser().parseJson({
    ...json,
    'id': '${world}_902',
    'worldId': world,
    'mechanisms': [
      {
        'id': 'belt',
        'kind': 'conveyor',
        'position': [5, 12],
        'size': [4, 0.4],
        'speed': -2,
      },
      {
        'id': 'cog',
        'kind': 'cog',
        'position': [2, 9],
        'radius': 1,
        'speed': 45,
      },
      {
        'id': 'pulley',
        'kind': 'pulley',
        'platformA': {
          'position': [5, 7],
          'size': [1.6, 0.25],
        },
        'platformB': {
          'position': [8, 7],
          'size': [1.6, 0.25],
        },
      },
    ],
    'hazards': [
      {
        'id': 'barrier',
        'kind': 'electric',
        'from': [1, 5],
        'to': [3, 5],
      },
    ],
  });
}

T _only<T>(HookItGame game) => game.world.children.whereType<T>().single;

Future<void> _settle(HookItGame game, WidgetTester tester) async {
  await game.ready();
  await game.atlasLoaded;
  game.update(kFixedDt);
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  FlameTester(() => HookItGame(level: _level('w3'))).testGameWidget(
    'factory levels draw the World 3 elements with the factory atlas',
    setUp: _settle,
    verify: (game, tester) async {
      expect(_only<ConveyorComponent>(game).art, isNotNull);
      expect(_only<CogComponent>(game).art, isNotNull);
      expect(_only<PulleyComponent>(game).art, isNotNull);
      expect(_only<HazardComponent>(game).factoryBarrierArt, isNotNull);
      expect(SpikesArt.resolve(game.atlas)!.filter, kFactorySpikesFilter);
      final belt = _only<ConveyorComponent>(game);
      expect(belt.runningTicks, greaterThan(0));
      expect(
        belt.surfaceTravel,
        closeTo(-2 * belt.runningTicks * kFixedDt, 1e-9),
      );
      renderOnce(game);
      await tester.runAsync(game.destroy);
    },
  );

  FlameTester(() => HookItGame(level: _level('w1'))).testGameWidget(
    'other worlds keep the placeholders and the common barrier',
    setUp: _settle,
    verify: (game, tester) async {
      expect(_only<ConveyorComponent>(game).art, isNull);
      expect(_only<CogComponent>(game).art, isNull);
      expect(_only<PulleyComponent>(game).art, isNull);
      expect(_only<HazardComponent>(game).factoryBarrierArt, isNull);
      expect(_only<HazardComponent>(game).electricArt, isNotNull);
      expect(SpikesArt.resolve(game.atlas)!.filter, isNull);
      renderOnce(game);
      await tester.runAsync(game.destroy);
    },
  );

  test('drawn cog teeth stay close to the teeth payloads touch', () {
    for (final teeth in [4, 6, 8, 12, 24]) {
      const radius = 1.0;
      final cog = CogComponent(
        CogDef(
          id: 'c',
          position: const Vec2(5, 5),
          radius: radius,
          speed: 45,
          teeth: teeth,
        ),
      );
      final shape = cog.artShape;
      final pitch = 2 * math.pi / teeth;
      final root =
          2 * cog.rootRadius * math.sin(pitch * kCogToothRootHalfAngle);
      final tip = 2 * radius * math.sin(pitch * kCogToothTipHalfAngle);
      expect(shape.rootRadius, cog.rootRadius);
      // Each side is off by at most 3 % of the radius.
      expect(shape.toothWidth, closeTo(root, 0.06), reason: '$teeth teeth');
      expect(
        shape.toothWidth * kCogToothTipFraction,
        closeTo(tip, 0.06),
        reason: '$teeth teeth',
      );
    }
  });
}
