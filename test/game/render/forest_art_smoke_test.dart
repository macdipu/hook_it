import 'dart:convert';
import 'dart:io';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/falling_platform_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/theme_background.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';

import '../level_fixtures.dart';
import 'art_test_game.dart';

const String _w1Level = 'assets/levels/w1/w1_002.json';

/// w1_002 moved to World 2 (same geometry), until W2 levels land.
LevelDefinition _forestLevel() {
  final json =
      jsonDecode(File(_w1Level).readAsStringSync()) as Map<String, Object?>;
  return const LevelParser().parseJson({
    ...json,
    'id': 'w2_902',
    'worldId': 'w2',
  });
}

/// Every frame the forest runtime looks up.
final List<String> _forestFrames = [
  ...kForestSolidTiles.values,
  FallingPlatformArt.frameName(0),
  FallingPlatformArt.frameName(1),
  kBranchLimbFrame,
  kBranchRootFrame,
  kBranchTipFrame,
];

void main() {
  group('w2_forest atlas files', () {
    for (final tier in ArtTier.values) {
      test('${tier.name}: has every frame, sized in metres', () {
        final data = AtlasData.parse(
          File(AtlasLoader.jsonKey(kForestAtlas, tier)).readAsStringSync(),
        );
        expect(data.tier, tier.name);
        expect(data.pxPerMetre, tier.pxPerMetre);
        for (final name in _forestFrames) {
          expect(data.frames, contains(name));
        }
        double trimmedW(String n) =>
            (data.frames[n]!.w - 2 * kAtlasTrimBorderPx) / data.pxPerMetre;
        double trimmedH(String n) =>
            (data.frames[n]!.h - 2 * kAtlasTrimBorderPx) / data.pxPerMetre;
        // Tiles: a 1 m face (as the common tiles), so SolidArt's insets fit.
        for (final tile in kForestSolidTiles.values) {
          expect(trimmedW(tile), closeTo(1, 0.05), reason: tile);
          expect(trimmedH(tile), closeTo(1.044, 0.05), reason: tile);
        }
        // Falling platform: 2 m nominal, 0.45 m with its top face.
        expect(trimmedW(FallingPlatformArt.frameName(0)), closeTo(2, 0.1));
        expect(trimmedH(FallingPlatformArt.frameName(0)), closeTo(0.45, 0.05));
        // Limb: 1 m long, thicker than both end insets are long.
        expect(trimmedW(kBranchLimbFrame), closeTo(1, 0.05));
        expect(
          trimmedW(kBranchLimbFrame),
          greaterThan(2 * kBranchLimbEndInset),
        );
      });
    }
  });

  FlameTester(() => HookItGame(level: _forestLevel())).testGameWidget(
    'a forest level loads the forest atlas, its tiles and its background',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
      game.update(1 / 60);
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      expect(game.theme, WorldTheme.forest);
      expect(game.backgroundColor(), kForestLetterboxColor);
      expect(game.atlasPending, isFalse);
      final theme = game.themeAtlas;
      expect(theme, isNotNull);
      expect(game.atlas!.theme, same(theme));
      final solids = game.world.children.whereType<SolidComponent>().toList();
      expect(solids, isNotEmpty);
      for (final s in solids) {
        expect(s.art, isNotNull);
        // w1_002 is all wood: drawn as forest log bark.
        if (s.def.material == SolidMaterial.wood) {
          expect(s.art!.box.atlas, same(theme), reason: s.def.id);
        }
      }
      final backgrounds = game.world.children.whereType<ThemeBackground>();
      expect(backgrounds, hasLength(1));
      expect(backgrounds.single.theme, WorldTheme.forest);

      // Drawing the background never moves a body.
      final before = [for (final s in solids) s.body.position.clone()];
      for (var i = 0; i < 5; i++) {
        backgrounds.single.update(1 / 60);
        renderOnce(game);
      }
      expect([for (final s in solids) s.body.position], before);

      // Reset keeps the same atlas object and rebuilds the background.
      final atlas = game.atlas;
      await game.resetLevel();
      await tester.pump(const Duration(milliseconds: 50));
      expect(identical(game.atlas, atlas), isTrue);
      expect(game.world.children.whereType<ThemeBackground>(), hasLength(1));
      await tester.runAsync(game.destroy);
    },
  );

  FlameTester(() => HookItGame(level: loadLevelFile(_w1Level))).testGameWidget(
    'World 1 is unchanged: no world atlas, no background',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      expect(game.theme, WorldTheme.workshop);
      expect(game.themeAtlasName, isNull);
      expect(game.backgroundColor(), kWorkshopLetterboxColor);
      expect(game.atlas, isNotNull);
      expect(game.atlas!.theme, isNull);
      expect(game.world.children.whereType<ThemeBackground>(), isEmpty);
      await tester.runAsync(game.destroy);
    },
  );
}
