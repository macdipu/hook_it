import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';

const launcher = EntityRef(EntityKind.launcher, 'launcher');
const p1 = EntityRef(EntityKind.payload, 'p1');
const p2 = EntityRef(EntityKind.payload, 'p2');
const a1 = EntityRef(EntityKind.anchor, 'a1');
const a2 = EntityRef(EntityKind.anchor, 'a2');
const h1 = EntityRef(EntityKind.handle, 'h1');

const fire = FireCommand(1, -1.234);
const fire2 = FireCommand(2, 0.5);

const hitP1 = HitInfo(HitKind.payload, 'p1');
const hitP2 = HitInfo(HitKind.payload, 'p2');
const hitA1 = HitInfo(HitKind.anchor, 'a1');
const hitA2 = HitInfo(HitKind.anchor, 'a2');
const hitH1 = HitInfo(HitKind.handle, 'h1');
const hitSolid = HitInfo(HitKind.solid);

const tethered = RopeState(phase: RopePhase.tethered, endA: launcher, endB: p1);
const anchored = RopeState(phase: RopePhase.anchored, endA: a1, endB: p1);
const mechanism = RopeState(
  phase: RopePhase.mechanism,
  endA: launcher,
  endB: h1,
);

RopeStateMachine tetheredMachine() => RopeStateMachine()
  ..onCommand(fire)
  ..onHookHit(hitP1);

RopeStateMachine anchoredMachine() => tetheredMachine()
  ..onCommand(fire2)
  ..onHookHit(hitA1);

RopeStateMachine mechanismMachine() => RopeStateMachine()
  ..onCommand(fire)
  ..onHookHit(hitH1);

void expectTransition(
  RopeTransition t, {
  required RopeState from,
  required RopeState to,
  List<RopeEffect> effects = const [],
}) {
  expect(t.from, from, reason: 'from');
  expect(t.to, to, reason: 'to');
  expect(t.effects, effects, reason: 'effects');
}

