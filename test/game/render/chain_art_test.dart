import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/chain_art.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import 'art_test_game.dart';

void main() {
  group('chainStrips', () {
    test('one strip per segment, centred, with length and direction', () {
      final strips = chainStrips(const [
        Offset.zero,
        Offset(4, 0),
        Offset(4, 3),
        Offset(1, 7),
      ]);
      expect(strips, hasLength(3));
      expect(strips[0], const ChainStrip(Offset(2, 0), 4, 0));
      expect(strips[1].centre, const Offset(4, 1.5));
      expect(strips[1].length, 3);
      expect(strips[1].angle, closeTo(math.pi / 2, 1e-12));
      expect(strips[2].length, closeTo(5, 1e-12));
      expect(strips[2].angle, closeTo(math.atan2(4, -3), 1e-12));
    });

    test('skips repeated points and needs two points', () {
      expect(chainStrips(const []), isEmpty);
      expect(chainStrips(const [Offset(1, 1)]), isEmpty);
      expect(chainStrips(const [Offset(1, 1), Offset(1, 1), Offset(2, 1)]), [
        const ChainStrip(Offset(1.5, 1), 1, 0),
      ]);
    });
  });

  test('renderChainArt draws without throwing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final image = await createTestImage(width: 256, height: 256);
    final atlas = sceneAtlas(image, [SolidArt.frameName(SolidMaterial.metal)]);
    final art = SolidArt.resolve(atlas, SolidMaterial.metal)!;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    renderChainArt(canvas, art, const [
      Offset.zero,
      Offset(3, 1),
      Offset(5, -2),
    ]);
    renderChainArt(canvas, art, const [Offset(1, 1)]);
    recorder.endRecording().dispose();
  });
}
