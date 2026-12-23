import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/theme_background.dart';
import 'package:hook_it/game/render/world_theme.dart';

void _draw(ThemeBackground bg) {
  final recorder = PictureRecorder();
  bg.render(Canvas(recorder));
  recorder.endRecording().dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('forestTreeline', () {
    test('is the same for the same arguments and spans the level', () {
      Path line() => forestTreeline(
        width: 10,
        baseline: 8,
        bottom: 17,
        height: 2,
        bumpWidth: 2.5,
        sway: 0.05,
      );
      final a = line().getBounds();
      final b = line().getBounds();
      expect(a, b);
      expect(a.left, lessThanOrEqualTo(0));
      expect(a.right, greaterThanOrEqualTo(10));
      expect(a.bottom, 17);
      // Crowns rise above the baseline, never above baseline - height.
      expect(a.top, lessThan(8));
      expect(a.top, greaterThanOrEqualTo(8 - 2 - 1e-9));
    });
  });

  group('fireflies', () {
    const size = Size(10, 17.78);

    test('count scales with the level and is capped', () {
      expect(
        fireflyCount(size),
        (10 * 17.78 * kForestFirefliesPerSquareMetre).round(),
      );
      expect(fireflyCount(const Size(100, 100)), kForestFireflyMax);
    });

    test('are deterministic, stay near their home and in the lower part', () {
      final n = fireflyCount(size);
      for (var i = 0; i < n; i++) {
        final a = fireflyAt(i, n, size, 3.25);
        final b = fireflyAt(i, n, size, 3.25);
        expect(a.position, b.position);
        expect(a.glow, inInclusiveRange(0, 1));
        final home = fireflyAt(i, n, size, 0).position;
        // Two loops of kForestFireflyDrift at most (from time 0 to now).
        expect(
          (a.position - home).distance,
          lessThanOrEqualTo(4 * kForestFireflyDrift),
        );
        expect(a.position.dx, inInclusiveRange(-1, size.width + 1));
        expect(
          a.position.dy,
          inInclusiveRange(size.height * 0.33 - 1, size.height + 1),
        );
      }
    });
  });

  group('ThemeBackground', () {
    test('is cosmetic: a plain component behind every layer', () {
      final bg = ThemeBackground(
        theme: WorldTheme.forest,
        levelSize: Vector2(10, 17.78),
      );
      expect(bg, isNot(isA<BodyComponent>()));
      expect(bg.priority, kThemeBackgroundPriority);
      expect(bg.size, Vector2(10, 17.78));
    });

    test('its clock runs, and is held at 0 with reduced motion', () {
      var reduce = false;
      final bg = ThemeBackground(
        theme: WorldTheme.forest,
        levelSize: Vector2(10, 17.78),
        reduceMotion: () => reduce,
      )..update(0.5);
      expect(bg.seconds, 0.5);
      reduce = true;
      bg.update(0.5);
      expect(bg.seconds, 0);
    });

    test('renders every theme without error', () {
      for (final theme in WorldTheme.values) {
        final bg = ThemeBackground(theme: theme, levelSize: Vector2(10, 17.78))
          ..update(1);
        _draw(bg);
        _draw(bg); // second frame reuses the recorded sky
        bg.onRemove();
      }
    });
  });
}
