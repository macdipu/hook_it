import 'dart:ui';

import 'package:flame/components.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/game/fx/burst_effect.dart';
import 'package:hook_it/game/fx/delivery_effect.dart';

void main() {
  test('a burst flies the same way every time', () {
    final a = BurstEffect.explosion(Vector2.zero());
    final b = BurstEffect.explosion(Vector2.zero());
    for (var i = 0; i < a.count; i++) {
      expect(a.bitAt(i, 0.3), b.bitAt(i, 0.3));
      expect(a.bitAt(i, 0.3).distance, greaterThan(0));
    }
  });

  test('every delivery effect draws from start to end', () {
    final canvas = Canvas(PictureRecorder());
    for (final item in kCosmeticCatalogue) {
      if (item.slot != CosmeticSlot.deliveryEffect) continue;
      for (final burst in deliveryEffect(item.id, Vector2(5, 9))) {
        var frames = 0;
        while (!burst.finished && frames++ < 300) {
          burst
            ..render(canvas)
            ..update(1 / 60);
        }
        expect(burst.finished, isTrue, reason: item.id);
        burst.render(canvas);
      }
    }
  });
}
