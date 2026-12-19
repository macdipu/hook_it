import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/anchors/anchor_spin.dart';

void main() {
  test('rests at 0 outside the spin', () {
    expect(anchorSpinAngle(0), 0);
    expect(anchorSpinAngle(1), 0);
    expect(anchorSpinAngle(-1), 0);
    expect(anchorSpinAngle(2), 0);
  });

  test('turns clockwise, eased out, towards the full spin', () {
    const full = 2 * math.pi * kAnchorSpinTurns;
    final early = anchorSpinAngle(0.25);
    final late = anchorSpinAngle(0.75);
    expect(early, greaterThan(0));
    expect(late, greaterThan(early));
    expect(late, lessThan(full));
    // Eased out: the first quarter covers more than a quarter of the turn.
    expect(early, greaterThan(full / 4));
  });

  test('starts, runs for kAnchorSpinSeconds and stops at rest', () {
    final s = AnchorSpin();
    expect(s.active, isFalse);
    expect(s.angle, 0);
    s
      ..start()
      ..update(kAnchorSpinSeconds / 2);
    expect(s.active, isTrue);
    expect(s.angle, greaterThan(0));
    s.update(kAnchorSpinSeconds);
    expect(s.active, isFalse);
    expect(s.angle, 0);
  });
}
