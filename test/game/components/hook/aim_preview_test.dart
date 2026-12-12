import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

void main() {
  const p1 = EntityRef(EntityKind.payload, 'p1');
  const p2 = EntityRef(EntityKind.payload, 'p2');
  const launcher = EntityRef(EntityKind.launcher, 'launcher');
  const a1 = EntityRef(EntityKind.anchor, 'a1');
  const tethered = RopeState(
    phase: RopePhase.tethered,
    endA: launcher,
    endB: p1,
  );

  group('aimToneFor', () {
    test('red over the payload the rope holds', () {
      expect(aimToneFor(snapTarget: p1, rope: tethered), AimTone.heldPayload);
      expect(
        aimToneFor(
          snapTarget: p1,
          rope: const RopeState(phase: RopePhase.anchored, endA: a1, endB: p1),
        ),
        AimTone.heldPayload,
      );
    });

    test('normal over another payload, an anchor or nothing', () {
      expect(aimToneFor(snapTarget: p2, rope: tethered), AimTone.normal);
      expect(aimToneFor(snapTarget: a1, rope: tethered), AimTone.normal);
      expect(aimToneFor(snapTarget: null, rope: tethered), AimTone.normal);
    });

    test('normal when the rope holds nothing or is unknown', () {
      expect(aimToneFor(snapTarget: p1, rope: RopeState.idle), AimTone.normal);
      expect(aimToneFor(snapTarget: p1, rope: null), AimTone.normal);
      // A stale end on a rope that is not attached does not count.
      expect(
        aimToneFor(
          snapTarget: p1,
          rope: const RopeState(phase: RopePhase.firing, endB: p1),
        ),
        AimTone.normal,
      );
    });

    test('clamped wins over everything', () {
      expect(
        aimToneFor(snapTarget: p1, rope: tethered, clamped: true),
        AimTone.clamped,
      );
    });
  });
}
