import 'dart:math' as math;

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/debug/composite_rules.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/rope_state.dart';

import '../level_fixtures.dart';

void main() {
  FlameTester(() => SandboxGame(loadLevelFile('assets/levels/sandbox.json')))
    ..testGameWidget(
      'builds sandbox.json: one payload of each kind and three anchors',
      setUp: (game, _) => game.ready(),
      verify: (game, _) async {
        final payloads = game.world.children.whereType<PayloadComponent>();
        expect(payloads.map((p) => p.kind).toSet(), PayloadKind.values.toSet());
        expect(payloads, hasLength(PayloadKind.values.length));
        expect(game.world.children.whereType<AnchorComponent>(), hasLength(3));
        expect(game.world.rules, isA<CompositeRules>());
        game.world.destroyPhysics();
      },
    )
    ..testGameWidget(
      'balloon rises and the others fall',
      setUp: (game, _) => game.ready(),
      verify: (game, _) async {
        final byKind = {
          for (final p in game.entities.payloads.values) p.kind: p,
        };
        final startY = {
          for (final e in byKind.entries) e.key: e.value.body.position.y,
        };
        for (var i = 0; i < 30; i++) {
          game.world.stepOneTick();
        }
        expect(
          byKind[PayloadKind.balloon]!.body.position.y,
          lessThan(startY[PayloadKind.balloon]!),
        );
        expect(
          byKind[PayloadKind.ironBall]!.body.position.y,
          greaterThan(startY[PayloadKind.ironBall]!),
        );
        game.world.destroyPhysics();
      },
    )
    ..testGameWidget(
      'the hook flies through the composed rules and counts a move',
      setUp: (game, _) => game.ready(),
      verify: (game, _) async {
        // Straight up from the launcher: nothing is in the way, so the hook
        // flies out of range (12 m in 24 ticks) and misses.
        game.rules.enqueue(FireCommand(1, quantiseAngle(-math.pi / 2)));
        game.world
          ..stepOneTick()
          ..stepOneTick();
        expect(game.ropeRules.state.phase, RopePhase.firing);
        for (var i = 0; i < 40; i++) {
          game.world.stepOneTick();
        }
        expect(game.ropeRules.state.phase, RopePhase.idle);
        expect(game.rules.moves, 1);
        game.world.destroyPhysics();
      },
    );
}
