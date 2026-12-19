import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/fx/anchor_glow.dart';

void main() {
  test('stays dark while unlit', () {
    final g = AnchorGlow()..update(1, lit: false);
    expect(g.level, 0);
    expect(g.brightness(), 0);
  });

  test('fades in while lit and back out when not', () {
    final g = AnchorGlow();
    for (var i = 0; i < 60; i++) {
      g.update(1 / 60, lit: true);
    }
    expect(g.level, greaterThan(0.99));
    expect(g.brightness(), greaterThan(0));
    for (var i = 0; i < 120; i++) {
      g.update(1 / 60, lit: false);
    }
    expect(g.level, 0);
    expect(g.brightness(), 0);
  });

  test('pulses while lit unless motion is reduced', () {
    final g = AnchorGlow()..update(5, lit: true);
    final pulsing = <double>{};
    final steady = <double>{};
    for (var i = 0; i < 30; i++) {
      g.update(1 / 30, lit: true);
      pulsing.add(g.brightness());
      steady.add(g.brightness(reduceMotion: true));
    }
    expect(pulsing.length, greaterThan(10));
    expect(steady.length, 1);
  });
}
