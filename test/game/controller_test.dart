import 'dart:convert';
import 'dart:io';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/game_controller.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:mocktail/mocktail.dart';

import 'level_fixtures.dart';

class _MockLevelRepository extends Mock implements LevelRepository;

Map<String, dynamic> _solutionJson() => jsonDecode(
  File('assets/solutions/w1/w1_002.solution.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  setUpAll(initializeForge2D);

  final level = loadLevelFile('assets/levels/w1/w1_002.json');
  final firstFire = Solution.fromJson(_solutionJson()).commands
      .whereType<FireCommand>()
      .first;

  late _MockLevelRepository levels;
  setUp(() {
    levels = _MockLevelRepository();
    when(() => levels.loadSolution('w1_002'))
        .thenAnswer((_) async => _solutionJson());
  });

  Future<GameController> started({bool withRepository = true}) async {
    final controller = GameController(
      level,
      levels: withRepository ? levels : null,
    );
    // No art in unit tests: skip the atlas load (it needs the binding).
    controller.game.useAtlas(null);
    await initializeGame(() => controller.game);
    await controller.game.ready();
    return controller;
  }

  test('the factory builds a controller for the level', () async {
    final controller = GameController.factory(levels: levels)(level);
    expect(controller, isA<GameController>());
    expect(controller.level, same(level));
    await controller.dispose();
  });

  test('the factory reads the presentation for each controller', () async {
    var presentation = const GamePresentation(reduceMotion: true);
    final factory = GameController.factory(
      levels: levels,
      presentation: () => presentation,
    );
    final first = factory(level) as GameController;
    presentation = const GamePresentation(artTier: ArtTier.low);
    final second = factory(level) as GameController;
    expect(first.game.presentation, const GamePresentation(reduceMotion: true));
    expect(
      second.game.presentation,
      const GamePresentation(artTier: ArtTier.low),
    );
    await first.dispose();
    await second.dispose();
  });

  test('applyPresentation replaces the game presentation', () async {
    final controller = GameController(level)
      ..applyPresentation(const GamePresentation(leftHanded: true));
    expect(
      controller.game.presentation,
      const GamePresentation(leftHanded: true),
    );
    await controller.dispose();
    // Ignored once the game is gone.
    controller.applyPresentation(const GamePresentation());
    expect(
      controller.game.presentation,
      const GamePresentation(leftHanded: true),
    );
  });

  test('events are forwarded; reel goes to the next tick', () async {
    final controller = await started();
    final events = <GameEvent>[];
    final sub = controller.events.listen(events.add);
    final game = controller.game..enqueue(FireCommand(1, firstFire.angleRad));
    while (game.rules.ropeState.phase != RopePhase.tethered && game.tick < 60) {
      game.world.stepOneTick();
    }
    controller.reel(on: true);
    game.world
      ..stepOneTick()
      ..stepOneTick();
    expect(game.rules.ropeState.reeling, isTrue);
    controller.reel(on: false);
    game.world
      ..stepOneTick()
      ..stepOneTick();
    expect(game.rules.ropeState.reeling, isFalse);
    expect(game.rules.log.commands.whereType<ReelStartCommand>(), hasLength(1));

    await pumpEventQueue();
    expect(events.whereType<MoveMade>(), hasLength(1));
    expect(events.whereType<RopeChanged>(), isNotEmpty);
    await sub.cancel();
    await controller.dispose();
  });

  test('reset emits LevelReset and restarts at tick 0', () async {
    final controller = await started();
    final events = <GameEvent>[];
    final sub = controller.events.listen(events.add);
    controller.game.world.stepOneTick();
    await controller.reset();
    await pumpEventQueue();
    expect(events.single, isA<LevelReset>());
    expect(controller.game.tick, 0);
    await sub.cancel();
    await controller.dispose();
  });

  test('pause and resume the engine', () async {
    final controller = await started();
    controller.pause();
    expect(controller.game.paused, isTrue);
    controller.resume();
    expect(controller.game.paused, isFalse);
    await controller.dispose();
  });

  test("the hint shows the solution's next fire angle", () async {
    final controller = await started();
    await controller.showHint();
    expect(controller.game.aimPreview.angle, firstFire.angleRad);
    await controller.showHint();
    verify(() => levels.loadSolution('w1_002')).called(1);
    await controller.dispose();
  });

  test('without a repository the hint does nothing', () async {
    final controller = await started(withRepository: false);
    await controller.showHint();
    expect(controller.game.aimPreview.angle, isNull);
    await controller.dispose();
  });

  test('dispose closes the stream and destroys the game', () async {
    final controller = await started();
    final done = expectLater(controller.events, emitsDone);
    await controller.dispose();
    await done;
    expect(controller.game.isDestroyed, isTrue);
  });
}
