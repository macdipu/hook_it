import 'dart:convert';
import 'dart:io';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/game/feedback/feedback_director.dart';
import 'package:hook_it/game/fx/burst_effect.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/win_status.dart';

import '../../app/helpers/mocks.dart';
import '../level_fixtures.dart';

final LevelDefinition _drop = testLevel(
  payloads: [
    {
      'id': 'p1',
      'kind': 'ironBall',
      'position': [5, 8],
    },
  ],
  solids: [
    {
      'id': 'floor',
      'type': 'box',
      'position': [5, 17],
      'size': [8, 1],
      'material': 'stone',
    },
  ],
);

final LevelDefinition _blast = testLevel(
  payloads: [
    {
      'id': 'b1',
      'kind': 'boomBarrel',
      'position': [5, 14],
    },
  ],
  hazards: [
    {
      'id': 'f1',
      'kind': 'fire',
      'position': [5, 16.5],
      'size': [4, 1],
    },
  ],
);

/// Where the payloads are and how it stands after every tick.
List<String> _trace(HookItGame game, {required int ticks}) {
  final trace = <String>[];
  var frames = 0;
  while (game.tick < ticks && frames++ < ticks * 3) {
    final before = game.tick;
    game.update(1 / 60);
    if (game.tick == before) continue;
    final payloads = [
      for (final p in game.entities.payloads.values)
        if (p.body.isValid) '${p.id} ${p.body.position} ${p.body.angle}',
    ];
    trace.add('${game.tick} ${game.rules.status} $payloads');
  }
  return trace;
}

void main() {
  late RecordingFeedback sink;
  setUp(() => sink = RecordingFeedback());

  HookItGame game(
    LevelDefinition level, {
    bool feedback = true,
    bool still = false,
  }) =>
      HookItGame(level: level, feedback: feedback ? sink : null)
        ..presentation = GamePresentation(reduceMotion: still);

  testWithGame(
    'a hard landing sounds, shakes, freezes and squashes',
    () => game(_drop),
    (game) async {
      await game.ready();
      final ball = game.entities.payloads['p1']!;
      var (shook, froze, squashed, dusty) = (false, false, false, false);
      for (var i = 0; i < 120; i++) {
        game.update(1 / 60);
        shook = shook || game.shakeOffset.value != Offset.zero;
        froze = froze || game.hitStop.isHolding;
        squashed = squashed || ball.squash.isActive;
        dusty = dusty || game.world.children.any((c) => c is BurstEffect);
      }
      expect(sink.played, contains(Sfx.hitStone));
      expect(sink.pulses, contains(HapticPulse.medium));
      expect((shook, froze, squashed, dusty), (true, true, true, true));
    },
  );

  testWithGame(
    'reduce motion keeps the sound and drops the movement',
    () => game(_drop, still: true),
    (game) async {
      await game.ready();
      for (var i = 0; i < 120; i++) {
        game.update(1 / 60);
        expect(game.shakeOffset.value, Offset.zero);
        expect(game.hitStop.isHolding, isFalse);
        expect(game.entities.payloads['p1']!.squash.isActive, isFalse);
        expect(game.world.children.whereType<BurstEffect>(), isEmpty);
      }
      expect(sink.played, contains(Sfx.hitStone));
    },
  );

  testWithGame('a barrel booms', () => game(_blast), (game) async {
    await game.ready();
    _trace(game, ticks: 90);
    expect(sink.played, contains(Sfx.boom));
    expect(sink.pulses, contains(HapticPulse.heavy));
  });

  // The whole point of listening only: the same commands play out the same,
  // hit-stop and all.
  for (final id in ['w1_006', 'w1_018', 'w2_008', 'w3_001']) {
    test('$id plays out the same with feedback', () async {
      final world = id.split('_').first;
      final level = loadLevelFile('assets/levels/$world/$id.json');
      final solution = Solution.fromJson(
        jsonDecode(
          File('assets/solutions/$world/$id.solution.json').readAsStringSync(),
        ),
      );
      final traces = <List<String>>[];
      for (final feedback in [false, true]) {
        final played = game(level, feedback: feedback);
        await initializeGame(() => played);
        await played.ready();
        solution.commands.forEach(played.enqueue);
        traces.add(_trace(played, ticks: solution.expectation.maxTick));
        expect(played.rules.status, isA<Won>());
        await played.destroy();
      }
      expect(traces[1], traces[0]);
      expect(sink.played, containsAll([Sfx.fire, Sfx.attach, Sfx.win]));
      // Whatever loops has stopped.
      expect(sink.loops.where((l) => l.$2), hasLength(sink.loops.length ~/ 2));
    });
  }

  test('the material picks the sound', () {
    Sfx sound(PayloadKind kind, SolidMaterial? on) =>
        FeedbackDirector.impactSound(kind, on);
    expect(sound(PayloadKind.ironBall, SolidMaterial.wood), Sfx.hitWood);
    expect(sound(PayloadKind.ironBall, SolidMaterial.rubber), Sfx.hitRubber);
    expect(sound(PayloadKind.ironBall, null), Sfx.hitMetal);
    expect(sound(PayloadKind.woodBox, SolidMaterial.metal), Sfx.hitWood);
    expect(sound(PayloadKind.rubberBall, SolidMaterial.stone), Sfx.hitRubber);
  });
}
