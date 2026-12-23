import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_effect_runner.dart';
import 'package:hook_it/game/debug/sandbox_rules.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';

void main() {
  setUpAll(initializeForge2D);

  group('SandboxRules (fire, tether, reel, retarget, release)', () {
    const launcher = EntityRef(EntityKind.launcher, 'L');
    const payload = EntityRef(EntityKind.payload, 'p1');
    const anchor = EntityRef(EntityKind.anchor, 'a1');

    late LevelWorld world;
    late SandboxRules rules;
    late RopeStateMachine ropeRules;
    late RopeController rope;
    late Map<EntityRef, Body> bodies;
    var broken = <String>[];
    final pivot = Vector2(5, 15);

    setUp(() {
      world = LevelWorld();
      broken = [];
      final physics = world.physicsWorld..gravity = Vector2.zero();
      bodies = {
        launcher: physics.createBody(BodyDef(position: pivot)),
        payload:
            physics.createBody(
                BodyDef(type: BodyType.dynamic, position: Vector2(5, 10)),
              )
              ..userData = payload
              ..createShape(Circle(radius: 0.35)),
        anchor: physics.createBody(BodyDef(position: Vector2(8, 15)))
          ..userData = anchor
          ..createShape(Circle(radius: 0.15), ShapeDef(isSensor: true)),
      };
      final hook = HookProjectile(HookSweep(physics));
      rope = RopeController(physics);
      ropeRules = RopeStateMachine(launcher: launcher);
      rules = SandboxRules(
        ropeRules: ropeRules,
        hook: hook,
        rope: rope,
        effects: RopeEffectRunner(
          rope: rope,
          hook: hook,
          launcherPivot: pivot,
          bodyOf: (ref) => bodies[ref],
        ),
        brokenBranches: () => broken,
      );
      world.rules = rules;
    });

    tearDown(() => world.destroyPhysics());

    void ticks(int n) {
      for (var i = 0; i < n; i++) {
        world.stepOneTick();
      }
    }

    test('the full loop', () {
      rules.enqueue(const FireCommand(1, -math.pi / 2));
      ticks(2);
      expect(ropeRules.state.phase, RopePhase.firing);
      ticks(15); // 4.65 m at 0.5 m per tick
      expect(ropeRules.state.phase, RopePhase.tethered);
      expect(rope.bodyA, bodies[launcher]);
      expect(rope.bodyB, bodies[payload]);
      expect(rope.maxLength, closeTo(5, 1e-3));
      expect(rules.moves, 1);

      final tick = world.clock.tick;
      rules
        ..enqueue(ReelStartCommand(tick + 1))
        ..enqueue(ReelStopCommand(tick + 31));
      ticks(40);
      expect(rope.maxLength, closeTo(5 - 30 * 4 / 60, 0.01));
      expect(rope.reeling, isFalse);

      // Retarget to the anchor at the right of the launcher.
      rules.enqueue(FireCommand(world.clock.tick + 1, 0));
      ticks(10);
      expect(ropeRules.state.phase, RopePhase.anchored);
      expect(rope.bodyA, bodies[anchor]);
      expect(rules.moves, 2);

      rules.enqueue(ReleaseCommand(world.clock.tick + 1));
      ticks(2);
      expect(ropeRules.state.phase, RopePhase.idle);
      expect(rope.isAttached, isFalse);
    });

    test('a miss returns to idle and still counts a move', () {
      rules.enqueue(const FireCommand(1, math.pi));
      ticks(30);
      expect(ropeRules.state.phase, RopePhase.idle);
      expect(rope.isAttached, isFalse);
      expect(rules.moves, 1);
    });

    test('destroying the payload cuts the rope', () {
      rules.enqueue(const FireCommand(1, -math.pi / 2));
      ticks(20);
      expect(ropeRules.state.phase, RopePhase.tethered);
      bodies[payload]!.destroy();
      ticks(1);
      expect(ropeRules.state.phase, RopePhase.idle);
    });

    test('a snapped branch the rope hangs from cuts the rope', () {
      rules.enqueue(const FireCommand(1, -math.pi / 2));
      ticks(20);
      rules.enqueue(FireCommand(world.clock.tick + 1, 0));
      ticks(10);
      expect(ropeRules.state.endA, anchor);
      broken = ['other'];
      ticks(1);
      expect(ropeRules.state.phase, RopePhase.anchored);
      // A branch tip is an anchor ref with the branch id.
      broken = [anchor.id];
      ticks(1);
      expect(ropeRules.state, RopeState.idle);
      expect(rope.isAttached, isFalse);
    });

    test('reset clears queue, rope and moves', () {
      rules
        ..enqueue(const FireCommand(1, -math.pi / 2))
        ..enqueue(const FireCommand(90, 0));
      ticks(20);
      rules.reset();
      ticks(100);
      expect(ropeRules.state, RopeState.idle);
      expect(rope.isAttached, isFalse);
      expect(rules.moves, 0);
    });
  });
}
