import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/l10n/app_localizations_en.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/mechanic.dart';
import 'package:hook_it/levels/model/level_definition.dart';

LevelDefinition _level(String id) => const LevelParser().parse(
  File('assets/levels/${id.split('_').first}/$id.json').readAsStringSync(),
);

void main() {
  test('every mechanic has a name and a hint', () {
    final l10n = AppLocalizationsEn();
    for (final m in Mechanic.values) {
      expect(l10n.mechanicName(m.name), isNotEmpty, reason: m.name);
      expect(l10n.mechanicHint(m.name), isNotEmpty, reason: m.name);
    }
  });

  test('a level tells what is new, once, inside its field', () {
    expect(mechanicsOf(_level('w1_001')), isEmpty);
    final spots = mechanicsOf(_level('w1_006'));
    expect(spots.map((s) => s.mechanic), [Mechanic.lever, Mechanic.gate]);
    expect(
      newMechanics(_level('w1_006'), {'lever'}).single.mechanic,
      Mechanic.gate,
    );
    expect(newMechanics(_level('w1_006'), {'lever', 'gate'}), isEmpty);
  });

  test('playing in order, no launch level needs more than three cards', () {
    final manifest = jsonDecode(
      File('assets/levels/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final seen = <String>{};
    final firsts = <String, String>{};
    for (final w in (manifest['worlds'] as List).cast<Map<String, dynamic>>()) {
      for (final id in (w['levels'] as List).cast<String>()) {
        final level = _level(id);
        final news = newMechanics(level, seen, limit: 99);
        expect(news.length, lessThanOrEqualTo(3), reason: '$id: $news');
        for (final (:mechanic, :at) in news) {
          seen.add(mechanic.name);
          firsts[mechanic.name] = id;
          expect(at.x, inInclusiveRange(0, level.world.width), reason: id);
          expect(at.y, inInclusiveRange(0, level.world.height), reason: id);
        }
      }
    }
    expect(firsts['conveyor'], 'w3_001');
    expect(firsts['pulley'], 'w3_006');
    expect(firsts['cog'], 'w3_007');
  });
}