void main() {
  group('RopeStateMachine', () {
    test('starts idle and uses the default launcher', () {
      final m = RopeStateMachine();
      expect(m.state, RopeState.idle);
      expect(m.launcher, launcher);
    });

    group('idle', () {
      test('Fire -> firing with CountMove and SpawnHook', () {
        final m = RopeStateMachine();
        final t = m.onCommand(fire);
        expectTransition(
          t,
          from: RopeState.idle,
          to: const RopeState(phase: RopePhase.firing),
          effects: const [CountMove(), SpawnHook(-1.234)],
        );
        expect(m.state.phase, RopePhase.firing);
      });

      test('aim, release, reel and hook events are ignored', () {
        final m = RopeStateMachine();
        expect(m.onCommand(const AimCommand(1, 0.3)).isNone, isTrue);
        expect(m.onCommand(const ReleaseCommand(1)).isNone, isTrue);
        expect(m.onCommand(const ReelStartCommand(1)).isNone, isTrue);
        expect(m.onCommand(const ReelStopCommand(1)).isNone, isTrue);
        expect(m.onHookHit(hitP1).isNone, isTrue);
        expect(m.onHookMissed().isNone, isTrue);
        expect(m.onRopeCut(CutReason.hazard).isNone, isTrue);
        expect(m.state, RopeState.idle);
      });
    });

    group('firing', () {
      late RopeStateMachine m;
      const firing = RopeState(phase: RopePhase.firing);
      setUp(() => m = RopeStateMachine()..onCommand(fire));

      test('hit payload -> tethered to the launcher', () {
        expectTransition(
          m.onHookHit(hitP1),
          from: firing,
          to: tethered,
          effects: const [DespawnHook(), CreateJoint(launcher, p1)],
        );
      });

      test('hit handle -> mechanism', () {
        expectTransition(
          m.onHookHit(hitH1),
          from: firing,
          to: mechanism,
          effects: const [DespawnHook(), CreateJoint(launcher, h1)],
        );
      });

      test('hit anchor -> idle with clink', () {
        expectTransition(
          m.onHookHit(hitA1),
          from: firing,
          to: RopeState.idle,
          effects: const [DespawnHook(), PlaySfx(kSfxClink)],
        );
      });

      test('hit solid -> idle with miss', () {
        expectTransition(
          m.onHookHit(hitSolid),
          from: firing,
          to: RopeState.idle,
          effects: const [DespawnHook(), PlaySfx(kSfxMiss)],
        );
      });

      test('max range -> idle with miss', () {
        expectTransition(
          m.onHookMissed(),
          from: firing,
          to: RopeState.idle,
          effects: const [DespawnHook(), PlaySfx(kSfxMiss)],
        );
      });

      test('Fire while firing is ignored', () {
        expect(m.onCommand(fire2).isNone, isTrue);
        expect(m.state, firing);
      });

      test('Release while firing is ignored', () {
        expect(m.onCommand(const ReleaseCommand(2)).isNone, isTrue);
        expect(m.state, firing);
      });

      test('reel while firing is ignored', () {
        expect(m.onCommand(const ReelStartCommand(2)).isNone, isTrue);
        expect(m.state.reeling, isFalse);
      });

      test('cut while firing is ignored', () {
        expect(m.onRopeCut(CutReason.hazard).isNone, isTrue);
      });

      test('a hit without an id throws', () {
        expect(
          () => m.onHookHit(const HitInfo(HitKind.payload)),
          throwsArgumentError,
        );
        expect(
          () => m.onHookHit(const HitInfo(HitKind.anchor)),
          throwsArgumentError,
        );
      });
    });

    group('tethered', () {
      late RopeStateMachine m;
      setUp(() => m = tetheredMachine());

      test('Fire -> retargeting, keeps the tether, counts a move', () {
        expectTransition(
          m.onCommand(fire2),
          from: tethered,
          to: tethered.copyWith(phase: RopePhase.retargeting),
          effects: const [CountMove(), SpawnHook(0.5)],
        );
        expect(m.state.isAttached, isTrue);
      });

      test('Release -> idle with DestroyJoint', () {
        expectTransition(
          m.onCommand(const ReleaseCommand(2)),
          from: tethered,
          to: RopeState.idle,
          effects: const [DestroyJoint()],
        );
      });

      test('cut (payload destroyed) -> idle with snap', () {
        expectTransition(
          m.onRopeCut(CutReason.payloadDestroyed),
          from: tethered,
          to: RopeState.idle,
          effects: const [DestroyJoint(), PlaySfx(kSfxSnap)],
        );
      });

      test('ReelStart / ReelStop toggle reeling', () {
        expectTransition(
          m.onCommand(const ReelStartCommand(2)),
          from: tethered,
          to: tethered.copyWith(reeling: true),
        );
        expect(m.onCommand(const ReelStartCommand(3)).isNone, isTrue);
        expectTransition(
          m.onCommand(const ReelStopCommand(4)),
          from: tethered.copyWith(reeling: true),
          to: tethered,
        );
        expect(m.onCommand(const ReelStopCommand(5)).isNone, isTrue);
      });

      test('Release resets reeling', () {
        m
          ..onCommand(const ReelStartCommand(2))
          ..onCommand(const ReleaseCommand(3));
        expect(m.state, RopeState.idle);
        expect(m.state.reeling, isFalse);
      });

      test('cut resets reeling', () {
        m
          ..onCommand(const ReelStartCommand(2))
          ..onRopeCut(CutReason.hazard);
        expect(m.state.reeling, isFalse);
      });

      test('stale hook events are ignored', () {
        expect(m.onHookHit(hitA1).isNone, isTrue);
        expect(m.onHookMissed().isNone, isTrue);
        expect(m.state, tethered);
      });
    });

    group('retargeting from tethered', () {
      late RopeStateMachine m;
      final retargeting = tethered.copyWith(phase: RopePhase.retargeting);
      setUp(() => m = tetheredMachine()..onCommand(fire2));

      test('hit anchor -> anchored, joint moves to the anchor', () {
        expectTransition(
          m.onHookHit(hitA1),
          from: retargeting,
          to: anchored,
          effects: const [DespawnHook(), DestroyJoint(), CreateJoint(a1, p1)],
        );
      });

      test('hit a different payload -> tethered to the new payload', () {
        expectTransition(
          m.onHookHit(hitP2),
          from: retargeting,
          to: tethered.copyWith(endB: p2),
          effects: const [
            DespawnHook(),
            DestroyJoint(),
            CreateJoint(launcher, p2),
          ],
        );
      });

      for (final (name, hit) in [
        ('current payload', hitP1),
        ('handle', hitH1),
        ('solid', hitSolid),
      ]) {
        test('hit $name -> back to tethered, move still counted', () {
          expectTransition(
            m.onHookHit(hit),
            from: retargeting,
            to: tethered,
            effects: const [DespawnHook()],
          );
        });
      }

      test('max range -> back to tethered (retarget miss keeps tether)', () {
        expectTransition(
          m.onHookMissed(),
          from: retargeting,
          to: tethered,
          effects: const [DespawnHook()],
        );
      });

      test('Release -> idle with DespawnHook and DestroyJoint', () {
        expectTransition(
          m.onCommand(const ReleaseCommand(3)),
          from: retargeting,
          to: RopeState.idle,
          effects: const [DespawnHook(), DestroyJoint()],
        );
      });

      test('cut -> idle with DespawnHook, DestroyJoint and snap', () {
        expectTransition(
          m.onRopeCut(CutReason.electricBarrier),
          from: retargeting,
          to: RopeState.idle,
          effects: const [DespawnHook(), DestroyJoint(), PlaySfx(kSfxSnap)],
        );
      });

      test('Fire while retargeting is ignored', () {
        expect(m.onCommand(const FireCommand(3, 0.1)).isNone, isTrue);
      });

      test('reeling can change while retargeting and stops on a hit', () {
        m.onCommand(const ReelStartCommand(3));
        expect(m.state.reeling, isTrue);
        m.onHookHit(hitA1);
        expect(m.state, anchored);
      });

      test('reeling survives a retarget miss', () {
        m
          ..onCommand(const ReelStartCommand(3))
          ..onHookMissed();
        expect(m.state, tethered.copyWith(reeling: true));
      });
    });

    test(
      'reeling started while tethered stops when a new payload is hooked',
      () {
        final m = tetheredMachine()
          ..onCommand(const ReelStartCommand(2))
          ..onCommand(fire2);
        expect(m.state.reeling, isTrue);
        m.onHookHit(hitP2);
        expect(m.state, tethered.copyWith(endB: p2));
      },
    );

    group('anchored', () {
      late RopeStateMachine m;
      setUp(() => m = anchoredMachine());

      test('Release -> idle with DestroyJoint', () {
        expectTransition(
          m.onCommand(const ReleaseCommand(3)),
          from: anchored,
          to: RopeState.idle,
          effects: const [DestroyJoint()],
        );
      });

      test('cut -> idle with snap', () {
        expectTransition(
          m.onRopeCut(CutReason.hazard),
          from: anchored,
          to: RopeState.idle,
          effects: const [DestroyJoint(), PlaySfx(kSfxSnap)],
        );
      });

      test('ReelStart -> reeling, ReelStop -> not reeling', () {
        expectTransition(
          m.onCommand(const ReelStartCommand(3)),
          from: anchored,
          to: anchored.copyWith(reeling: true),
        );
        expectTransition(
          m.onCommand(const ReelStopCommand(4)),
          from: anchored.copyWith(reeling: true),
          to: anchored,
        );
      });

      test('Fire -> retargeting, counts a move', () {
        expectTransition(
          m.onCommand(const FireCommand(3, 0.2)),
          from: anchored,
          to: anchored.copyWith(phase: RopePhase.retargeting),
          effects: const [CountMove(), SpawnHook(0.2)],
        );
      });

      test('retarget hit another anchor -> endA moves to it', () {
        m.onCommand(const FireCommand(3, 0.2));
        expectTransition(
          m.onHookHit(hitA2),
          from: anchored.copyWith(phase: RopePhase.retargeting),
          to: anchored.copyWith(endA: a2),
          effects: const [DespawnHook(), DestroyJoint(), CreateJoint(a2, p1)],
        );
      });

      test('retarget hit the same anchor is a miss', () {
        m.onCommand(const FireCommand(3, 0.2));
        expectTransition(
          m.onHookHit(hitA1),
          from: anchored.copyWith(phase: RopePhase.retargeting),
          to: anchored,
          effects: const [DespawnHook()],
        );
      });

      test('retarget hit another payload -> tethered to the launcher', () {
        m.onCommand(const FireCommand(3, 0.2));
        expectTransition(
          m.onHookHit(hitP2),
          from: anchored.copyWith(phase: RopePhase.retargeting),
          to: tethered.copyWith(endB: p2),
          effects: const [
            DespawnHook(),
            DestroyJoint(),
            CreateJoint(launcher, p2),
          ],
        );
      });

      test('retarget miss -> back to anchored', () {
        m.onCommand(const FireCommand(3, 0.2));
        expectTransition(
          m.onHookMissed(),
          from: anchored.copyWith(phase: RopePhase.retargeting),
          to: anchored,
          effects: const [DespawnHook()],
        );
      });
    });

    group('mechanism', () {
      late RopeStateMachine m;
      setUp(() => m = mechanismMachine());

      test('Release -> idle with DestroyJoint', () {
        expectTransition(
          m.onCommand(const ReleaseCommand(2)),
          from: mechanism,
          to: RopeState.idle,
          effects: const [DestroyJoint()],
        );
      });

      test('cut -> idle with snap', () {
        expectTransition(
          m.onRopeCut(CutReason.hazard),
          from: mechanism,
          to: RopeState.idle,
          effects: const [DestroyJoint(), PlaySfx(kSfxSnap)],
        );
      });

      test('ReelStart / ReelStop toggle reeling', () {
        m.onCommand(const ReelStartCommand(2));
        expect(m.state, mechanism.copyWith(reeling: true));
        m.onCommand(const ReelStopCommand(3));
        expect(m.state, mechanism);
      });

      test('Fire -> retargeting; hitting an anchor is a miss', () {
        expectTransition(
          m.onCommand(fire2),
          from: mechanism,
          to: mechanism.copyWith(phase: RopePhase.retargeting),
          effects: const [CountMove(), SpawnHook(0.5)],
        );
        expectTransition(
          m.onHookHit(hitA1),
          from: mechanism.copyWith(phase: RopePhase.retargeting),
          to: mechanism,
          effects: const [DespawnHook()],
        );
      });

      test('retarget hit a payload -> tethered to it', () {
        m
          ..onCommand(fire2)
          ..onHookHit(hitP1);
        expect(m.state, tethered);
      });

      test('retarget miss -> back to mechanism', () {
        m
          ..onCommand(fire2)
          ..onHookMissed();
        expect(m.state, mechanism);
      });
    });

    test('effects lists are unmodifiable', () {
      final t = RopeStateMachine().onCommand(fire);
      expect(() => t.effects.add(const DespawnHook()), throwsUnsupportedError);
    });

    test('reset returns to idle and forgets the return phase', () {
      final m = anchoredMachine()..reset();
      expect(m.state, RopeState.idle);
      m
        ..onCommand(fire)
        ..onHookHit(hitP1)
        ..onCommand(fire2)
        ..onHookMissed();
      expect(m.state, tethered);
    });

    test('uses a custom launcher ref', () {
      const custom = EntityRef(EntityKind.launcher, 'L');
      final m = RopeStateMachine(launcher: custom)..onCommand(fire);
      final t = m.onHookHit(hitP1);
      expect(t.effects, contains(const CreateJoint(custom, p1)));
      expect(m.state.endA, custom);
    });

    test('is deterministic: same events give the same transitions', () {
      List<String> run() {
        final m = RopeStateMachine();
        return [
          m.onCommand(fire),
          m.onHookHit(hitP1),
          m.onCommand(const ReelStartCommand(2)),
          m.onCommand(fire2),
          m.onHookHit(hitA1),
          m.onCommand(const FireCommand(3, 0.1)),
          m.onHookHit(hitP2),
          m.onCommand(const ReleaseCommand(4)),
        ].map((t) => t.toString()).toList();
      }

      expect(run(), run());
    });
  });
}
