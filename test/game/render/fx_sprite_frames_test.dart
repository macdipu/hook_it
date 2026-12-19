import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/fx_sprite_frames.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

import 'art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  group('FxSpriteFrames', () {
    test('frameName pads the index to two digits', () {
      expect(
        FxSpriteFrames.frameName('common_fx_sparkle', 0),
        'common_fx_sparkle_00',
      );
      expect(
        FxSpriteFrames.frameName('common_fx_steam_puff', 5),
        'common_fx_steam_puff_05',
      );
      expect(FxSpriteFrames.frameName('x', 12), 'x_12');
    });

    test('resolve returns null without an atlas or without frame 00', () {
      expect(FxSpriteFrames.resolve(null, 'common_fx_sparkle'), isNull);
      final atlas = sceneAtlas(image, ['common_fx_sparkle_01', 'other_00']);
      expect(FxSpriteFrames.resolve(atlas, 'common_fx_sparkle'), isNull);
    });

    test('resolve collects numbered frames in order up to the first gap', () {
      final atlas = sceneAtlas(image, [
        'common_fx_steam_puff_00',
        'common_fx_steam_puff_01',
        'common_fx_steam_puff_02',
        'common_fx_steam_puff_04',
      ]);
      final clip = FxSpriteFrames.resolve(atlas, 'common_fx_steam_puff')!;
      expect(clip.length, 3);
      expect(clip[0].frame, atlas.frame('common_fx_steam_puff_00'));
      expect(clip[2].frame, atlas.frame('common_fx_steam_puff_02'));
    });
  });

  group('clipFrameIndex', () {
    test('splits the time evenly and clamps to the clip', () {
      expect(clipFrameIndex(0, 6), 0);
      expect(clipFrameIndex(1 / 6 - 1e-9, 6), 0);
      expect(clipFrameIndex(1 / 6 + 1e-9, 6), 1);
      expect(clipFrameIndex(0.5, 6), 3);
      expect(clipFrameIndex(0.99, 6), 5);
      expect(clipFrameIndex(1, 6), 5);
      expect(clipFrameIndex(-1, 6), 0);
      expect(clipFrameIndex(2, 6), 5);
      expect(clipFrameIndex(0.7, 1), 0);
    });
  });

  group('twinkleFrameIndex', () {
    test('alternates frames over the steps, neighbours out of phase', () {
      final first = [
        for (var i = 0; i < 4; i++) twinkleFrameIndex(0.1, i, 2, steps: 4),
      ];
      expect(first, [0, 1, 0, 1]);
      final steps = [
        for (final t in [0.0, 0.3, 0.6, 0.9, 1.0])
          twinkleFrameIndex(t, 0, 2, steps: 4),
      ];
      expect(steps, [0, 1, 0, 1, 1]);
      expect(twinkleFrameIndex(0.5, 3, 1, steps: 4), 0);
    });
  });

  for (final tier in ['high', 'standard', 'low']) {
    test('the shipped $tier common atlas has 6 steam and 2 sparkle frames', () {
      final data = AtlasData.parse(
        File('assets/images/common/$tier/common.atlas.json').readAsStringSync(),
      );
      final atlas = HookItAtlas(data: data, image: image);
      expect(FxSpriteFrames.resolve(atlas, kSteamPuffFrameBase)?.length, 6);
      expect(FxSpriteFrames.resolve(atlas, kGearSparkleFrameBase)?.length, 2);
    });
  }
}
