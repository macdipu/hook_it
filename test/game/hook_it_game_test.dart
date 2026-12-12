import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/input/input_router.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';

import 'level_fixtures.dart';

/// A level whose only payload drops onto spikes and fails the attempt.
final LevelDefinition _failing = testLevel(
  payloads: [
    {
      'id': 'p1',
      'kind': 'rubberBall',
      'position': [5, 14],
    },
  ],
  hazards: [
    {
      'id': 'h1',
      'kind': 'spikes',
      'position': [5, 17],
      'size': [3, 0.4],
    },
  ],
);

void main() {
  final events = <GameEvent>[];
  setUp(events.clear);

  HookItGame create() => HookItGame(
    level: loadLevelFile('assets/levels/w1/w1_002.json'),
    onEvent: events.add,
  );

  FlameTester(create).testGameWidget(
    'runs and renders inside a GameWidget',
    setUp: (game, tester) async {
      await game.ready();
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      expect(game.tick, greaterThan(0));
      // destroy() waits a real event-loop turn.
      await tester.runAsync(game.destroy);
    },
  );

  testWithGame(
    'a preloaded atlas settles payload art before the first frame',
    // The gameplay screen preloads the atlas; `null` = failed or no art.
    () => create()..useAtlas(null),
    (game) async {
      await game.ready();
      expect(await game.atlasLoaded, isNull);
      expect(game.atlasPending, isFalse);
      final payload = game.world.children.whereType<PayloadComponent>().single;
      expect(payload.artResolved, isTrue);
      await game.destroy();
    },
  );

  testWithGame(
    'keeps its presentation for visual code only',
    () {
      return HookItGame(
        level: loadLevelFile('assets/levels/w1/w1_002.json'),
        presentation: const GamePresentation(reduceMotion: true),
      );
    },
    (game) async {
      await game.ready();
      // Loading without a preload still works (sandbox-style fallback).
      await game.atlasLoaded;
      expect(game.presentation.reduceMotion, isTrue);
      game.presentation = const GamePresentation(artTier: ArtTier.low);
      expect(game.presentation.artTier, ArtTier.low);
      await game.destroy();
    },
  );

  testWithGame('builds the level with rules, rope, hook and input', create, (
    game,
  ) async {
    await game.ready();
    expect(game.isBuilt, isTrue);
    expect(game.world.rules, same(game.rules));
    expect(game.rules, isA<SimulationRules>());
    final children = game.world.children;
    expect(children.whereType<PayloadComponent>(), hasLength(1));
    expect(children.whereType<RopeRenderer>(), hasLength(1));
    expect(children.whereType<AimPreview>(), hasLength(1));
    expect(children.whereType<InputRouter>(), hasLength(1));
    expect(game.camera.viewfinder.anchor, Anchor.topLeft);
    expect(game.camera.viewport.virtualSize, Vector2(10, 17.78));
    await game.destroy();
  });

  testWithGame(
    'commands run in fixed ticks and events reach the listener',
    create,
    (game) async {
      await game.ready();
      final angle = quantiseAngle(math.atan2(9.6, 5.9));
      expect(game.enqueue(FireCommand(game.tick + 1, angle)), isTrue);
      // A long frame runs several whole ticks, never a partial one.
      game.update(0.2);
      expect(game.tick, kMaxStepsPerFrame);
      for (var i = 0; i < 40; i++) {
        game.world.stepOneTick();
      }
      expect(game.rules.ropeState.phase, RopePhase.tethered);
      expect(events.whereType<MoveMade>().single.moves, 1);
      await game.destroy();
    },
  );

  testWithGame('reset rebuilds in a fresh world at tick 0', create, (
    game,
  ) async {
    await game.ready();
    final oldWorld = game.world;
    final oldRules = game.rules;
    for (var i = 0; i < 10; i++) {
      oldWorld.stepOneTick();
    }
    await game.resetLevel();
    expect(game.world, isNot(same(oldWorld)));
    expect(game.rules, isNot(same(oldRules)));
    expect(game.tick, 0);
    expect(events.last, isA<LevelReset>());
    await game.ready();
    expect(oldWorld.isMounted, isFalse);
    expect(game.world.isMounted, isTrue);
    expect(game.world.children.whereType<PayloadComponent>(), hasLength(1));
    await game.destroy();
  });

  testWithGame(
    'a failed attempt resets itself after kAutoResetDelay',
    () => HookItGame(level: _failing, onEvent: events.add),
    (game) async {
      await game.ready();
      while (game.rules.status is InProgress && game.tick < 300) {
        game.world.stepOneTick();
      }
      expect(game.rules.status, isA<Failed>());
      expect(events.whereType<LevelFailed>(), hasLength(1));
      game.update(0);
      expect(events.whereType<LevelReset>(), isEmpty);

      final wait = (kAutoResetDelay * kTicksPerSecond).round();
      for (var i = 0; i < wait; i++) {
        game.world.stepOneTick();
      }
      game.update(0);
      expect(events.whereType<LevelReset>(), hasLength(1));
      expect(game.rules.status, isA<InProgress>());
      await game.destroy();
    },
  );

  testWithGame('an aim hint shows the line, then hides it', create, (
    game,
  ) async {
    await game.ready();
    game.showAimHint(0.5);
    expect(game.aimPreview.angle, 0.5);
    game.update(kHintDisplaySeconds + 0.1);
    expect(game.aimPreview.angle, isNull);
    await game.destroy();
  });

  testWithGame('destroy stops updates and is idempotent', create, (game) async {
    await game.ready();
    await game.destroy();
    expect(game.isDestroyed, isTrue);
    expect(game.paused, isTrue);
    final tick = game.tick;
    game.update(1);
    expect(game.tick, tick);
    expect(game.enqueue(const ReleaseCommand(1)), isTrue);
    await game.destroy();
  });
}
