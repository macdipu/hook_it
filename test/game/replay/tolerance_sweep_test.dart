import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/replay/tolerance_sweep.dart';
import 'package:hook_it/simulation/commands.dart';

void main() {
  group('contiguousWindow', () {
    test('stops at the first failure on each side', () {
      final w = contiguousWindow(
        (o) => o >= -3 && o <= 5,
        minOffset: -10,
        maxOffset: 10,
      );
      expect(w, const ToleranceWindow(low: -3, high: 5));
      expect(w.width, 9);
      expect(w.span, 8);
      expect(w.capped, isFalse);
    });

    test('ignores wins beyond a gap', () {
      final w = contiguousWindow(
        (o) => o != 2 && o != -2,
        minOffset: -10,
        maxOffset: 10,
      );
      expect(w, const ToleranceWindow(low: -1, high: 1));
    });

    test('marks sides that reach the limit as capped', () {
      final w = contiguousWindow((o) => o > -2, minOffset: -10, maxOffset: 4);
      expect(w, const ToleranceWindow(low: -1, high: 4, highCapped: true));
    });

    test('walks on the step grid', () {
      final probed = <int>[];
      final w = contiguousWindow(
        (o) {
          probed.add(o);
          return o.abs() < 12;
        },
        minOffset: -50,
        maxOffset: 50,
        step: 5,
      );
      expect(w, const ToleranceWindow(low: -10, high: 10));
      expect(probed, [0, 5, 10, 15, -5, -10, -15]);
    });

    test('is empty when the recorded value fails', () {
      final w = contiguousWindow((o) => o != 0, minOffset: -5, maxOffset: 5);
      expect(w.isEmpty, isTrue);
      expect(w.width, 0);
      expect(w.span, 0);
    });

    test('rejects a bad step or limits', () {
      expect(
        () =>
            contiguousWindow((_) => true, minOffset: 0, maxOffset: 1, step: 0),
        throwsArgumentError,
      );
      expect(
        () => contiguousWindow((_) => true, minOffset: 1, maxOffset: 2),
        throwsArgumentError,
      );
    });
  });

  group('shifting commands', () {
    const commands = <GameCommand>[
      FireCommand(10, 1.02),
      ReelStartCommand(60),
      ReleaseCommand(300),
    ];

    test('shiftCommand moves ticks and re-quantises fire angles', () {
      final fire = shiftCommand(commands[0], tickOffset: -3, angleSteps: 25);
      expect(fire, isA<FireCommand>());
      expect(fire.tick, 7);
      expect((fire as FireCommand).angleRad, closeTo(1.045, 1e-9));
      expect(
        shiftCommand(commands[2], tickOffset: 4, angleSteps: 9),
        const ReleaseCommand(304),
      );
    });

    test('withShiftedCommand changes only the given index', () {
      final shifted = withShiftedCommand(commands, 1, tickOffset: 5);
      expect(shifted, [commands[0], const ReelStartCommand(65), commands[2]]);
    });

    test('tickBounds keeps order and tick ≥ 0', () {
      expect(tickBounds(commands, 0, 120), (-10, 50));
      expect(tickBounds(commands, 1, 120), (-50, 120));
      expect(tickBounds(commands, 2, 120), (-120, 120));
      expect(tickBounds(commands, 2, 500), (-240, 500));
    });
  });

  group('sweepSolution', () {
    test('sweeps ticks for all commands and angles for fires', () {
      const commands = <GameCommand>[FireCommand(10, 1), ReleaseCommand(100)];
      // Wins while the fire stays within ±0.02 rad and ±4 ticks and the
      // release within -6..+8 ticks.
      bool wins(List<GameCommand> c) {
        final fire = c[0] as FireCommand;
        return (fire.angleRad - 1).abs() <= 0.0201 &&
            (fire.tick - 10).abs() <= 4 &&
            c[1].tick >= 94 &&
            c[1].tick <= 108;
      }

      final result = sweepSolution(
        commands,
        wins,
        limits: (maxTicks: 50, maxAngleSteps: 100, angleStep: 5),
      );
      expect(result, hasLength(2));
      expect(result[0].ticks, const ToleranceWindow(low: -4, high: 4));
      expect(result[0].angle, const ToleranceWindow(low: -20, high: 20));
      expect(result[0].angleWidthRad, closeTo(0.04, 1e-9));
      expect(result[1].ticks, const ToleranceWindow(low: -6, high: 8));
      expect(result[1].angle, isNull);
      expect(result[1].angleWidthRad, isNull);
      final tight = tightest(result);
      expect(tight.angleRad, closeTo(0.04, 1e-9));
      expect(tight.ticks, 9);
    });

    test('flags windows bound by a neighbouring command', () {
      const commands = <GameCommand>[ReelStartCommand(10), ReleaseCommand(20)];
      final result = sweepSolution(
        commands,
        (_) => true,
        limits: (maxTicks: 50, maxAngleSteps: 10, angleStep: 5),
      );
      expect(result[0].tickLimit, isTrue);
      expect(result[1].tickLimit, isTrue);
      expect(tightest(result), (angleRad: null, ticks: null));
    });
  });

  test('rankByTightness sorts by ticks, then angle, unknowns last', () {
    final ranked = rankByTightness({
      'c': (angleRad: 0.2, ticks: 10),
      'a': (angleRad: 0.3, ticks: 5),
      'd': (angleRad: 0.05, ticks: null),
      'b': (angleRad: 0.1, ticks: 10),
    });
    expect(ranked, ['a', 'b', 'c', 'd']);
  });

  group('formatting', () {
    test('commandLabel', () {
      expect(commandLabel(const FireCommand(10, 1.02)), 'fire@10 1.020');
      expect(commandLabel(const ReelStartCommand(60)), 'reelStart@60');
      expect(commandLabel(const ReelStopCommand(70)), 'reelStop@70');
      expect(commandLabel(const ReleaseCommand(300)), 'release@300');
      expect(commandLabel(const AimCommand(1, 0)), 'aim@1');
    });

    test('formatAngleWindow', () {
      expect(
        formatAngleWindow(const ToleranceWindow(low: -35, high: 120)),
        '-0.035..+0.120 (0.155)',
      );
      expect(
        formatAngleWindow(
          const ToleranceWindow(low: -500, high: 0, lowCapped: true),
        ),
        '≤-0.500..+0.000 (0.500)',
      );
      expect(formatAngleWindow(const ToleranceWindow.none()), 'none');
    });

    test('formatTickWindow', () {
      expect(
        formatTickWindow(const ToleranceWindow(low: -4, high: 12)),
        '-4..+12 (17)',
      );
      expect(
        formatTickWindow(
          const ToleranceWindow(low: -10, high: 3, lowCapped: true),
        ),
        '-10*..+3 (14)',
      );
      expect(formatTickWindow(const ToleranceWindow.none()), 'none');
    });
  });
}
