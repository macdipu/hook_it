import 'package:flame/extensions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/ui_constants.dart';
import 'package:hook_it/game/components/targets/target_markers.dart';

void main() {
  group('targetMarkersFor', () {
    const kinds = {
      'p1': PayloadKind.ironBall,
      'p2': PayloadKind.woodBox,
      'p3': PayloadKind.ironBall,
    };

    test('empty accepts gives no markers', () {
      expect(targetMarkersFor(const [], kinds), isEmpty);
    });

    test('payload ids become kind markers, in order', () {
      expect(targetMarkersFor(const ['p2', 'p1'], kinds), const [
        PayloadKindMarker(PayloadKind.woodBox),
        PayloadKindMarker(PayloadKind.ironBall),
      ]);
    });

    test('tag entries become tag markers', () {
      expect(targetMarkersFor(const ['tag:iron', 'p2'], kinds), const [
        TagMarker('iron'),
        PayloadKindMarker(PayloadKind.woodBox),
      ]);
    });

    test('equal markers are kept once', () {
      expect(
        targetMarkersFor(const ['p1', 'p3', 'tag:a', 'tag:a'], kinds),
        const [PayloadKindMarker(PayloadKind.ironBall), TagMarker('a')],
      );
    });

    test('an id the level does not define gives an unknown marker', () {
      expect(targetMarkersFor(const ['ghost'], kinds), const [
        UnknownPayloadMarker('ghost'),
      ]);
    });

    test('tag letter is the first character, upper case', () {
      expect(const TagMarker('crate').letter, 'C');
      expect(const TagMarker('').letter, '?');
    });
  });

  group('layoutTargetMarkers', () {
    test('one row centred above the top edge', () {
      final size = Vector2(2, 1.6);
      final centres = layoutTargetMarkers(3, size);
      const y = -0.8 - kTargetMarkerGap - kTargetMarkerRadius;
      expect(centres, hasLength(3));
      for (final c in centres) {
        expect(c.y, closeTo(y, 1e-6));
        // Fully above the target.
        expect(c.y + kTargetMarkerRadius, lessThan(-size.y / 2));
      }
      expect(centres[0].x, closeTo(-kTargetMarkerSpacing, 1e-6));
      expect(centres[1].x, closeTo(0, 1e-6));
      expect(centres[2].x, closeTo(kTargetMarkerSpacing, 1e-6));
    });

    test('no markers, no centres', () {
      expect(layoutTargetMarkers(0, Vector2(1, 1)), isEmpty);
    });
  });
}
