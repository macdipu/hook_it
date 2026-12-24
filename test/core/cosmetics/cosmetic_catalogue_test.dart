import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/features/shop/view/shop_screen.dart';
import 'package:hook_it/l10n/app_localizations_en.dart';

void main() {
  test('every slot starts with its one free item', () {
    for (final slot in CosmeticSlot.values) {
      final items = kCosmeticCatalogue.where((i) => i.slot == slot);
      expect(items.first.id, kDefaultCosmeticId, reason: slot.name);
      expect(items.where((i) => i.isFree), hasLength(1));
      expect(
        items.map((i) => i.price),
        orderedEquals(items.map((i) => i.price).toList()..sort()),
      );
    }
  });

  test('paid items have unique ids and names', () {
    final paid = kCosmeticCatalogue.where((i) => !i.isFree).toList();
    expect(paid.map((i) => i.id).toSet(), hasLength(paid.length));
    final names = paid
        .map((i) => cosmeticTitle(AppLocalizationsEn(), i))
        .toSet();
    expect(names, hasLength(paid.length));
    expect(names, isNot(contains('?')));
  });

  test('every outfit has a model and an icon', () {
    for (final item in kCosmeticCatalogue) {
      if (item.slot != CosmeticSlot.outfit || item.isFree) continue;
      expect(File('assets/models/${item.id}.glb').existsSync(), isTrue);
      expect(File('assets/images/ui/${item.id}.png').existsSync(), isTrue);
    }
  });

  test('an unknown id is the free item', () {
    expect(cosmeticItem(CosmeticSlot.hook, 'gone').isFree, isTrue);
    expect(cosmeticItem(CosmeticSlot.hook, 'rope_bee').isFree, isTrue);
    expect(cosmeticItem(CosmeticSlot.rope, 'rope_bee').price, 350);
  });
}
