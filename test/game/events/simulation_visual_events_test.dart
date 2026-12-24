import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';

import '../level_fixtures.dart';

/// A level running headless under [SimulationRules], optionally with a
/// visual event listener that records what it hears and when.
class _Sim {
  _Sim(LevelDefinition def, {bool listen = true}) : world = LevelWorld() {
    final entities = const LevelFactory().build(
      def,
      world,
      addComponents: false,
    );
    rules = SimulationRules(entities: entities, world: world);
    world.rules = rules;
    if (listen) {
      rules.visualEvents.addListener((e) => heard.add((world.clock.tick, e)));
    }
  }

  final LevelWorld world;
  late final SimulationRules rules;

  /// Each event with the clock tick at delivery (still the event's tick:
  /// the clock advances after `postStep`).
  final List<(int, VisualEvent)> heard = [];

  Iterable<VisualEvent> get events => heard.map((h) => h.$2);

  void run(int ticks) {
    for (var i = 0; i < ticks; i++) {
      world.stepOneTick();
    }
  }

  void dispose() => world.destroyPhysics();
}

Map<String, Object?> _payload(String id, double x, double y) => {
  'id': id,
  'kind': 'rubberBall',
  'position': [x, y],
};

const double _up = -math.pi / 2;

void main() {
  setUpAll(initializeForge2D);

  test('fire, attach and release arrive at the end of their ticks', () {
    final sim = _Sim(
      testLevel(payloads: [_payload('p1', 0.5, 12)], gravity: [0, 0]),
    );
    addTearDown(sim.dispose);
    sim.rules
      ..enqueue(FireCommand(1, quantiseAngle(_up)))
      ..enqueue(const ReleaseCommand(40));
    sim.run(45);

    expect(sim.events.map((e) => e.runtimeType), [
      HookFired,
      HookAttached,
      RopeReleased,
    ]);
    for (final (clock, event) in sim.heard) {
      expect(event.tick, clock);
    }
    expect(sim.heard.first.$1, 1);
    expect(sim.heard.last.$1, 40);
    final attached = sim.events.whereType<HookAttached>().single;
    expect(attached.endB, const EntityRef(EntityKind.payload, 'p1'));
    expect(sim.rules.visualEvents.pending, isEmpty);
  });

  test('spikes cut the rope with RopeCut', () {
    final sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 0.5, 12)],
        hazards: [
          {
            'id': 'h1',
            'kind': 'spikes',
            'position': [0.5, 15],
            'size': [2, 0.4],
          },
        ],
      ),
    );
    addTearDown(sim.dispose);
    sim.rules.enqueue(FireCommand(1, quantiseAngle(_up)));
    sim.run(120);
    expect(sim.events.whereType<RopeCut>(), hasLength(1));
  });

  test('a landing gives PayloadHit, pointing into the floor', () {
    final sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 5, 12)],
        solids: [
          {
            'id': 'floor',
            'type': 'box',
            'position': [5, 17],
            'size': [8, 1],
          },
        ],
      ),
    );
    addTearDown(sim.dispose);
    sim.run(90);
    final hit = sim.events.whereType<PayloadHit>().first;
    expect(hit.payloadId, 'p1');
    expect(hit.other, const EntityRef(EntityKind.solid, 'floor'));
    expect(hit.speed, greaterThan(5));
    expect(hit.x, closeTo(5, 0.1));
    expect(hit.y, closeTo(16.5, 0.1));
    expect(hit.angleRad, closeTo(math.pi / 2, 0.01));
  });

  test('a payload lost to spikes gives PayloadRemoved, then AttemptEnded', () {
    final sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 5, 14)],
        targets: [
          {
            'id': 't1',
            'kind': 'pad',
            'position': [8, 5],
            'size': [2, 1],
            'accepts': ['p1'],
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
      ),
    );
    addTearDown(sim.dispose);
    sim.run(120);
    final lost = sim.events.whereType<PayloadRemoved>().single;
    expect(lost.how, PayloadEnd.destroyed);
    expect(lost.x, closeTo(5, 0.1));
    expect(lost.y, inExclusiveRange(16, 17));
    expect(sim.events.whereType<AttemptEnded>().single.won, isFalse);
  });

  test('a collected gear gives GearPickedUp', () {
    final sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 5, 12)],
        gears: [
          {
            'id': 'g1',
            'position': [5, 14],
          },
        ],
      ),
    );
    addTearDown(sim.dispose);
    sim.run(90);
    expect(sim.events.whereType<GearPickedUp>().single.gearId, 'g1');
  });

  // Events are a side channel: listening must not change a single bit of
  // the simulation.
  final levels =
      Directory('assets/levels/w1')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
          .toList()
        ..sort();
  for (final id in levels) {
    final solutionFile = File('assets/solutions/w1/$id.solution.json');
    if (!solutionFile.existsSync()) continue;
    test('$id plays out the same with and without a listener', () {
      final level = loadLevelFile('assets/levels/w1/$id.json');
      final solution = Solution.fromJson(
        jsonDecode(solutionFile.readAsStringSync()),
      );
      List<Object?> play({required bool listen}) {
        final sim = _Sim(level, listen: listen);
        try {
          solution.commands.forEach(sim.rules.enqueue);
          sim.run(solution.expectation.maxTick);
          if (listen) {
            expect(
              sim.events.whereType<HookFired>(),
              hasLength(sim.rules.moves),
            );
          }
          return [
            sim.rules.status,
            sim.rules.endTick,
            sim.rules.moves,
            sim.rules.gears,
            sim.rules.ropeState,
            for (final p in sim.rules.entities.payloads.values)
              if (p.body.isValid) ...[
                p.body.position.x,
                p.body.position.y,
                p.body.angle,
              ],
          ];
        } finally {
          sim.dispose();
        }
      }

      expect(play(listen: true), play(listen: false));
    });
  }
}
