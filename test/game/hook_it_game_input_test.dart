import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:material_ui/material_ui.dart';

import 'level_fixtures.dart';

/// Regression for the play-test report "a move counted twice" (WP K): on
/// w1_001, a hint followed by one swipe across the play field must count
/// exactly one move, and a swipe the system cancels must count none.
void main() {
  const dpr = 2.8;
  // The device of the report: 1344 × 2992 physical pixels.
  const from = Offset(600 / dpr, 1500 / dpr);
  const to = Offset(960 / dpr, 2540 / dpr);

  Future<(HookItGame, List<GameEvent>)> boot(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1344, 2992)
      ..devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    final events = <GameEvent>[];
    final game = HookItGame(
      level: loadLevelFile('assets/levels/w1/w1_001.json'),
      onEvent: events.add,
    )..useAtlas(null);
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      await game.ready();
      await tester.pump();
    });
    await frames(tester, 60);
    // The hint the player asked for (the solution's angle).
    game.showAimHint(0.6);
    await frames(tester, 1);
    return (game, events);
  }

  /// A 400 ms swipe from [from] toward [to], one move per frame; the
  /// returned gesture is still down.
  Future<TestGesture> swipe(WidgetTester tester) async {
    final g = await tester.startGesture(from);
    const steps = 25;
    for (var i = 1; i <= steps; i++) {
      await g.moveTo(Offset.lerp(from, to, i / steps)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    return g;
  }

  testWidgets('a hint then one swipe counts one move', (tester) async {
    final (game, events) = await boot(tester);
    final g = await swipe(tester);
    await g.up();
    await frames(tester, 60);

    expect(events.whereType<MoveMade>().map((e) => e.moves), [1]);
    expect(game.rules.moves, 1);
    // The shot misses (into the floor) and the rope is idle again.
    expect(game.rules.ropeState.phase, RopePhase.idle);
    await tester.runAsync(game.destroy);
  });

  testWidgets('a cancelled swipe then a new swipe counts one move', (
    tester,
  ) async {
    final (game, events) = await boot(tester);
    final cancelled = await swipe(tester);
    await cancelled.cancel();
    await frames(tester, 30);
    expect(events.whereType<MoveMade>(), isEmpty);

    final g = await swipe(tester);
    await g.up();
    await frames(tester, 60);
    expect(events.whereType<MoveMade>().map((e) => e.moves), [1]);
    await tester.runAsync(game.destroy);
  });
}

Future<void> frames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}
