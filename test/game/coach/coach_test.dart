import 'dart:convert';
import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/features/gameplay/widgets/coach_bubble.dart';
import 'package:hook_it/game/coach/coach.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/l10n/app_localizations_en.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:material_ui/material_ui.dart';

import '../level_fixtures.dart';

/// The start gate, the tutorial and the nudges of a guided game.
void main() {
  // Logical pixels per metre; no letterbox.
  const scale = 40.0;
  Offset at(double x, double y) => Offset(x * scale, y * scale);

  Future<(HookItGame, List<GameEvent>)> boot(
    WidgetTester tester,
    String id, {
    bool guided = true,
  }) async {
    tester.view
      ..physicalSize = const Size(10 * scale, 17.78 * scale)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final events = <GameEvent>[];
    final game = HookItGame(
      level: loadLevelFile('assets/levels/${id.split('_').first}/$id.json'),
      onEvent: events.add,
      guided: guided,
    )..useAtlas(null);
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      await game.ready();
      await tester.pump();
    });
    return (game, events);
  }

  Future<void> frames(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  List<String> tips(List<GameEvent> events) => [
    for (final e in events.whereType<CoachChanged>())
      if (e.tip case final tip?) tip.text,
  ];

  Future<void> swipe(WidgetTester tester, Offset from, Offset to) async {
    final g = await tester.startGesture(from);
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pump(const Duration(milliseconds: 16));
  }

  testWidgets('a guided level waits for the first touch', (tester) async {
    final (game, events) = await boot(tester, 'w1_001');
    await frames(tester, 60);
    expect(game.isAwaitingStart, isTrue);
    expect(game.tick, 0);

    await tester.tapAt(at(5, 12));
    await frames(tester, 30);
    expect(events.whereType<LevelStarted>(), hasLength(1));
    expect(game.tick, greaterThan(20));
    expect(game.rules.moves, 0);
    await tester.runAsync(game.destroy);
  });

  testWidgets('an unguided level starts by itself', (tester) async {
    final (game, events) = await boot(tester, 'w1_001', guided: false);
    await frames(tester, 180);
    expect(game.tick, greaterThan(134));
    expect(events.whereType<CoachChanged>(), isEmpty);
    await tester.runAsync(game.destroy);
  });

  testWidgets('level 1 holds the ball over the pad until it is hooked', (
    tester,
  ) async {
    final (game, events) = await boot(tester, 'w1_001');
    await tester.tapAt(at(5, 12));
    await frames(tester, 400);
    expect(game.tick, 134);
    expect(tips(events), ['tutAimBall']);

    // A shot that would miss is not fired: the ball stays catchable.
    await swipe(tester, at(3, 9), at(1.4, 14));
    await frames(tester, 30);
    expect(game.rules.moves, 0);
    expect(game.tick, 134);

    final ball = game.entities.payloads['p1']!.body.position;
    await swipe(tester, at(2, 8), at(ball.x, ball.y));
    await frames(tester, 300);
    expect(game.rules.status, isA<Won>());
    expect(game.rules.moves, 1);
    expect(tips(events), contains('tutLetGo'));
    expect(game.coach!.tip, isNull);
    await tester.runAsync(game.destroy);
  });

  for (final (id, expected) in [
    ('w1_002', ['tutReel', 'tutDrop']),
    ('w1_003', ['tutReel', 'tutAimRing']),
    ('w1_004', ['tutReel', 'tutAimRing', 'tutSwing']),
  ]) {
    testWidgets('$id teaches along its solution and still wins', (
      tester,
    ) async {
      final (game, events) = await boot(tester, id);
      final solution = Solution.fromJson(
        jsonDecode(
          File('assets/solutions/w1/$id.solution.json').readAsStringSync(),
        ) as Map<String, dynamic>,
      );
      solution.commands.forEach(game.enqueue);
      game.begin();
      await frames(tester, 660);
      expect(game.rules.status, isA<Won>());
      expect(tips(events), containsAllInOrder(expected));
      await tester.runAsync(game.destroy);
    });
  }

  testWidgets('w1_003 says when to drop once the crate hangs still', (
    tester,
  ) async {
    final (game, events) = await boot(tester, 'w1_003');
    // The solution without its release: the crate swings out over the basket.
    Solution.fromJson(
      jsonDecode(
        File('assets/solutions/w1/w1_003.solution.json').readAsStringSync(),
      ) as Map<String, dynamic>,
    ).commands.where((c) => c is! ReleaseCommand).forEach(game.enqueue);
    game.begin();
    await frames(tester, 1500);
    expect(tips(events).last, 'tutDrop');
    await tester.tapAt(at(5, 6));
    await frames(tester, 240);
    expect(game.rules.status, isA<Won>());
    await tester.runAsync(game.destroy);
  });

  testWidgets('after a miss the tutorial shows how to aim again', (
    tester,
  ) async {
    final (game, events) = await boot(tester, 'w1_002');
    await tester.tapAt(at(5, 6));
    await frames(tester, 10);
    await swipe(tester, at(3, 6), at(1.8, 14));
    await frames(tester, 120);
    expect(game.rules.moves, 1);
    expect(tips(events), ['tutAimBox', 'tutLetGo', 'tutAimBox']);
    await tester.runAsync(game.destroy);
  });

  testWidgets('a player who missed and waits is told what to do', (
    tester,
  ) async {
    final (game, events) = await boot(tester, 'w1_005');
    game
      ..enqueue(const FireCommand(2, 1.9))
      ..begin();
    await frames(tester, 60 * 9);
    expect(tips(events), ['stuck']);
    // A touch puts the nudge away.
    await tester.tapAt(at(5, 6));
    await frames(tester, 6);
    expect(game.coach!.tip, isNull);
    await tester.runAsync(game.destroy);
  });

  testWidgets('a restart does not wait again', (tester) async {
    final (game, _) = await boot(tester, 'w1_003');
    await tester.runAsync(game.resetLevel);
    await frames(tester, 30);
    expect(game.isAwaitingStart, isFalse);
    expect(game.tick, greaterThan(10));
    await tester.runAsync(game.destroy);
  });

  test('every tutorial step of every level can be shown and finished', () {
    final l10n = AppLocalizationsEn();
    var steps = 0;
    for (final file in Directory('assets/levels').listSync(recursive: true)) {
      if (file is! File || !file.path.contains(RegExp(r'w\d_\d+\.json$'))) {
        continue;
      }
      final level = loadLevelFile(file.path);
      final ids = {
        for (final p in level.payloads) p.id,
        for (final a in level.anchors) a.id,
        for (final t in level.targets) t.id,
        for (final m in level.mechanisms) m.id,
      };
      for (final step in level.tutorial?.steps ?? const <TutorialStepDef>[]) {
        steps++;
        final reason = '${level.id} ${step.id}';
        final text = coachText(l10n, step.text);
        expect(text, isNotNull, reason: reason);
        // docs/06 §5: at most four words.
        expect(text!.split(' ').length, lessThanOrEqualTo(4), reason: reason);
        expect(CoachSignal.values.asNameMap(), contains(step.until));
        if (step.highlight != null) {
          expect(ids, contains(step.highlight), reason: reason);
        }
      }
    }
    expect(steps, greaterThan(10));
  });
}
