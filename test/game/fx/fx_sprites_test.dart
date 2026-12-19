import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/gear_pop_effect.dart';
import 'package:hook_it/game/fx/steam_puff_effect.dart';
import 'package:hook_it/game/fx/timed_effect.dart';
import 'package:hook_it/game/render/fx_sprite_frames.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

import '../render/art_test_game.dart';

/// A canvas that only counts the draw calls it gets.
class _CountingCanvas implements Canvas {
  final Map<Symbol, int> calls = {};

  int count(Symbol member) => calls[member] ?? 0;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.update(invocation.memberName, (n) => n + 1, ifAbsent: () => 1);
    return null;
  }
}

List<String> _names(String base, int n) => [
  for (var i = 0; i < n; i++) FxSpriteFrames.frameName(base, i),
];

/// Runs [effect] in [game] frame by frame until it is removed; returns
/// the seconds it lived.
Future<double> _runOut(ArtTestGame game, TimedEffect effect) async {
  await game.world.ensureAdd(effect);
  var seconds = 0.0;
  while (effect.isMounted && seconds < 5) {
    renderOnce(game);
    game.update(1 / 60);
    await game.ready();
    seconds += 1 / 60;
  }
  return seconds;
}

void main() {
  late Image image;
  late HookItAtlas atlas;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
    atlas = sceneAtlas(image, [
      ..._names(kSteamPuffFrameBase, 6),
      ..._names(kGearSparkleFrameBase, 2),
    ]);
  });

  group('SteamPuffEffect', () {
    testWithGame<ArtTestGame>(
      'finds the steam clip in the game atlas and removes itself',
      () => ArtTestGame(atlas: atlas),
      (game) async {
        final puff = SteamPuffEffect(muzzle: Vector2(1, 2), barrelAngle: 2.5);
        await game.world.ensureAdd(puff);
        expect(puff.frames?.length, 6);
        final lived = await _runOut(game, puff);
        expect(lived, closeTo(kSteamPuffSeconds, 2 / 60));
        expect(game.world.children.whereType<SteamPuffEffect>(), isEmpty);
        game.world.destroyPhysics();
      },
    );

    testWithGame<ArtTestGame>(
      'falls back to code blobs when the atlas has no steam frames',
      ArtTestGame.new,
      (game) async {
        final puff = SteamPuffEffect(muzzle: Vector2(1, 2), barrelAngle: 0);
        await game.world.ensureAdd(puff);
        expect(puff.frames, isNull);
        final canvas = _CountingCanvas();
        puff.render(canvas);
        expect(canvas.count(#drawCircle), SteamPuffEffect.blobs.length);
        expect(canvas.count(#drawImageRect), 0);
        await _runOut(game, puff);
        expect(puff.isMounted, isFalse);
        game.world.destroyPhysics();
      },
    );

    testWithGame<ArtTestGame>(
      'waits for a pending atlas before choosing',
      () => ArtTestGame(atlasPending: true),
      (game) async {
        final puff = SteamPuffEffect(muzzle: Vector2.zero(), barrelAngle: 0);
        await game.world.ensureAdd(puff);
        expect(puff.frames, isNull);
        game
          ..atlas = atlas
          ..atlasPending = false
          ..update(1 / 60);
        expect(puff.frames?.length, 6);
        game.world.destroyPhysics();
      },
    );

    test('draws the frame for its progress, one sprite, no blobs', () {
      final clip = FxSpriteFrames.resolve(atlas, kSteamPuffFrameBase);
      final puff = SteamPuffEffect(
        muzzle: Vector2.zero(),
        barrelAngle: 0,
        frames: clip,
      );
      final canvas = _CountingCanvas();
      puff.render(canvas);
      expect(canvas.count(#drawImageRect), 1);
      expect(canvas.count(#drawCircle), 0);
    });
  });

  group('GearPopEffect sparkles', () {
    for (final reduceMotion in [false, true]) {
      testWithGame<ArtTestGame>(
        'use the atlas frames (reduceMotion: $reduceMotion) and run out',
        () => ArtTestGame(atlas: atlas),
        (game) async {
          final pop = GearPopEffect(
            position: Vector2(3, 4),
            art: null,
            spin: 0.4,
            reduceMotion: reduceMotion,
          );
          await game.world.ensureAdd(pop);
          expect(pop.sparkleFrames?.length, 2);
          final canvas = _CountingCanvas();
          pop.render(canvas);
          expect(
            canvas.count(#drawImageRect),
            reduceMotion ? 0 : kGearSparkleCount,
          );
          final lived = await _runOut(game, pop);
          expect(lived, closeTo(kGearPopSeconds, 2 / 60));
          expect(game.world.children.whereType<GearPopEffect>(), isEmpty);
          game.world.destroyPhysics();
        },
      );
    }

    test('fall back to dots without frames', () {
      final pop = GearPopEffect(position: Vector2.zero(), art: null, spin: 0);
      final canvas = _CountingCanvas();
      pop.render(canvas);
      // The placeholder cog plus one dot per sparkle.
      expect(canvas.count(#drawCircle), 1 + kGearSparkleCount);
      expect(canvas.count(#drawImageRect), 0);
    });

    test('injected frames are drawn at all six positions', () {
      final pop = GearPopEffect(
        position: Vector2.zero(),
        art: null,
        spin: 0,
        sparkleFrames: FxSpriteFrames.resolve(atlas, kGearSparkleFrameBase),
      );
      final canvas = _CountingCanvas();
      pop.render(canvas);
      expect(canvas.count(#drawImageRect), kGearSparkleCount);
      expect(canvas.count(#drawCircle), 1);
    });
  });
}
