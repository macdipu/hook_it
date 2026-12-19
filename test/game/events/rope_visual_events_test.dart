import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/events/rope_visual_events.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';

const _launcher = EntityRef(EntityKind.launcher, 'launcher');
const _p1 = EntityRef(EntityKind.payload, 'p1');
const _p2 = EntityRef(EntityKind.payload, 'p2');
const _a1 = EntityRef(EntityKind.anchor, 'a1');

/// A machine tethered to p1.
RopeStateMachine _tethered() {
  return RopeStateMachine()
    ..onCommand(const FireCommand(0, 1))
    ..onHookHit(const HitInfo(HitKind.payload, 'p1'));
}

void main() {
  test('a fire gives HookFired with its angle and tick', () {
    final t = RopeStateMachine().onCommand(const FireCommand(3, 0.5));
    final events = ropeVisualEvents(t, 3);
    expect(events, hasLength(1));
    expect(events.single, isA<HookFired>());
    final fired = events.single as HookFired;
    expect((fired.tick, fired.angleRad), (3, 0.5));
  });

  test('a hit from idle gives HookAttached with the rope ends', () {
    final m = RopeStateMachine()..onCommand(const FireCommand(0, 1));
    final events = ropeVisualEvents(
      m.onHookHit(const HitInfo(HitKind.payload, 'p1')),
      7,
    );
    final attached = events.single as HookAttached;
    expect((attached.tick, attached.endA, attached.endB), (7, _launcher, _p1));
  });

  test('a retarget to an anchor gives RopeRetargeted with both ends', () {
    final m = _tethered()..onCommand(const FireCommand(5, 1));
    final events = ropeVisualEvents(
      m.onHookHit(const HitInfo(HitKind.anchor, 'a1')),
      9,
    );
    final r = events.single as RopeRetargeted;
    expect((r.endA, r.endB), (_a1, _p1));
    expect((r.previousEndA, r.previousEndB), (_launcher, _p1));
  });

  test('a retarget to another payload gives RopeRetargeted', () {
    final m = _tethered()..onCommand(const FireCommand(5, 1));
    final r =
        ropeVisualEvents(
              m.onHookHit(const HitInfo(HitKind.payload, 'p2')),
              9,
            ).single
            as RopeRetargeted;
    expect((r.endA, r.endB), (_launcher, _p2));
  });

  test('a release gives RopeReleased with the old ends', () {
    final r =
        ropeVisualEvents(
              _tethered().onCommand(const ReleaseCommand(4)),
              4,
            ).single
            as RopeReleased;
    expect((r.endA, r.endB), (_launcher, _p1));
  });

  test('a release while retargeting gives only RopeReleased', () {
    final m = _tethered()..onCommand(const FireCommand(5, 1));
    expect(
      ropeVisualEvents(m.onCommand(const ReleaseCommand(6)), 6).single,
      isA<RopeReleased>(),
    );
  });

  test('a cut gives RopeCut with the old ends', () {
    final c =
        ropeVisualEvents(_tethered().onRopeCut(CutReason.hazard), 4).single
            as RopeCut;
    expect((c.endA, c.endB), (_launcher, _p1));
    expect(c.toString(), contains('RopeCut'));
  });

  test('misses give ShotMissed', () {
    final idle = RopeStateMachine()..onCommand(const FireCommand(0, 1));
    expect(ropeVisualEvents(idle.onHookMissed(), 2).single, isA<ShotMissed>());
    final clink = RopeStateMachine()..onCommand(const FireCommand(0, 1));
    expect(
      ropeVisualEvents(
        clink.onHookHit(const HitInfo(HitKind.anchor, 'a1')),
        2,
      ).single,
      isA<ShotMissed>(),
    );
    final retarget = _tethered()..onCommand(const FireCommand(5, 1));
    expect(
      ropeVisualEvents(retarget.onHookMissed(), 8).single,
      isA<ShotMissed>(),
    );
  });

  test('reeling gives nothing', () {
    expect(
      ropeVisualEvents(_tethered().onCommand(const ReelStartCommand(2)), 2),
      isEmpty,
    );
  });
}
