import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';

import 'level_fixtures.dart';

/// A level running under [SimulationRules], headless.
class _Sim {
  _Sim(LevelDefinition def) : world = LevelWorld() {
    final entities = const LevelFactory().build(
      def,
      world,
      addComponents: false,
    );
    rules = SimulationRules(
      entities: entities,
      world: world,
      onEvent: events.add,
    );
    world.rules = rules;
  }

  final LevelWorld world;
  late final SimulationRules rules;
  final List<GameEvent> events = [];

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

  late _Sim sim;
  tearDown(() => sim.dispose());

  test('a fire tethers the payload, counts a move and is logged', () {
    sim = _Sim(testLevel(payloads: [_payload('p1', 0.5, 12)], gravity: [0, 0]));
    final fire = FireCommand(1, quantiseAngle(_up));
    expect(sim.rules.enqueue(fire), isTrue);
    sim.run(30);

    expect(sim.rules.ropeState.phase, RopePhase.tethered);
    expect(sim.rules.rope.isAttached, isTrue);
    expect(sim.rules.moves, 1);
    expect(sim.rules.log.commands, [fire]);
    expect(sim.events.whereType<MoveMade>().single.moves, 1);
    expect(sim.events.whereType<RopeChanged>().map((e) => e.phase), [
      RopePhase.firing,
      RopePhase.tethered,
    ]);
  });

  test('commands the rope ignores are not logged', () {
    sim = _Sim(testLevel(payloads: [_payload('p1', 0.5, 12)], gravity: [0, 0]));
    sim.rules
      ..enqueue(const ReleaseCommand(1))
      ..enqueue(const ReelStartCommand(2))
      ..enqueue(const AimCommand(3, 0.1));
    sim.run(5);
    expect(sim.rules.log.commands, isEmpty);
    expect(sim.events, isEmpty);
  });

  test('reel start and release while tethered are logged in order', () {
    sim = _Sim(testLevel(payloads: [_payload('p1', 0.5, 12)], gravity: [0, 0]));
    final fire = FireCommand(1, quantiseAngle(_up));
    sim.rules
      ..enqueue(fire)
      ..enqueue(const ReelStartCommand(20))
      ..enqueue(const ReleaseCommand(40));
    sim.run(45);
    expect(sim.rules.log.commands, [
      fire,
      const ReelStartCommand(20),
      const ReleaseCommand(40),
    ]);
    expect(sim.rules.ropeState.phase, RopePhase.idle);
    expect(sim.rules.rope.isAttached, isFalse);
  });

  test('a required payload on spikes fails the attempt and cuts the rope', () {
    sim = _Sim(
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
    sim.rules.enqueue(FireCommand(1, quantiseAngle(_up)));
    sim.run(120);

    expect(
      sim.rules.status,
      const Failed(FailReason.requiredPayloadDestroyed, 'p1'),
    );
    expect(sim.rules.endTick, isNotNull);
    expect(sim.rules.ropeState.phase, RopePhase.idle);
    final lost = sim.events.whereType<PayloadLost>().single;
    expect(lost.payloadId, 'p1');
    expect(sim.events.whereType<LevelFailed>().single.payloadId, 'p1');
    expect(sim.events.whereType<RopeChanged>().last.phase, RopePhase.idle);
    // Rope cut comes before the fail event.
    expect(
      sim.events.indexOf(sim.events.whereType<RopeChanged>().last),
      lessThan(sim.events.indexOf(sim.events.whereType<LevelFailed>().single)),
    );
  });

  test('commands after the attempt ended are dropped', () {
    sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 5, 14)],
        hazards: [
          {
            'id': 'h1',
            'kind': 'spikes',
            'position': [5, 17],
            'size': [3, 0.4],
          },
        ],
      ),
    )..run(90);
    expect(sim.rules.status, isA<Failed>());
    sim.rules.enqueue(FireCommand(sim.world.clock.tick, quantiseAngle(_up)));
    sim.run(5);
    expect(sim.rules.log.commands, isEmpty);
    expect(sim.rules.moves, 0);
  });

  test('a payload passing a gear collects it', () {
    sim = _Sim(
      testLevel(
        payloads: [_payload('p1', 5, 12)],
        solids: [
          {
            'id': 'floor',
            'type': 'box',
            'position': [5, 17.5],
            'size': [10, 0.6],
          },
        ],
        gears: [
          {
            'id': 'g1',
            'position': [5, 14],
          },
        ],
      ),
    )..run(90);
    expect(sim.rules.gears, 1);
    final collected = sim.events.whereType<GearCollected>().single;
    expect((collected.collected, collected.total), (1, 1));
  });

  test("w1_002's solution wins with LevelWon after the deliveries settle", () {
    final level = loadLevelFile('assets/levels/w1/w1_002.json');
    final solution = Solution.fromJson(
      jsonDecode(
        File('assets/solutions/w1/w1_002.solution.json').readAsStringSync(),
      ),
    );
    sim = _Sim(level);
    solution.commands.forEach(sim.rules.enqueue);
    sim.run(solution.expectation.maxTick);

    expect(sim.rules.status, isA<Won>());
    final won = sim.events.whereType<LevelWon>().single;
    expect(won.moves, solution.expectation.moves);
    expect(won.gears, sim.rules.gears);
    expect(won.tick, sim.rules.endTick);
    expect(sim.rules.log.commands, solution.commands);
  });

  test('a lever held by a reeling rope stops at its trigger limit', () {
    const limitSlop = 0.02;
    sim = _Sim(loadLevelFile('assets/levels/w1/w1_006.json'));
    final lever = sim.rules.entities.mechanisms['lever1']! as LeverComponent;
    final pivot = lever.def.position.vector;
    sim.rules
      ..enqueue(const FireCommand(10, -0.105))
      ..enqueue(const ReelStartCommand(30));
    // Keep reeling for 4 s, long after the trigger (~tick 60).
    for (var tick = 0; tick < 240; tick++) {
      sim.run(1);
      expect(
        lever.jointAngle,
        lessThanOrEqualTo(lever.triggerAngle + limitSlop),
        reason: 'tick $tick',
      );
      expect(
        lever.body.position.distanceTo(pivot),
        closeTo(lever.def.handleLength, 0.05),
        reason: 'tick $tick',
      );
    }
    expect(lever.fired, isTrue);
    expect(sim.rules.ropeState.reeling, isTrue);
    expect(lever.body.angularVelocity.abs(), lessThan(0.1));
  });
}
