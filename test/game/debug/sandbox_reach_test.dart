import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';

import '../level_fixtures.dart';

/// The sandbox exists to try the rope on a device, so the launcher must
/// have a straight, unblocked shot at several kinds of rope end.
void main() {
  late BuiltLevel level;

  setUp(() {
    // Let the payloads settle on the shelf first.
    level = BuiltLevel(loadLevelFile('assets/levels/sandbox.json'))..run(120);
  });
  tearDown(() => level.dispose());

  /// The entities the launcher hooks when aimed straight at each of
  /// [refs].
  Set<EntityRef> reachable(Iterable<EntityRef> refs) {
    final e = level.entities;
    final pivot = e.launcherPosition;
    final (:min, :max) = e.launcherAngles;
    final sweep = HookSweep(level.world.physicsWorld);
    return {
      for (final ref in refs)
        if (e.bodyOf(ref) case final body?)
          if (!isAimClamped(aimAngle(pivot, body.position), min, max))
            if (sweep
                    .trace(pivot, quantiseAngle(aimAngle(pivot, body.position)))
                    .snapTarget
                case final hit? when hit == ref)
              hit,
    };
  }

  test('the launcher can hook at least two payloads directly', () {
    final payloads = [
      for (final id in level.entities.payloadIds)
        EntityRef(EntityKind.payload, id),
    ];
    expect(reachable(payloads).length, greaterThanOrEqualTo(2));
  });

  test('the launcher can hook at least two anchors directly', () {
    final anchors = [
      for (final id in level.entities.anchors.keys)
        EntityRef(EntityKind.anchor, id),
    ];
    expect(reachable(anchors).length, greaterThanOrEqualTo(2));
  });

  test('the launcher can hook the lever handle directly', () {
    const handle = EntityRef(EntityKind.handle, 'lever1');
    expect(reachable([handle]), {handle});
  });

  test('the launcher can hook the branch tip directly', () {
    const tip = EntityRef(EntityKind.anchor, 'branch1');
    expect(reachable([tip]), {tip});
  });
}
