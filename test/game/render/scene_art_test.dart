import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/launcher_art.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:hook_it/game/render/sprite_art.dart';
import 'package:hook_it/game/render/target_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import 'art_test_game.dart';

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  void draw(void Function(Canvas) paint) {
    final recorder = PictureRecorder();
    paint(Canvas(recorder));
    recorder.endRecording().dispose();
  }

  group('SpriteArt', () {
    test('resolves a frame and sizes it in metres', () {
      final art = SpriteArt.resolve(sceneAtlas(image, ['a']), 'a')!;
      expect(art.worldSize.x, closeTo(200 / 128, 1e-12));
      draw((c) => art.render(c, angle: 1, flipY: true));
    });

    test('is null without an atlas or frame', () {
      expect(SpriteArt.resolve(null, 'a'), isNull);
      expect(SpriteArt.resolve(sceneAtlas(image, ['a']), 'b'), isNull);
    });
  });

  group('LauncherArt', () {
    test('needs both the base and the turret', () {
      expect(
        LauncherArt.resolve(sceneAtlas(image, [LauncherArt.baseFrame])),
        isNull,
      );
      final art = LauncherArt.resolve(
        sceneAtlas(image, [LauncherArt.baseFrame, LauncherArt.turretFrame]),
      )!;
      draw((c) => art.render(c, -math.pi / 2));
    });

    test('mirrors the turret only when it points left', () {
      expect(LauncherArt.turretFlipped(0), isFalse);
      expect(LauncherArt.turretFlipped(-math.pi / 2 + 0.1), isFalse);
      expect(LauncherArt.turretFlipped(math.pi), isTrue);
      expect(LauncherArt.turretFlipped(-2.5), isTrue);
    });
  });

  group('TargetArt', () {
    test('has a frame name and insets for every kind', () {
      for (final kind in TargetKind.values) {
        expect(TargetArt.frameName(kind), 'common_target_${kind.name}');
        final atlas = sceneAtlas(image, [TargetArt.frameName(kind)]);
        final art = TargetArt.resolve(atlas, kind)!;
        expect(art.slice.insets, TargetArt.insetsFor(kind));
        expect(art.slice.tile, isFalse);
        draw((c) => art.render(c, const Rect.fromLTWH(-1.7, -0.8, 3.4, 1.6)));
      }
      expect(TargetArt.resolve(null, TargetKind.basket), isNull);
    });

    test('stays inside the rect it is given', () {
      final atlas = sceneAtlas(image, ['common_target_basket']);
      final art = TargetArt.resolve(atlas, TargetKind.basket)!;
      const rect = Rect.fromLTWH(-1.7, -0.8, 3.4, 1.6);
      for (final (_, dst) in art.slice.pieces(rect)) {
        expect(rect.inflate(1e-9).contains(dst.topLeft), isTrue);
        expect(rect.inflate(1e-9).contains(dst.bottomRight), isTrue);
      }
    });
  });

  group('SolidArt', () {
    test('resolves a tiled 9-slice per material', () {
      for (final m in SolidMaterial.values) {
        final atlas = sceneAtlas(image, [SolidArt.frameName(m)]);
        final art = SolidArt.resolve(atlas, m)!;
        expect(art.box.tile, isTrue);
        expect(art.box.insets, kSolidTileInsets);
        draw((c) {
          art
            ..renderBox(c, const Rect.fromLTWH(-5, -0.3, 10, 0.6))
            ..renderShape(c, Path()..addOval(const Rect.fromLTWH(0, 0, 2, 2)));
        });
      }
      expect(SolidArt.resolve(null, SolidMaterial.wood), isNull);
      expect(
        SolidArt.resolve(sceneAtlas(image, ['x']), SolidMaterial.ice),
        isNull,
      );
    });
  });
}
