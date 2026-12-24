import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/feedback_constants.dart';
import 'package:hook_it/game/feedback/juice.dart';

void main() {
  test('a shake stays inside its size and dies down', () {
    final shake = ScreenShake()..kick(0.2);
    for (var i = 0; i < 120; i++) {
      shake.update(1 / 60);
      expect(shake.offset.dx.abs(), lessThanOrEqualTo(shake.size));
      expect(shake.offset.dy.abs(), lessThanOrEqualTo(shake.size));
    }
    expect(shake.size, 0);
    expect(shake.offset, Offset.zero);
  });

  test('a softer kick does not cut a harder shake short', () {
    final shake = ScreenShake()
      ..kick(0.2)
      ..kick(0.05);
    expect(shake.size, 0.2);
  });

  test('hit-stop ends, then rests before the next', () {
    final stop = HitStop()..hit(0.05);
    expect(stop.isHolding, isTrue);
    stop
      ..update(0.06)
      ..hit(0.05);
    expect(stop.isHolding, isFalse);
    stop
      ..update(kHitStopRest)
      ..hit(0.05);
    expect(stop.isHolding, isTrue);
  });

  test('a squash flattens, swings back and ends', () {
    final squash = ImpactSquash()..hit(1, 0.3);
    expect(squash.along, closeTo(0.7, 1e-9));
    expect(squash.across, greaterThan(1));
    var stretched = false;
    for (var i = 0; i < 120; i++) {
      squash.update(1 / 60);
      stretched = stretched || squash.along > 1;
    }
    expect(stretched, isTrue);
    expect(squash.isActive, isFalse);
    expect(squash.along, 1);
  });
}
