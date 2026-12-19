import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/nine_slice.dart';

import 'art_test_game.dart';

void main() {
  group('sliceAxis', () {
    test('keeps the ends and stretches one middle', () {
      final spans = sliceAxis(
        srcStart: 0,
        srcEnd: 100,
        insetStart: 0.1,
        insetEnd: 0.2,
        dstStart: 0,
        dstEnd: 3,
        pxPerMetre: 100,
      );
      expect(spans, const [
        SliceSpan(0, 10, 0, 0.1),
        SliceSpan(10, 80, 0.1, 2.8),
        SliceSpan(80, 100, 2.8, 3),
      ]);
    });

    test('tiles the middle a whole number of times', () {
      final spans = sliceAxis(
        srcStart: 0,
        srcEnd: 100,
        insetStart: 0.1,
        insetEnd: 0.1,
        dstStart: 0,
        dstEnd: 10,
        pxPerMetre: 100,
        tile: true,
      );
      // Middle natural size 0.8 m into 9.8 m: 12 copies.
      expect(spans, hasLength(14));
      final middles = spans.sublist(1, 13);
      for (final s in middles) {
        expect(s.srcStart, 10);
        expect(s.srcEnd, 90);
        expect(s.dstEnd - s.dstStart, closeTo(9.8 / 12, 1e-9));
      }
      expect(middles.last.dstEnd, 9.9);
      expect(spans.last.dstEnd, 10);
    });

    test('shrinks the ends and drops the middle when the dest is thin', () {
      final spans = sliceAxis(
        srcStart: 0,
        srcEnd: 100,
        insetStart: 0.1,
        insetEnd: 0.1,
        dstStart: 1,
        dstEnd: 1.1,
        pxPerMetre: 100,
        tile: true,
      );
      expect(spans, hasLength(2));
      expect(spans.first.dstEnd, closeTo(1.05, 1e-12));
      expect(spans.last.dstStart, closeTo(1.05, 1e-12));
    });

    test('returns nothing for an empty dest or source', () {
      List<SliceSpan> run(double src, double dst) => sliceAxis(
        srcStart: 0,
        srcEnd: src,
        insetStart: 0.1,
        insetEnd: 0.1,
        dstStart: 0,
        dstEnd: dst,
        pxPerMetre: 100,
      );
      expect(run(100, 0), isEmpty);
      expect(run(0, 1), isEmpty);
    });
  });

  group('NineSlice', () {
    late Image image;
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      image = await createTestImage(width: 256, height: 256);
    });

    test('drops the 1 px trim border and fills the dest exactly', () {
      final atlas = sceneAtlas(image, ['tile']);
      final slice = NineSlice(
        atlas: atlas,
        frame: atlas.frame('tile')!,
        insets: (left: 0.1, top: 0.1, right: 0.1, bottom: 0.1),
        tile: true,
      );
      expect(slice.source, const Rect.fromLTWH(1, 1, 128, 128));
      expect(slice.naturalSize, const Size(1, 1));
      const dest = Rect.fromLTWH(-5, -0.3, 10, 0.6);
      final pieces = slice.pieces(dest);
      final union = pieces
          .map((p) => p.$2)
          .reduce((a, b) => a.expandToInclude(b));
      expect(union, dest);
      // 0.6 m tall: two 0.1 m edges and one 0.4 m middle row; 9.8 m wide
      // middle of 0.8 m cells: 12 copies + 2 corners.
      expect(pieces, hasLength(3 * 14));
    });
  });
}
