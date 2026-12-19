import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/targets/target_component.dart';
import 'package:hook_it/game/components/targets/target_markers.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

class _Game extends Forge2DGame<LevelWorld> {
  _Game() : super(world: LevelWorld(), metersToPixels: 1);
}

void _renderOnce(Forge2DGame game) {
  final recorder = PictureRecorder();
  game.render(Canvas(recorder));
  recorder.endRecording().dispose();
}

/// Position, angle, velocities and shape setup of [body], to compare.
List<Object> _snapshot(Body body) => [
  body.position.x,
  body.position.y,
  body.angle,
  body.linearVelocity.x,
  body.linearVelocity.y,
  body.angularVelocity,
  body.isAwake,
  body.shapes.length,
  for (final s in body.shapes) ...[
    s.isSensor,
    s.filter.categoryBits,
    s.filter.maskBits,
  ],
];

void main() {
  TargetDef def(List<String> accepts) => TargetDef(
    id: 't1',
    kind: TargetKind.basket,
    position: const Vec2(5, 10),
    size: const Vec2(2, 1.6),
    accepts: accepts,
  );

  testWithGame<_Game>('rendering markers does not touch bodies', _Game.new, (
    game,
  ) async {
    final payload = PayloadComponent(
      id: 'p1',
      kind: PayloadKind.woodBox,
      position: Vector2(5, 5),
    );
    final target = TargetComponent(def(const ['p1', 'tag:iron']));
    await game.world.ensureAddAll([payload, target]);
    final bodies = [payload.body, target.body];
    final before = bodies.map(_snapshot).toList();

    for (var i = 0; i < 3; i++) {
      _renderOnce(game);
    }

    expect(target.markers, const [
      PayloadKindMarker(PayloadKind.woodBox),
      TagMarker('iron'),
    ]);
    expect(bodies.map(_snapshot).toList(), before);
    game.world.destroyPhysics();
  });

  testWithGame<_Game>(
    'payload kinds passed in are used without looking at siblings',
    _Game.new,
    (game) async {
      final target = TargetComponent(
        def(const ['p9']),
        payloadKinds: const {'p9': PayloadKind.balloon},
      );
      await game.world.ensureAdd(target);
      _renderOnce(game);
      expect(target.markers, const [PayloadKindMarker(PayloadKind.balloon)]);
      game.world.destroyPhysics();
    },
  );

  testWithGame<_Game>('every payload kind glyph draws', _Game.new, (
    game,
  ) async {
    final target = TargetComponent(
      def([for (final k in PayloadKind.values) k.name, 'tag:x', 'ghost']),
      payloadKinds: {for (final k in PayloadKind.values) k.name: k},
    );
    await game.world.ensureAdd(target);
    _renderOnce(game);
    expect(target.markers, hasLength(PayloadKind.values.length + 2));
    game.world.destroyPhysics();
  });

  testWithGame<_Game>('empty accepts draws no markers', _Game.new, (
    game,
  ) async {
    final target = TargetComponent(def(const []));
    await game.world.ensureAdd(target);
    _renderOnce(game);
    expect(target.markers, isEmpty);
    game.world.destroyPhysics();
  });
}
