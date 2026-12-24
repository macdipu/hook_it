/// Everything the shop sells (docs/09-economy-and-monetization.md §3).
///
/// Looks only: no item changes how the game plays. To add one, add it here
/// and name it in `cosmeticName` in `lib/l10n/app_en.arb`; an outfit also
/// needs a model (`tool/art/export_glb.py`) and an icon.
library;

import 'dart:ui' show Color;

/// A loadout slot.
enum CosmeticSlot { hook, rope, launcher, outfit, deliveryEffect }

/// The id of the free item every slot starts with.
const String kDefaultCosmeticId = 'default';

/// One item of the shop.
class CosmeticItem {
  /// Creates an item.
  const CosmeticItem(
    this.id,
    this.slot,
    this.price, {
    this.colors = const [],
    this.glow = 0,
  });

  /// The id stored in the save.
  final String id;

  /// Where it goes.
  final CosmeticSlot slot;

  /// The price in coins; 0 for the free item.
  final int price;

  /// The paint: one tint for a hook or a launcher (it multiplies the steel),
  /// the colours a rope is twisted from, or those of an effect's sparks.
  final List<Color> colors;

  /// How much it glows, 0–1.
  final double glow;

  /// Whether every player has it.
  bool get isFree => price == 0;
}

/// The shop's items, cheapest first in each slot.
const List<CosmeticItem> kCosmeticCatalogue = [
  // Hooks.
  CosmeticItem(kDefaultCosmeticId, CosmeticSlot.hook, 0),
  CosmeticItem(
    'hook_copper',
    CosmeticSlot.hook,
    400,
    colors: [Color(0xFFFF9A5C)],
  ),
  CosmeticItem(
    'hook_mint',
    CosmeticSlot.hook,
    400,
    colors: [Color(0xFF6CF0B0)],
  ),
  CosmeticItem(
    'hook_ruby',
    CosmeticSlot.hook,
    400,
    colors: [Color(0xFFFF4A5E)],
  ),
  CosmeticItem(
    'hook_ice',
    CosmeticSlot.hook,
    400,
    colors: [Color(0xFF8FD8FF)],
    glow: 0.25,
  ),
  CosmeticItem(
    'hook_gold',
    CosmeticSlot.hook,
    600,
    colors: [Color(0xFFFFC93A)],
    glow: 0.15,
  ),
  CosmeticItem(
    'hook_plasma',
    CosmeticSlot.hook,
    800,
    colors: [Color(0xFFD16BFF)],
    glow: 0.7,
  ),
  // Ropes.
  CosmeticItem(
    kDefaultCosmeticId,
    CosmeticSlot.rope,
    0,
    colors: [Color(0xFFF2C26B), Color(0xFFD19447)],
  ),
  CosmeticItem(
    'rope_candy',
    CosmeticSlot.rope,
    300,
    colors: [Color(0xFFFFFFFF), Color(0xFFE8323C)],
  ),
  CosmeticItem(
    'rope_vine',
    CosmeticSlot.rope,
    300,
    colors: [Color(0xFF7BC043), Color(0xFF3F7D27)],
  ),
  CosmeticItem(
    'rope_ocean',
    CosmeticSlot.rope,
    300,
    colors: [Color(0xFF52C7F2), Color(0xFF1E6FD0)],
  ),
  CosmeticItem(
    'rope_bee',
    CosmeticSlot.rope,
    350,
    colors: [Color(0xFFFFCB21), Color(0xFF2B2320)],
  ),
  CosmeticItem(
    'rope_neon',
    CosmeticSlot.rope,
    400,
    colors: [Color(0xFF2CF5E4), Color(0xFFFF3FB4)],
    glow: 0.8,
  ),
  CosmeticItem(
    'rope_rainbow',
    CosmeticSlot.rope,
    500,
    colors: [
      Color(0xFFFF4848),
      Color(0xFFFF9A2E),
      Color(0xFFFFE03A),
      Color(0xFF4CD964),
      Color(0xFF3FA7FF),
      Color(0xFFB45CFF),
    ],
    glow: 0.2,
  ),
  // Launchers.
  CosmeticItem(kDefaultCosmeticId, CosmeticSlot.launcher, 0),
  CosmeticItem(
    'launcher_red',
    CosmeticSlot.launcher,
    600,
    colors: [Color(0xFFFF5B4A)],
  ),
  CosmeticItem(
    'launcher_teal',
    CosmeticSlot.launcher,
    600,
    colors: [Color(0xFF4FE3D2)],
  ),
  CosmeticItem(
    'launcher_violet',
    CosmeticSlot.launcher,
    700,
    colors: [Color(0xFFA47BFF)],
    glow: 0.15,
  ),
  CosmeticItem(
    'launcher_gold',
    CosmeticSlot.launcher,
    700,
    colors: [Color(0xFFFFCF45)],
    glow: 0.12,
  ),
  // Hookie's outfits; the id is also the model and the icon.
  CosmeticItem(kDefaultCosmeticId, CosmeticSlot.outfit, 0),
  CosmeticItem('hat_party', CosmeticSlot.outfit, 800),
  CosmeticItem('hat_hard', CosmeticSlot.outfit, 800),
  CosmeticItem('hat_top', CosmeticSlot.outfit, 900),
  CosmeticItem('hat_wizard', CosmeticSlot.outfit, 1000),
  CosmeticItem('hat_crown', CosmeticSlot.outfit, 1200),
  // Delivery effects.
  CosmeticItem(
    kDefaultCosmeticId,
    CosmeticSlot.deliveryEffect,
    0,
    colors: [Color(0xFFFFE27A), Color(0xFFFFFFFF)],
  ),
  CosmeticItem(
    'effect_confetti',
    CosmeticSlot.deliveryEffect,
    500,
    colors: [
      Color(0xFFFF5B4A),
      Color(0xFFFFC83D),
      Color(0xFF55B948),
      Color(0xFF3FA7FF),
      Color(0xFFB45CFF),
    ],
  ),
  CosmeticItem(
    'effect_hearts',
    CosmeticSlot.deliveryEffect,
    500,
    colors: [Color(0xFFFF5C8A), Color(0xFFFF9BB8), Color(0xFFE8325F)],
  ),
  CosmeticItem(
    'effect_fireworks',
    CosmeticSlot.deliveryEffect,
    500,
    colors: [Color(0xFF7FE9FF), Color(0xFFFFE27A), Color(0xFFFF7BE0)],
  ),
];

/// The item [id] of [slot]; the free one when a save names an unknown item.
CosmeticItem cosmeticItem(CosmeticSlot slot, String id) {
  final items = kCosmeticCatalogue.where((i) => i.slot == slot);
  return items.firstWhere((i) => i.id == id, orElse: () => items.first);
}
