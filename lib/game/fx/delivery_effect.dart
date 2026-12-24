import 'dart:ui' show Color;

import 'package:flame/components.dart' show Vector2;
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/game/fx/burst_effect.dart';

/// The bursts of the equipped delivery effect [id] over a goal at [at].
///
/// An unknown id falls back to the free sparkle.
List<BurstEffect> deliveryEffect(String id, Vector2 at) {
  final item = cosmeticItem(CosmeticSlot.deliveryEffect, id);
  final colors = item.colors;
  return switch (item.id) {
    'effect_confetti' => [
      for (final (i, x) in const [-0.9, 0.9].indexed)
        BurstEffect(
          position: at + Vector2(x, 0),
          duration: 1.6,
          colors: colors,
          count: 30,
          speed: 13,
          shape: BurstShape.paper,
          bitSize: 0.13,
          gravity: 5,
          direction: -1.5708 - 0.35 * (i == 0 ? -1 : 1),
        ),
    ],
    'effect_hearts' => [
      BurstEffect(
        position: at,
        duration: 1.5,
        colors: colors,
        count: 16,
        speed: 5.5,
        shape: BurstShape.heart,
        bitSize: 0.2,
        gravity: -1.6,
        direction: -1.5708,
      ),
    ],
    'effect_fireworks' => [
      for (final (i, (x, y)) in const [
        (0.0, -2.2),
        (-1.6, -3.4),
        (1.5, -3.0),
      ].indexed)
        BurstEffect(
          position: at + Vector2(x, y),
          duration: 0.9,
          colors: [colors[i % colors.length], const Color(0xFFFFFFFF)],
          count: 30,
          speed: 5.5,
          bitSize: 0.08,
          gravity: 2.4,
          ring: 0.7,
          delay: i * 0.22,
        ),
    ],
    _ => [
      BurstEffect(
        position: at,
        duration: 0.8,
        colors: colors,
        count: 18,
        speed: 5,
        bitSize: 0.09,
        gravity: 2,
        ring: 1.4,
      ),
    ],
  };
}
