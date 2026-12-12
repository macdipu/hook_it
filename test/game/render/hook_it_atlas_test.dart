import 'package:flame/cache.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

import 'atlas_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AtlasLoader', () {
    late Images images;
    final read = <String>[];

    setUp(() async {
      read.clear();
      images = Images()
        ..add('common/low/test.atlas.png', await createTestImage());
    });

    AtlasLoader loader(String json) => AtlasLoader(
      images: images,
      readText: (key) async {
        read.add(key);
        return json;
      },
    );

    test('reads the tier JSON and the image it names', () async {
      final atlas = await loader(atlasJson({'a': frameJson()}, pxPerMetre: 64))
          .load('common', ArtTier.low);
      expect(read, ['assets/images/common/low/common.atlas.json']);
      expect(atlas.pxPerMetre, 64);
      expect(atlas.has('a'), isTrue);
      expect(atlas.frame('missing'), isNull);
      final sprite = atlas.sprite('a')!;
      expect(sprite.srcSize, Vector2(10, 10));
      expect(atlas.sprite('missing'), isNull);
    });

    test('load throws on bad JSON; tryLoad returns null', () async {
      final bad = loader('{');
      await expectLater(bad.load('common', ArtTier.low), throwsFormatException);
      expect(await bad.tryLoad('common', ArtTier.low), isNull);
    });
  });

  test('loadCommonAtlas picks the tier from the viewport', () async {
    final read = <String>[];
    final atlas = await loadCommonAtlas(
      images: Images()..add('common/standard/x.png', await createTestImage()),
      // 360 logical px over 10 m = 36 px/m; × 2.5 = 90 → standard.
      canvasSize: Vector2(360, 900),
      worldSize: Vector2(10, 17.78),
      devicePixelRatio: 2.5,
      readText: (key) async {
        read.add(key);
        return atlasJson(
          {},
          pxPerMetre: 96,
        ).replaceFirst('test.atlas.png', 'x.png');
      },
    );
    expect(read.single, contains('/standard/'));
    expect(atlas, isNotNull);
  });

  test('loadCommonAtlas uses the tier override when given', () async {
    final read = <String>[];
    await loadCommonAtlas(
      images: Images(),
      canvasSize: Vector2(360, 900),
      worldSize: Vector2(10, 17.78),
      devicePixelRatio: 2.5, // standard on auto
      tier: ArtTier.low,
      readText: (key) async {
        read.add(key);
        return '{';
      },
    );
    expect(read.single, contains('/low/'));
  });

  group('HasCommonAtlas', () {
    test('useAtlas hands over a preloaded atlas once', () async {
      final atlas = HookItAtlas(
        data: AtlasData.parse(atlasJson({'a': frameJson()})),
        image: await createTestImage(),
      );
      final game = _AtlasGame();
      expect(game.atlasLoaded, isNull);
      expect(game.useAtlas(atlas), isTrue);
      expect(game.atlas, same(atlas));
      expect(game.atlasPending, isFalse);
      expect(await game.atlasLoaded, same(atlas));
      // Later loads reuse it; a second hand-over is refused.
      expect(
        await game.loadAtlasOnce(Vector2(10, 17.78), Images()),
        same(atlas),
      );
      expect(game.useAtlas(null), isFalse);
      expect(game.atlas, same(atlas));
    });

    test('a failed preload (null) still settles the atlas', () async {
      final game = _AtlasGame()..useAtlas(null);
      expect(game.atlasPending, isFalse);
      expect(await game.atlasLoaded, isNull);
    });
  });
}

class _AtlasGame extends FlameGame with HasCommonAtlas;
