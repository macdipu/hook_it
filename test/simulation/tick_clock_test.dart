import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/simulation/tick_clock.dart';

void main() {
  group('TickClock', () {
    late TickClock clock;

    setUp(() => clock = TickClock());

    test('runs one step per fixed dt', () {
      expect(clock.advance(kFixedDt), 1);
      expect(clock.advance(kFixedDt * 2), 2);
    });

    test('accumulates partial frames', () {
      expect(clock.advance(kFixedDt / 2), 0);
      expect(clock.alpha, closeTo(0.5, 1e-9));
      expect(clock.advance(kFixedDt / 2), 1);
    });

    test('caps steps per frame and drops the backlog', () {
      expect(clock.advance(1), kMaxStepsPerFrame);
      expect(clock.alpha, 0);
    });

    test('ignores negative frame times', () {
      expect(clock.advance(-1), 0);
      expect(clock.alpha, 0);
    });

    test('reset clears tick and accumulator', () {
      clock
        ..tick = 42
        ..advance(kFixedDt / 2)
        ..reset();
      expect(clock.tick, 0);
      expect(clock.alpha, 0);
    });
  });
}
