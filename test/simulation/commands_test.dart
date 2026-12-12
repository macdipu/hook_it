import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/simulation/commands.dart';

void main() {
  group('quantiseAngle', () {
    test('rounds to the angle quantum', () {
      expect(quantiseAngle(-1.13449), closeTo(-1.134, 1e-12));
      expect(quantiseAngle(0.0005), closeTo(kAngleQuantum, 1e-12));
    });

    test('is idempotent', () {
      final q = quantiseAngle(-0.78539816);
      expect(quantiseAngle(q), q);
    });
  });

  test('commands compare by value', () {
    expect(const FireCommand(3, -1.2), const FireCommand(3, -1.2));
    expect(const FireCommand(3, -1.2), isNot(const FireCommand(4, -1.2)));
    expect(const ReleaseCommand(5), const ReleaseCommand(5));
    expect(const ReelStartCommand(5), isNot(const ReelStopCommand(5)));
  });
}
