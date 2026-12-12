import 'package:meta/meta.dart';

/// The equipped cosmetic item id of each loadout slot, as the game sees it.
///
/// Mirrors the saved `CosmeticLoadout` without importing the data layer
/// (docs/16-coding-standards.md §2).
@immutable
class GameLoadout {
  /// Creates a loadout; every slot defaults to [defaultItem].
  const GameLoadout({
    this.hook = defaultItem,
    this.rope = defaultItem,
    this.launcher = defaultItem,
    this.outfit = defaultItem,
    this.deliveryEffect = defaultItem,
  });

  /// The id of the free item every slot starts with.
  static const String defaultItem = 'default';

  /// The hook skin.
  final String hook;

  /// The rope skin.
  final String rope;

  /// The launcher skin.
  final String launcher;

  /// Hookie's outfit.
  final String outfit;

  /// The effect shown when a payload is delivered.
  final String deliveryEffect;

  @override
  bool operator ==(Object other) =>
      other is GameLoadout &&
      other.hook == hook &&
      other.rope == rope &&
      other.launcher == launcher &&
      other.outfit == outfit &&
      other.deliveryEffect == deliveryEffect;

  @override
  int get hashCode => Object.hash(hook, rope, launcher, outfit, deliveryEffect);

  @override
  String toString() =>
      'GameLoadout(hook: $hook, rope: $rope, launcher: $launcher, '
      'outfit: $outfit, deliveryEffect: $deliveryEffect)';
}
