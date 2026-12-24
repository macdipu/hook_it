import 'dart:convert';
import 'dart:io';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/cog_art.dart';
import 'package:hook_it/game/render/conveyor_art.dart';
import 'package:hook_it/game/render/factory_barrier_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/pulley_art.dart';
import 'package:hook_it/game/render/theme_background.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/level_definition.dart';

import 'art_test_game.dart';

/// w1_002 moved to World 3 (same geometry).
LevelDefinition _factoryLevel() {
  final json = jsonDecode(
    File('assets/levels/w1/w1_002.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return const LevelParser().parseJson({
    ...json,
    'id': 'w3_902',
    'worldId': 'w3',
  });
}

void main() {
  group('w3_factory atlas files', () {
    for (final tier in ArtTier.values) {
      test('${tier.name}: sizes match the constants they are drawn with', () {
        final data = AtlasData.parse(
          File(AtlasLoader.jsonKey(kFactoryAtlas, tier)).readAsStringSync(),
        );
        expect(data.tier, tier.name);
        expect(data.pxPerMetre, tier.pxPerMetre);
        double width(String n) =>
            (data.frames[n]!.w - 2 * kAtlasTrimBorderPx) / data.pxPerMetre;
        double height(String n) =>
            (data.frames[n]!.h - 2 * kAtlasTrimBorderPx) / data.pxPerMetre;
        for (final tile in kFactorySolidTiles.values) {
          expect(width(tile), closeTo(1, 0.05), reason: tile);
          expect(height(tile), closeTo(1.044, 0.05), reason: tile);
        }
        for (final (name, metres) in [
          (kConveyorRollerFrame, 2 * kConveyorRollerArtRadius),
          (kCogBodyFrame, 2 * kCogBodyArtRadius),
          (kPulleyWheelFrame, 2 * kPulleyWheelRadius),
          // Strips are 1 m periodic, so they must hold a full metre.
          (kConveyorBeltFrame, 1.0),
          (kConveyorPanelFrame, 1.0),
          (kPulleyCableFrame, 1.0),
          (kPulleyPlatformFrame, 2.0),
          (kCogToothFrame, kCogToothArtSize),
        ]) {
          expect(width(name), closeTo(metres, 0.05), reason: name);
          expect(width(name), greaterThanOrEqualTo(metres - 1e-9));
        }
      });
    }
  });

  FlameTester(() => HookItGame(level: _factoryLevel())).testGameWidget(
    'a factory level loads its atlas, tiles, background and art',
    setUp: (game, tester) async {
      await game.ready();
      await game.atlasLoaded;
      game.update(1 / 60);
      await tester.pump(const Duration(milliseconds: 100));
    },
    verify: (game, tester) async {
      expect(game.theme, WorldTheme.factory);
      expect(game.backgroundColor(), kFactoryLetterboxColor);
      final theme = game.themeAtlas;
      expect(theme, isNotNull);
      for (final s in game.world.children.whereType<SolidComponent>()) {
        expect(
          s.art!.box.atlas,
          kFactorySolidTiles.containsKey(s.def.material.name)
              ? same(theme)
              : isNot(same(theme)),
        );
      }
      expect(
        game.world.children.whereType<ThemeBackground>().single.theme,
        WorldTheme.factory,
      );
      expect(ConveyorArt.resolve(game.atlas), isNotNull);
      expect(CogArt.resolve(game.atlas), isNotNull);
      expect(PulleyArt.resolve(game.atlas), isNotNull);
      expect(FactoryBarrierArt.resolve(game.atlas), isNotNull);
      renderOnce(game);
      await tester.runAsync(game.destroy);
    },
  );
}
