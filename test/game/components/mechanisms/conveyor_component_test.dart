import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/components/mechanisms/conveyor_component.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/entity_ref.dart';

import '../../level_fixtures.dart';

/// Payload `p1` of [kind] just above an 8 m belt with its top at y = 9.8.
LevelDefinition _level({
  double speed = 2,
  bool? running,
  String kind = 'woodBox',
  bool withBelt = true,
  List<Map<String, Object?>> mechanisms = const [],
  List<Map<String, Object?>> payloads = const [],
}) => testLevel(
  payloads: [
    {
      'id': 'p1',
      'kind': kind,
      'position': [5, 9.3],
    },
    ...payloads,
  ],
  mechanisms: [
    if (withBelt)
      {
        'id': 'belt1',
        'kind': 'conveyor',
        'position': [5, 10],
        'size': [8, 0.4],
        'speed': speed,
        'running': ?running,
      },
    ...mechanisms,
  ],
);

ConveyorComponent _beltOf(BuiltLevel l) =>
    l.entities.mechanisms['belt1']! as ConveyorComponent;

Body _payloadOf(BuiltLevel l) => l.entities.payloads['p1']!.body;

List<double> _trace(BuiltLevel l, int ticks) {
  final out = <double>[];
  final body = _payloadOf(l);
  for (var i = 0; i < ticks; i++) {
    l.run(1);
    final position = body.position;
    final velocity = body.linearVelocity;
    out.addAll([
      position.x,
      position.y,
      velocity.x,
      velocity.y,
      body.angle,
      body.angularVelocity,
    ]);
  }
  return out;
}

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  test('positive speed carries payloads toward +x, negative toward -x', () {
    for (final kind in ['woodBox', 'rubberBall', 'ironBall', 'iceBlock']) {
      for (final speed in [2.0, -2.0]) {
        final l = BuiltLevel(_level(speed: speed, kind: kind))..run(60);
        final moved = _payloadOf(l).position.x - 5;
        expect(moved * speed.sign, greaterThan(0.3), reason: '$kind $speed');
        l.dispose();
      }
    }
    level = BuiltLevel(_level());
  });

  test('a box ends up at the belt speed', () {
    level = BuiltLevel(_level())..run(60);
    expect(_payloadOf(level).linearVelocity.x, closeTo(2, 1e-3));
  });

  // Solutions recorded before the sign fix stay valid once the JSON speed is
  // negated: a belt at speed s equals the old belt (tangent speed = JSON
  // speed) at -s, bit for bit.
  test('a never-linked belt is bit-identical to the old belt at -speed', () {
    for (final kind in ['woodBox', 'rubberBall', 'ironBall', 'iceBlock']) {
      for (final speed in [1.5, -2.0]) {
        final now = BuiltLevel(_level(speed: speed, kind: kind));
        final old = BuiltLevel(_level(kind: kind, withBelt: false));
        const ref = EntityRef(EntityKind.mechanism, 'belt1');
        old.world
            .createBody(BodyDef(position: Vector2(5, 10), userData: ref))
            .createShape(
              Polygon.box(4, 0.2),
              ShapeDef(
                material: SurfaceMaterial(tangentSpeed: -speed),
                filter: Filter(
                  categoryBits: kCategoryMechanism,
                  maskBits: kMaskMechanism,
                ),
                userData: ref,
              ),
            );
        expect(_trace(now, 150), _trace(old, 150), reason: '$kind $speed');
        now.dispose();
        old.dispose();
      }
    }
    level = BuiltLevel(_level());
  });

  test('a never-linked belt keeps its shape', () {
    level = BuiltLevel(_level());
    final shape = _beltOf(level).body.shapes.single;
    level.run(120);
    expect(_beltOf(level).body.shapes.single, shape);
  });

  test('running: false is a plain box until started; the start wakes a '
      'sleeping payload', () {
    level = BuiltLevel(_level(running: false))..run(200);
    final box = _payloadOf(level);
    expect(box.position.x, closeTo(5, 1e-3));
    expect(box.isAwake, isFalse);
    _beltOf(level).applyLink(LinkAction.start);
    level.run(60);
    expect(box.linearVelocity.x, closeTo(2, 1e-3));
    expect(_beltOf(level).runningTicks, 60);
  });

  test('stop halts the payload without a bump; toggle restarts', () {
    level = BuiltLevel(_level())..run(60);
    final box = _payloadOf(level);
    final y = box.position.y;
    _beltOf(level).applyLink(LinkAction.stop);
    for (var i = 0; i < 60; i++) {
      level.run(1);
      expect(box.position.y, closeTo(y, 0.005));
    }
    expect(box.linearVelocity.x, closeTo(0, 1e-3));
    _beltOf(level).applyLink(LinkAction.toggle);
    level.run(60);
    expect(box.linearVelocity.x, closeTo(2, 1e-3));
  });

  test('stop and start in one tick change nothing; open and close are '
      'ignored', () {
    level = BuiltLevel(_level())..run(30);
    final belt = _beltOf(level);
    final shape = belt.body.shapes.single;
    belt
      ..applyLink(LinkAction.stop)
      ..applyLink(LinkAction.start)
      ..applyLink(LinkAction.close);
    level.run(1);
    expect(belt.running, isTrue);
    expect(belt.body.shapes.single, shape);
  });

  test('a button runs the belt only while it is pressed, '
      'deterministically', () {
    BuiltLevel build() => BuiltLevel(
      _level(
        running: false,
        payloads: const [
          {
            'id': 'p2',
            'kind': 'balloon',
            'position': [5, 6],
          },
        ],
        mechanisms: const [
          {
            'id': 'b1',
            'kind': 'button',
            'position': [5, 5],
            'size': [2, 0.4],
            'massThreshold': 0.01,
            'links': [
              {'targetId': 'belt1', 'action': 'start'},
            ],
          },
        ],
      ),
    );
    level = build();
    final states = <bool>[];
    for (var i = 0; i < 240; i++) {
      level.run(1);
      final running = _beltOf(level).running;
      if (states.isEmpty || states.last != running) states.add(running);
    }
    expect(states, [false, true, false]);
    final a = build();
    final b = build();
    expect(_trace(a, 240), _trace(b, 240));
    a.dispose();
    b.dispose();
  });
}
