import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/factory_background.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the skyline spans the level, chimneys above the roofs', () {
    Path line() => factorySkyline(
      width: 10,
      roof: 8,
      bottom: 17,
      shed: 2,
      saw: 0.8,
      chimney: 2.5,
    );
    final bounds = line().getBounds();
    expect(line().getBounds(), bounds);
    expect(bounds.left, lessThanOrEqualTo(0));
    expect(bounds.right, greaterThanOrEqualTo(10));
    expect(bounds.bottom, 17);
    final mouths = factoryChimneys(width: 10, roof: 8, shed: 2, chimney: 2.5);
    expect(mouths, isNotEmpty);
    for (final m in mouths) {
      expect(m.dx, inInclusiveRange(0, 10));
      expect(m.dy, lessThan(8 - 0.8));
      expect(m.dy, greaterThanOrEqualTo(8 - 2.5));
    }
  });

  test('steam is deterministic, rises, swells and is unseen as it loops', () {
    for (var i = 0; i < kFactorySteamPuffs; i++) {
      for (final t in [0.0, 1.7, 40.3]) {
        final puff = factorySteamPuff(i, t);
        expect(factorySteamPuff(i, t), puff);
        expect(puff.opacity, inInclusiveRange(0, 1));
        expect(puff.offset.dy, inInclusiveRange(-kFactorySteamRise, 0));
        expect(
          puff.radius,
          inInclusiveRange(kFactorySteamStartRadius, kFactorySteamEndRadius),
        );
      }
    }
    expect(factorySteamPuff(0, 0).opacity, 0);
    expect(
      factorySteamPuff(0, kFactorySteamSeconds * 0.9999).opacity < 0.01,
      isTrue,
    );
  });

  test('cog silhouettes reach their radius', () {
    final bounds = factoryCogSilhouette(1.5, 16).getBounds();
    expect(bounds.width, closeTo(3, 0.06));
    expect(bounds.center.dx, closeTo(0, 0.05));
  });

  test('renders, resizes and renders again after dispose', () {
    final background = FactoryBackground();
    void draw(Size size, double seconds) {
      final recorder = PictureRecorder();
      background.render(Canvas(recorder), size, seconds);
      recorder.endRecording().dispose();
    }

    draw(const Size(10, 17.78), 0);
    draw(const Size(10, 17.78), 2.5);
    draw(const Size(14, 20), 2.5);
    background.dispose();
    draw(const Size(10, 17.78), 3);
    background.dispose();
  });
}
