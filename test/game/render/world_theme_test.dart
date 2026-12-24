import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/levels/model/level_manifest.dart';

LevelManifest _manifest(List<(String, String)> worlds) => LevelManifest(
  schemaVersion: 1,
  worlds: [
    for (final (id, theme) in worlds)
      WorldEntry(id: id, name: id, theme: theme, unlockStars: 0, levels: []),
  ],
);

void main() {
  group('resolveWorldTheme', () {
    test('takes the world from the level id prefix', () {
      expect(resolveWorldTheme(levelId: 'w1_004'), WorldTheme.workshop);
      expect(resolveWorldTheme(levelId: 'w2_003'), WorldTheme.forest);
      expect(resolveWorldTheme(levelId: 'w3_001'), WorldTheme.factory);
    });

    test('a given worldId wins over the id prefix', () {
      expect(
        resolveWorldTheme(levelId: 'test', worldId: 'w2'),
        WorldTheme.forest,
      );
      expect(
        resolveWorldTheme(levelId: 'w2_001', worldId: 'w1'),
        WorldTheme.workshop,
      );
      expect(
        resolveWorldTheme(levelId: 'w2_001', worldId: ''),
        WorldTheme.forest,
      );
    });

    test('reads the theme from the manifest when given', () {
      final manifest = _manifest([('w1', 'forest'), ('w2', 'workshop')]);
      expect(
        resolveWorldTheme(levelId: 'w1_001', manifest: manifest),
        WorldTheme.forest,
      );
      expect(
        resolveWorldTheme(levelId: 'w2_001', manifest: manifest),
        WorldTheme.workshop,
      );
    });

    test('unknown worlds and themes fall back', () {
      expect(resolveWorldTheme(levelId: 'sandbox'), WorldTheme.workshop);
      expect(resolveWorldTheme(levelId: 'w9_001'), WorldTheme.workshop);
      // Unknown theme name in the manifest: the built-in map decides.
      expect(
        resolveWorldTheme(
          levelId: 'w2_001',
          manifest: _manifest([('w2', 'moon')]),
        ),
        WorldTheme.forest,
      );
    });

    test('the built-in map matches assets/levels/manifest.json', () {
      final manifest = LevelManifest.fromJson(
        jsonDecode(File('assets/levels/manifest.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      for (final world in manifest.worlds) {
        expect(
          kDefaultWorldThemes[world.id],
          WorldTheme.byName(world.theme),
          reason: world.id,
        );
      }
    });
  });

  group('WorldTheme', () {
    test('forest and factory load a world atlas and draw a background', () {
      expect(WorldTheme.forest.atlas, kForestAtlas);
      expect(WorldTheme.forest.hasBackground, isTrue);
      expect(WorldTheme.factory.atlas, kFactoryAtlas);
      expect(WorldTheme.factory.hasBackground, isTrue);
      expect(WorldTheme.workshop.atlas, isNull);
      expect(WorldTheme.workshop.hasBackground, isFalse);
    });

    test('World 1 keeps its letterbox colour', () {
      expect(WorldTheme.workshop.letterboxColor, kWorkshopLetterboxColor);
      expect(WorldTheme.forest.letterboxColor, kForestLetterboxColor);
      expect(WorldTheme.factory.letterboxColor, kFactoryLetterboxColor);
    });

    test('byName', () {
      expect(WorldTheme.byName('forest'), WorldTheme.forest);
      expect(WorldTheme.byName('nope'), isNull);
    });
  });
}
