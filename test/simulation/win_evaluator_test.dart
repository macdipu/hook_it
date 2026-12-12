import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/simulation/win_evaluator.dart';
import 'package:hook_it/simulation/win_status.dart';

const double slow = kSettleSpeed / 2;

PayloadInTarget inT(String payload, String target, [double speed = slow]) =>
    PayloadInTarget(payloadId: payload, targetId: target, speed: speed);

/// Feeds [observations] for [ticks] ticks starting at [from]; returns the
/// last status.
WinStatus run(
  WinEvaluator e,
  int from,
  int ticks,
  List<PayloadInTarget> observations,
) {
  WinStatus status = const InProgress();
  for (var t = from; t < from + ticks; t++) {
    status = e.update(t, inTargets: observations);
  }
  return status;
}

void main() {
  group('WinEvaluator', () {
    test('uses kSettleTicks and kSettleSpeed by default', () {
      final e = WinEvaluator(const [], requiredPayloads: const {});
      expect(e.settleTicks, kSettleTicks);
      expect(e.settleSpeed, kSettleSpeed);
    });

    group('single delivery by id', () {
      late WinEvaluator e;
      setUp(
        () => e = WinEvaluator(
          const [DeliveryRequirement(targetId: 't1', payloadId: 'p1')],
          requiredPayloads: const {'p1'},
        ),
      );

      test('wins after settleTicks consecutive slow ticks', () {
        expect(
          run(e, 0, kSettleTicks - 1, [inT('p1', 't1')]),
          isA<InProgress>(),
        );
        expect(
          e.update(kSettleTicks - 1, inTargets: [inT('p1', 't1')]),
          const Won(kSettleTicks - 1),
        );
      });

      test('settle requires speed < kSettleSpeed', () {
        expect(
          run(e, 0, kSettleTicks * 2, [inT('p1', 't1', kSettleSpeed)]),
          isA<InProgress>(),
        );
      });

      test('speeding up resets the timer', () {
        run(e, 0, kSettleTicks - 1, [inT('p1', 't1')]);
        e.update(100, inTargets: [inT('p1', 't1', kSettleSpeed * 2)]);
        expect(
          run(e, 101, kSettleTicks - 1, [inT('p1', 't1')]),
          isA<InProgress>(),
        );
        expect(e.update(200, inTargets: [inT('p1', 't1')]), const Won(200));
      });

      test('leaving the target resets the timer', () {
        run(e, 0, kSettleTicks - 1, [inT('p1', 't1')]);
        e.update(50, inTargets: const []);
        expect(
          run(e, 51, kSettleTicks - 1, [inT('p1', 't1')]),
          isA<InProgress>(),
        );
      });

      test('the wrong payload or target does not count', () {
        expect(
          run(e, 0, kSettleTicks, [inT('p2', 't1'), inT('p1', 't2')]),
          isA<InProgress>(),
        );
      });

      test('a duplicate fast observation of a pair is not slow', () {
        expect(
          run(e, 0, kSettleTicks, [
            inT('p1', 't1'),
            inT('p1', 't1', kSettleSpeed),
          ]),
          isA<InProgress>(),
        );
      });

      test('stays Won until reset', () {
        run(e, 0, kSettleTicks, [inT('p1', 't1')]);
        expect(e.status, const Won(kSettleTicks - 1));
        expect(
          e.update(99, inTargets: const [], destroyed: const {'p1'}),
          const Won(kSettleTicks - 1),
        );
        e.reset();
        expect(e.status, const InProgress());
        expect(e.update(100, inTargets: [inT('p1', 't1')]), const InProgress());
      });
    });

    group('fail', () {
      late WinEvaluator e;
      setUp(
        () => e = WinEvaluator(
          const [DeliveryRequirement(targetId: 't1', tag: 'crate')],
          requiredPayloads: const {'p1', 'p2', 'p3'},
          payloadTags: const {
            'p1': {'crate'},
          },
        ),
      );

      test('out of bounds -> Failed', () {
        expect(
          e.update(5, inTargets: const [], outOfBounds: const {'p2'}),
          const Failed(FailReason.outOfBounds, 'p2'),
        );
      });

      test('destroyed required payload -> Failed', () {
        expect(
          e.update(5, inTargets: const [], destroyed: const {'p3'}),
          const Failed(FailReason.requiredPayloadDestroyed, 'p3'),
        );
      });

      test('destroyed wins over out of bounds; lowest id first', () {
        expect(
          e.update(
            5,
            inTargets: const [],
            destroyed: const {'p3', 'p2'},
            outOfBounds: const {'p1'},
          ),
          const Failed(FailReason.requiredPayloadDestroyed, 'p2'),
        );
      });

      test('losing a payload that is not required does not fail', () {
        expect(
          e.update(
            5,
            inTargets: const [],
            destroyed: const {'x'},
            outOfBounds: const {'y'},
          ),
          const InProgress(),
        );
      });

      test('a lost payload never counts as settled', () {
        final e2 = WinEvaluator(const [
          DeliveryRequirement(targetId: 't1', payloadId: 'x'),
        ], requiredPayloads: const {});
        for (var t = 0; t < kSettleTicks; t++) {
          expect(
            e2.update(t, inTargets: [inT('x', 't1')], destroyed: const {'x'}),
            const InProgress(),
          );
        }
      });

      test('fail check runs before the win check', () {
        run(e, 0, kSettleTicks - 1, [inT('p1', 't1')]);
        expect(
          e.update(
            kSettleTicks - 1,
            inTargets: [inT('p1', 't1')],
            outOfBounds: const {'p3'},
          ),
          const Failed(FailReason.outOfBounds, 'p3'),
        );
      });

      test('stays Failed until reset', () {
        e.update(1, inTargets: const [], destroyed: const {'p1'});
        expect(
          run(e, 2, kSettleTicks, [inT('p1', 't1')]),
          const Failed(FailReason.requiredPayloadDestroyed, 'p1'),
        );
        e.reset();
        expect(
          run(e, 0, kSettleTicks, [inT('p1', 't1')]),
          const Won(kSettleTicks - 1),
        );
      });
    });

    group('several deliveries', () {
      test('all must be settled at the same time', () {
        final e = WinEvaluator(
          const [
            DeliveryRequirement(targetId: 't1', payloadId: 'p1'),
            DeliveryRequirement(targetId: 't2', payloadId: 'p2'),
          ],
          requiredPayloads: const {'p1', 'p2'},
        );
        // p1 settles alone first.
        expect(run(e, 0, kSettleTicks, [inT('p1', 't1')]), isA<InProgress>());
        // p2 arrives; p1 leaves just before p2 settles.
        run(e, 100, kSettleTicks - 1, [inT('p1', 't1'), inT('p2', 't2')]);
        expect(e.update(200, inTargets: [inT('p2', 't2')]), const InProgress());
        // p1 returns; needs a full settle again.
        expect(
          run(e, 201, kSettleTicks - 1, [inT('p1', 't1'), inT('p2', 't2')]),
          isA<InProgress>(),
        );
        expect(
          e.update(300, inTargets: [inT('p1', 't1'), inT('p2', 't2')]),
          const Won(300),
        );
      });

      test('one payload cannot satisfy two tag requirements', () {
        final e = WinEvaluator(
          const [
            DeliveryRequirement(targetId: 't1', tag: 'crate'),
            DeliveryRequirement(targetId: 't1', tag: 'crate'),
          ],
          requiredPayloads: const {},
          payloadTags: const {
            'c1': {'crate'},
            'c2': {'crate'},
          },
        );
        expect(run(e, 0, kSettleTicks, [inT('c1', 't1')]), isA<InProgress>());
        expect(
          run(e, 100, kSettleTicks, [inT('c1', 't1'), inT('c2', 't1')]),
          const Won(100 + kSettleTicks - 1),
        );
      });

      test('matching finds an assignment when a greedy one would fail', () {
        // Greedy gives p1 to the tag requirement; only p1 fits the second.
        final e = WinEvaluator(
          const [
            DeliveryRequirement(targetId: 't1', tag: 'any'),
            DeliveryRequirement(targetId: 't1', payloadId: 'p1'),
          ],
          requiredPayloads: const {},
          payloadTags: const {
            'p1': {'any'},
            'p2': {'any'},
          },
        );
        expect(
          run(e, 0, kSettleTicks, [inT('p1', 't1'), inT('p2', 't1')]),
          const Won(kSettleTicks - 1),
        );
      });

      test('untagged payloads do not match tag requirements', () {
        final e = WinEvaluator(const [
          DeliveryRequirement(targetId: 't1', tag: 'crate'),
        ], requiredPayloads: const {});
        expect(run(e, 0, kSettleTicks, [inT('p1', 't1')]), isA<InProgress>());
      });
    });

    test('custom settleTicks', () {
      final e = WinEvaluator(
        const [DeliveryRequirement(targetId: 't1', payloadId: 'p1')],
        requiredPayloads: const {'p1'},
        settleTicks: 1,
      );
      expect(e.update(7, inTargets: [inT('p1', 't1')]), const Won(7));
    });

    test('no requirements never wins', () {
      final e = WinEvaluator(const [], requiredPayloads: const {});
      expect(run(e, 0, kSettleTicks * 2, const []), isA<InProgress>());
    });
  });
}
