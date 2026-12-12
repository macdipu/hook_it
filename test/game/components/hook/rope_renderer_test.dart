import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';

class _FakeEnds implements RopeEnds {
  @override
  bool isAttached = true;

  @override
  Vector2 endA = Vector2(0, 0);

  @override
  Vector2 endB = Vector2(2, 0);

  @override
  double maxLength = 2;
}

void main() {
  group('RopeRenderer', () {
    late _FakeEnds ends;
    late RopeRenderer renderer;

    setUp(() {
      ends = _FakeEnds();
      renderer = RopeRenderer(ends);
    });

    void frames(int n) {
      for (var i = 0; i < n; i++) {
        renderer.update(1 / 60);
      }
    }

    double sag() =>
        renderer.points.map((p) => p.y).reduce((a, b) => a > b ? a : b);

    test('has kRopeVisualSegments points pinned to the ends', () {
      frames(5);
      expect(renderer.points, hasLength(kRopeVisualSegments));
      expect(renderer.points.first, ends.endA);
      expect(renderer.points.last, ends.endB);
    });

    test('sags when slack', () {
      ends.maxLength = 4;
      frames(240);
      expect(sag(), greaterThan(0.5));
    });

    test('stays nearly straight when taut', () {
      frames(240);
      expect(sag(), lessThan(0.15));
    });

    test('clears its points while detached', () {
      frames(2);
      ends.isAttached = false;
      frames(1);
      expect(renderer.points, isEmpty);
    });
  });
}
