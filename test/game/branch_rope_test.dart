import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';

import 'level_fixtures.dart';

/// The rope on a branch (ADR-0020): tether a ball resting on a shelf,
/// retarget to the branch tip, reel it up so it hangs from the tip.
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

  BranchComponent get branch =>
      rules.entities.mechanisms['br1']! as BranchComponent;

  void run(int ticks) {
    for (var i = 0; i < ticks; i++) {
      world.stepOneTick();
    }
  }

  void dispose() => world.destroyPhysics();
}

LevelDefinition _level({double? breakForce}) => testLevel(
  payloads: [
    {
      'id': 'p1',
      'kind': 'rubberBall',
      'position': [2.5, 13],
    },
  ],
  solids: [
    {
      'id': 'shelf',
      'type': 'box',
      'position': [3.0, 13.5],
      'size': [1.2, 0.3],
    },
  ],
  mechanisms: [
    {
      'id': 'br1',
      'kind': 'branch',
      'position': [6, 6],
      'length': 2,
      'angle': 180,
      'breakForce': ?breakForce,
    },
  ],
);

final Vector2 _launcher = Vector2(0.5, 17);

double _aimAt(double x, double y) =>
    quantiseAngle(aimAngle(_launcher, Vector2(x, y)));

/// Tethers p1 (tick 1), hangs it from the branch tip (tick 30) and reels
/// it in (tick 60).
_Sim _hangFromBranch({double? breakForce}) {
  final sim = _Sim(_level(breakForce: breakForce));
  sim.rules
    ..enqueue(FireCommand(1, _aimAt(2.5, 13)))
    ..enqueue(FireCommand(30, _aimAt(4, 6)))
    ..enqueue(const ReelStartCommand(60));
  return sim;
}

void main() {
  setUpAll(initializeForge2D);

  late _Sim sim;
  tearDown(() => sim.dispose());

  test('the rope hangs from the tip (anchored) and the load bends it', () {
    sim = _hangFromBranch()..run(55);
    final state = sim.rules.ropeState;
    expect(state.phase, RopePhase.anchored);
    expect(state.endA, const EntityRef(EntityKind.anchor, 'br1'));
    expect(state.endB, const EntityRef(EntityKind.payload, 'p1'));
    expect(sim.rules.rope.isAttached, isTrue);

    sim.run(240);
    final ball = sim.rules.entities.payloads['p1']!.body;
    expect(ball.position.y, lessThan(12.5), reason: 'lifted off the shelf');
    expect(sim.branch.bend.abs(), greaterThan(0.01));
    expect(sim.branch.isBroken, isFalse);
    expect(sim.rules.ropeState.phase, RopePhase.anchored);
  });

  test('snapping the branch cuts the rope; the ball falls free', () {
    sim = _hangFromBranch(breakForce: 2);
    var cutAt = -1;
    for (var i = 0; i < 400 && cutAt < 0; i++) {
      sim.run(1);
      if (sim.branch.isBroken) cutAt = sim.branch.brokenTick!;
    }
    expect(cutAt, greaterThan(30));
    expect(sim.rules.ropeState, RopeState.idle);
    expect(sim.rules.rope.isAttached, isFalse);
    expect(sim.events.whereType<RopeChanged>().last.phase, RopePhase.idle);
    // Only the fires count as moves.
    expect(sim.rules.moves, 2);
  });

  test('two runs with a snap are bit-identical', () {
    List<double> trace() {
      final s = _hangFromBranch(breakForce: 2);
      final ball = s.rules.entities.payloads['p1']!.body;
      final out = <double>[];
      for (var i = 0; i < 300; i++) {
        s.run(1);
        out
          ..add(ball.position.x)
          ..add(ball.position.y)
          ..add(s.branch.tip.x)
          ..add(s.branch.tip.y);
      }
      s.dispose();
      return out;
    }

    sim = _Sim(_level());
    expect(trace(), trace());
  });
}
