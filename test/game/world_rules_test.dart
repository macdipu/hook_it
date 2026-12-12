import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/simulation/contact_log.dart';
import 'package:hook_it/simulation/entity_ref.dart';

import 'level_fixtures.dart';

const Map<String, Object?> floor = {
  'id': 'floor',
  'type': 'box',
  'position': [5, 17.5],
  'size': [10, 0.6],
};

Map<String, Object?> payload(
  String id,
  String kind,
  double x,
  double y, {
  List<String> tags = const [],
}) => {
  'id': id,
  'kind': kind,
  'position': [x, y],
  'tags': tags,
};

Map<String, Object?> gate({String id = 'gate1'}) => {
  'id': id,
  'kind': 'gate',
  'position': [7, 13.5],
  'size': [0.3, 2.5],
  'openOffset': [0, -2.6],
  'speed': 3.0,
};

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  test('spikes destroy a payload in postStep and report it once', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'rubberBall', 5, 14)],
        hazards: [
          {
            'id': 'h1',
            'kind': 'spikes',
            'position': [5, 16.9],
            'size': [3, 0.4],
          },
        ],
        solids: [floor],
      ),
    );
    final body = level.entities.payloads['p1']!.body;
    final reports = level.run(90);
    final hits = reports.where((r) => r.destroyed.contains('p1')).toList();
    expect(hits, hasLength(1));
    expect(
      hits.single.events.whereType<SensorEntered>().single.a,
      const EntityRef(EntityKind.hazard, 'h1'),
    );
    expect(body.isValid, isFalse);
    expect(level.rules.isAlive('p1'), isFalse);
    expect(level.rules.lostPayloads, {'p1'});
  });

  test('a payload passing through a gear collects it', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'rubberBall', 5, 10)],
        gears: [
          {
            'id': 'g1',
            'position': [5, 12],
          },
        ],
      ),
    );
    final gearBody = level.entities.gears['g1']!.body;
    final reports = level.run(60);
    expect(reports.expand((r) => r.gearsCollected), ['g1']);
    expect(level.rules.collectedGears, {'g1'});
    expect(gearBody.isValid, isFalse);
    expect(level.rules.isAlive('p1'), isTrue);
  });

  test('a payload resting in an accepting target is reported', () {
    level = BuiltLevel(
      testLevel(
        payloads: [
          payload('p1', 'rubberBall', 5, 16.8),
          payload('p2', 'rubberBall', 5.6, 16.8),
        ],
        targets: [
          {
            'id': 't1',
            'kind': 'basket',
            'position': [5.3, 16.7],
            'size': [2, 1],
            'accepts': ['p1'],
          },
        ],
        solids: [floor],
      ),
    );
    final last = level.run(90).last;
    final hit = last.inTargets.single;
    expect(hit.payloadId, 'p1');
    expect(hit.targetId, 't1');
    expect(hit.speed, lessThan(kSettleSpeed));
  });

  test('tag accepts match payload tags', () {
    level = BuiltLevel(
      testLevel(
        payloads: [
          payload('p2', 'ironBall', 5, 16.8, tags: ['heavy']),
        ],
        targets: [
          {
            'id': 't1',
            'kind': 'pad',
            'position': [5, 16.7],
            'size': [2, 1],
            'accepts': ['tag:heavy'],
          },
        ],
        solids: [floor],
      ),
    );
    expect(level.run(30).last.inTargets.single.payloadId, 'p2');
  });

  test('water slows a falling payload', () {
    double fallSpeed({required bool water}) {
      final l = BuiltLevel(
        testLevel(
          payloads: [payload('p1', 'rubberBall', 5, 8)],
          zones: [
            if (water)
              {
                'id': 'w1',
                'kind': 'water',
                'position': [5, 12],
                'size': [10, 6],
              },
          ],
        ),
      )..run(60);
      final v = l.entities.payloads['p1']!.body.linearVelocity.y;
      l.dispose();
      return v;
    }

    level = BuiltLevel(testLevel());
    final dry = fallSpeed(water: false);
    final wet = fallSpeed(water: true);
    expect(wet, lessThan(dry * 0.5));
  });

  test('wood floats up in water', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'woodBox', 5, 14)],
        zones: [
          {
            'id': 'w1',
            'kind': 'water',
            'position': [5, 12],
            'size': [10, 6],
          },
        ],
      ),
    )..run(60);
    expect(level.entities.payloads['p1']!.body.position.y, lessThan(14));
  });

  test('wind pushes a payload along its direction', () {
    level = BuiltLevel(
      testLevel(
        gravity: [0, 0],
        payloads: [payload('p1', 'rubberBall', 5, 8)],
        zones: [
          {
            'id': 'wind1',
            'kind': 'wind',
            'position': [5, 8],
            'size': [8, 4],
            'direction': 0,
            'strength': 6,
          },
        ],
      ),
    )..run(30);
    final p = level.entities.payloads['p1']!.body.position;
    // x = ½ a t² = ½ · 6 · 0.5² = 0.75 m.
    expect(p.x - 5, closeTo(0.75, 0.05));
    expect(p.y, closeTo(8, 1e-9));
  });

  test('low gravity scales the payload gravity while inside', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'rubberBall', 5, 8)],
        zones: [
          {
            'id': 'z1',
            'kind': 'lowGravity',
            'position': [5, 8],
            'size': [4, 4],
            'gravityScale': 0.2,
          },
        ],
      ),
    )..run(1);
    expect(
      level.entities.payloads['p1']!.body.gravityScale,
      closeTo(0.2, 1e-6),
    );
  });

  test('a lever reaching its trigger angle opens the linked gate', () {
    level = BuiltLevel(
      testLevel(
        gravity: [0, 0],
        mechanisms: [
          {
            'id': 'lever1',
            'kind': 'lever',
            'position': [3, 6],
            'handleLength': 1.2,
            'restAngle': -30,
            'triggerAngle': 30,
            'links': [
              {'targetId': 'gate1', 'action': 'open'},
            ],
          },
          gate(),
        ],
      ),
    );
    final lever = level.entities.mechanisms['lever1']! as LeverComponent;
    final gate1 = level.entities.mechanisms['gate1']! as GateComponent;

    // Left alone, the lever holds and the gate stays shut.
    level.run(10);
    expect(lever.fired, isFalse);
    expect(
      gate1.body.position.distanceTo(gate1.closedPosition),
      lessThan(1e-9),
    );

    var ticks = 0;
    while (!lever.fired && ticks < 120) {
      lever.body.angularVelocity = 4;
      level.run(1);
      ticks++;
    }
    expect(lever.fired, isTrue);
    expect(gate1.isOpen, isTrue);
    expect(lever.jointAngle, lessThanOrEqualTo(lever.triggerAngle + 0.01));

    // 2.6 m at 3 m/s is 52 ticks.
    level.run(60);
    expect(gate1.body.position.distanceTo(gate1.openPosition), lessThan(1e-4));
    expect(gate1.body.linearVelocity.length, 0);
  });

  test('a moving platform follows its path as a function of tick', () {
    level = BuiltLevel(
      testLevel(
        mechanisms: [
          {
            'id': 'plat',
            'kind': 'platform',
            'position': [2, 5],
            'size': [1.5, 0.3],
            'movement': {
              'path': [
                [2, 5],
                [8, 5],
              ],
              'period': 2.0,
            },
          },
        ],
        anchors: [
          {
            'id': 'a1',
            'position': [1, 3],
            'movement': {
              'path': [
                [1, 3],
                [1, 7],
              ],
              'period': 2.0,
              'mode': 'loop',
            },
          },
        ],
      ),
    );
    final platform = level.entities.mechanisms['plat']!.body;
    final anchor = level.entities.anchors['a1']!.body;
    expect(anchor.type, BodyType.kinematic);
    level.run(30); // half a second: a quarter of the cycle
    expect(platform.position.distanceTo(Vector2(5, 5)), lessThan(1e-4));
    // Loop over 8 m (there and back) in 2 s: 2 m after 0.5 s.
    expect(anchor.position.distanceTo(Vector2(1, 5)), lessThan(1e-4));
    level.run(30);
    expect(platform.position.distanceTo(Vector2(8, 5)), lessThan(1e-4));
  });

  test('a hard landing explodes a barrel and pushes neighbours', () {
    level = BuiltLevel(
      testLevel(
        payloads: [
          payload('b1', 'boomBarrel', 5, 10),
          payload('p1', 'ironBall', 6.3, 16.79),
        ],
        solids: [floor],
      ),
    );
    final ball = level.entities.payloads['p1']!.body;
    final reports = level.run(90);
    final blast = reports.where((r) => r.exploded.isNotEmpty).single;
    expect(blast.exploded, ['b1']);
    expect(blast.destroyed, contains('b1'));
    expect(level.rules.isAlive('p1'), isTrue);
    expect(ball.position.x, greaterThan(6.4));
  });

  test('a soft landing does not explode a barrel', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('b1', 'boomBarrel', 5, 16.5)],
        solids: [floor],
      ),
    );
    expect(level.run(60).every((r) => r.exploded.isEmpty), isTrue);
  });

  test('fire destroys flammables, ignites barrels and spares iron', () {
    level = BuiltLevel(
      testLevel(
        payloads: [
          payload('wood', 'woodBox', 2, 15),
          payload('iron', 'ironBall', 5, 15),
          payload('barrel', 'boomBarrel', 8, 15),
        ],
        hazards: [
          {
            'id': 'fire1',
            'kind': 'fire',
            'position': [5, 16.5],
            'size': [10, 0.8],
          },
        ],
        solids: [floor],
      ),
    );
    final reports = level.run(60);
    final destroyed = reports.expand((r) => r.destroyed).toSet();
    expect(destroyed, {'wood', 'barrel'});
    expect(reports.expand((r) => r.exploded), ['barrel']);
    expect(level.rules.isAlive('iron'), isTrue);
  });

  test('an electric barrier is live for onTicks of every period', () {
    level = BuiltLevel(
      testLevel(
        hazards: [
          {
            'id': 'e1',
            'kind': 'electric',
            'from': [2, 5],
            'to': [8, 5],
            'period': 1.0,
            'onTicks': 20,
          },
        ],
      ),
    );
    final barrier = level.entities.hazards['e1']!;
    final live = <bool>[];
    for (var i = 0; i < 70; i++) {
      level.run(1);
      live.add(barrier.isLive);
    }
    expect(live.sublist(0, 20).every((l) => l), isTrue);
    expect(live.sublist(20, 60).any((l) => l), isFalse);
    expect(live.sublist(60, 70).every((l) => l), isTrue);
    expect(barrier, isA<HazardComponent>());
  });

  test('a spring pad throws a landing payload up', () {
    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'rubberBall', 5, 13)],
        mechanisms: [
          {
            'id': 's1',
            'kind': 'spring',
            'position': [5, 16],
            'power': 3,
          },
        ],
      ),
    );
    final ball = level.entities.payloads['p1']!.body;
    var peakUp = 0.0;
    for (var i = 0; i < 60; i++) {
      level.run(1);
      if (-ball.linearVelocity.y > peakUp) peakUp = -ball.linearVelocity.y;
    }
    // A 0.38 kg ball gets 3 N·s: about 7.8 m/s on top of its bounce.
    expect(peakUp, greaterThan(6));
  });

  test('a button opens its gate only under enough mass', () {
    Map<String, Object?> button() => {
      'id': 'btn',
      'kind': 'button',
      'position': [5, 17],
      'size': [2, 0.4],
      'massThreshold': 3,
      'links': [
        {'targetId': 'gate1', 'action': 'open'},
      ],
    };

    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'rubberBall', 5, 16.5)],
        mechanisms: [button(), gate()],
        solids: [floor],
      ),
    )..run(30);
    expect(
      (level.entities.mechanisms['gate1']! as GateComponent).isOpen,
      isFalse,
    );
    level.dispose();

    level = BuiltLevel(
      testLevel(
        payloads: [payload('p1', 'ironBall', 5, 16.5)],
        mechanisms: [button(), gate()],
        solids: [floor],
      ),
    )..run(30);
    expect(
      (level.entities.mechanisms['gate1']! as GateComponent).isOpen,
      isTrue,
    );
  });

  test('a payload falling out of the world is reported and removed', () {
    level = BuiltLevel(
      testLevel(payloads: [payload('p1', 'rubberBall', 5, 17)]),
    );
    final reports = level.run(60);
    expect(reports.where((r) => r.outOfBounds.contains('p1')), hasLength(1));
    expect(level.rules.isAlive('p1'), isFalse);
  });

  test('two runs of the sandbox are bit-identical', () {
    List<double> run() {
      final l = BuiltLevel(loadLevelFile('assets/levels/sandbox.json'))
        ..run(300);
      final state = [
        for (final b in l.world.bodies) ...[
          b.position.x,
          b.position.y,
          b.angle,
          b.linearVelocity.x,
          b.linearVelocity.y,
        ],
      ];
      l.dispose();
      return state;
    }

    level = BuiltLevel(testLevel());
    expect(run(), run());
  });
}
