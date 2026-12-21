import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/hazard_art.dart';
import 'package:hook_it/game/render/mechanism_art.dart';
import 'package:hook_it/game/render/slice_art.dart';
import 'package:hook_it/game/render/zone_art.dart';

import 'art_test_game.dart';

const List<String> _leverFrames = [
  kLeverBaseFrame,
  kLeverArmFrame,
  kLeverHandleFrame,
];

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  group('LeverArt', () {
    test('needs all three frames', () {
      expect(LeverArt.resolve(null), isNull);
      expect(
        LeverArt.resolve(sceneAtlas(image, [kLeverBaseFrame, kLeverArmFrame])),
        isNull,
      );
      expect(LeverArt.resolve(sceneAtlas(image, _leverFrames)), isNotNull);
    });

    test('the arm runs from behind the pivot to the tip, in metres', () {
      final art = LeverArt.resolve(sceneAtlas(image, _leverFrames))!;
      final rect = art.armRect(1.2);
      expect(rect.left, closeTo(-1.2 - kLeverArmOverhang, 1e-9));
      expect(rect.right, 0);
      // The fixture frame's silhouette is 1 m (128 px) tall.
      expect(rect.height, closeTo(1, 1e-9));
      expect(rect.center.dy, closeTo(0, 1e-9));
    });

    test('renders without error', () {
      final art = LeverArt.resolve(sceneAtlas(image, _leverFrames))!;
      final recorder = PictureRecorder();
      art.render(Canvas(recorder), length: 1, angle: 0.5);
      recorder.endRecording().dispose();
    });
  });

  group('SliceArt', () {
    test('turns only when the rectangle runs across the sprite', () {
      final atlas = sceneAtlas(image, [kGateFrame]);
      final gate = SliceArt.resolve(
        atlas,
        kGateFrame,
        insets: kGateInsets,
        vertical: true,
      )!;
      expect(gate.turnsFor(const Rect.fromLTWH(0, 0, 0.3, 2.2)), isFalse);
      expect(gate.turnsFor(const Rect.fromLTWH(0, 0, 2.2, 0.3)), isTrue);
      final bar = SliceArt.resolve(atlas, kGateFrame, insets: kGateInsets)!;
      expect(bar.turnsFor(const Rect.fromLTWH(0, 0, 2.2, 0.3)), isFalse);
    });

    test('is null without its frame', () {
      expect(
        SliceArt.resolve(
          sceneAtlas(image, []),
          kGateFrame,
          insets: kGateInsets,
        ),
        isNull,
      );
    });
  });

  group('ButtonArt', () {
    test('needs both frames and rests on the sensor bottom', () {
      expect(
        ButtonArt.resolve(sceneAtlas(image, ['${kButtonFrameBase}_00'])),
        isNull,
      );
      final art = ButtonArt.resolve(
        sceneAtlas(image, ['${kButtonFrameBase}_00', '${kButtonFrameBase}_01']),
      )!;
      const sensor = Rect.fromLTRB(-0.6, -0.2, 0.6, 0.2);
      final plate = art.plateRect(sensor, pressed: true);
      expect(plate.left, sensor.left);
      expect(plate.right, sensor.right);
      expect(plate.bottom, sensor.bottom);
      expect(plate.height, closeTo(1, 1e-9));
    });
  });

  group('springFrameIndex', () {
    test('rests before any fire and after the bounce', () {
      expect(springFrameIndex(null, 3), 0);
      expect(springFrameIndex(kSpringBounceSeconds, 3), 0);
      expect(springFrameIndex(10, 3), 0);
    });

    test('compresses at once, then eases back', () {
      expect(springFrameIndex(0, 3), 2);
      expect(springFrameIndex(kSpringBounceSeconds * 0.5, 3), 1);
      expect(springFrameIndex(kSpringBounceSeconds * 0.9, 3), 0);
      expect(springFrameIndex(0, 1), 0);
    });
  });

  group('SpikesArt', () {
    test('tiles a whole number of 1 m tiles over the strip', () {
      final art = SpikesArt.resolve(sceneAtlas(image, [kSpikesFrame]))!;
      expect(art.tileLength, closeTo(1, 1e-9));
      final tiles = art.tiles(9.4, 0.6);
      expect(tiles, hasLength(9));
      expect(tiles.first.left, closeTo(-4.7, 1e-9));
      expect(tiles.last.right, closeTo(4.7, 1e-9));
      expect(tiles.every((t) => t.height == 0.6), isTrue);
      expect(art.tiles(0.4, 0.5), hasLength(1));
      expect(art.tiles(0, 0.5), isEmpty);
      expect(SpikesArt.resolve(null), isNull);
    });
  });

  group('electricArcPoints', () {
    const from = Offset(1, 2);
    const to = Offset(4, 2);

    test('keeps the ends and stays within the amplitude', () {
      final pts = electricArcPoints(from, to, 3);
      expect(pts.first, from);
      expect(pts.last, to);
      expect(pts.length, greaterThan(2));
      for (final p in pts) {
        expect((p.dy - 2).abs(), lessThanOrEqualTo(kElectricArcAmplitude));
      }
    });

    test('is deterministic and changes with the step', () {
      expect(electricArcPoints(from, to, 5), electricArcPoints(from, to, 5));
      expect(
        electricArcPoints(from, to, 5),
        isNot(electricArcPoints(from, to, 6)),
      );
      expect(electricArcPoints(from, from, 0), [from, from]);
    });
  });

  group('FireArt', () {
    test('tongues are deterministic and per metre', () {
      final fire = FireArt(const Rect.fromLTWH(0, 0, 2, 1));
      expect(fire.tongues(0.3), hasLength((2 * kFireTonguesPerMetre).round()));
      expect(
        fire.tongues(0.3).first.getBounds(),
        fire.tongues(0.3).first.getBounds(),
      );
    });
  });

  group('WaterArt', () {
    test('the surface offset wraps within one tile', () {
      expect(WaterArt.surfaceOffset(0), 0);
      for (final t in [0.1, 2.5, 100.0]) {
        final o = WaterArt.surfaceOffset(t);
        expect(o, greaterThanOrEqualTo(0));
        expect(o, lessThan(kWaterSurfaceTileMetres));
      }
    });

    test('surface tiles cover the zone width', () {
      const rect = Rect.fromLTWH(-1.5, -0.9, 3, 1.8);
      final art = WaterArt(rect, null);
      for (final t in [0.0, 0.7, 3.2]) {
        final xs = art.tileCentres(t);
        expect(
          xs.first - kWaterSurfaceTileMetres / 2,
          lessThanOrEqualTo(rect.left),
        );
        expect(
          xs.last + kWaterSurfaceTileMetres / 2,
          greaterThanOrEqualTo(rect.right),
        );
      }
    });

    test('renders the code-drawn surface without the strip', () {
      const rect = Rect.fromLTWH(-1.5, -0.9, 3, 1.8);
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      WaterArt(rect, null).render(canvas, 1.5);
      recorder.endRecording().dispose();
    });
  });

  group('windStreaks', () {
    const rect = Rect.fromLTWH(-1, -2.5, 2, 5);
    const up = Offset(0, -1);

    test('fills the zone with deterministic streaks', () {
      final a = windStreaks(rect, up, 1.3, 2);
      final b = windStreaks(rect, up, 1.3, 2);
      expect(a.length, (2 * 5 * kWindStreaksPerSquareMetre).ceil());
      for (var i = 0; i < a.length; i++) {
        expect(a[i].from, b[i].from);
        expect(a[i].opacity, inInclusiveRange(0, 1));
        expect(
          (a[i].to - a[i].from).distance,
          closeTo(kWindStreakLength, 1e-9),
        );
        // Lanes stay inside the zone across the wind.
        expect(a[i].from.dx, inInclusiveRange(rect.left, rect.right));
      }
    });

    test('streaks drift downwind with time', () {
      final a = windStreaks(rect, up, 0, 1);
      final b = windStreaks(rect, up, 0.1, 1);
      // Streak 0 has not wrapped yet: it moved 0.1 m up.
      expect(b[0].from.dy - a[0].from.dy, closeTo(-0.1, 1e-9));
      expect(b[0].from.dx, a[0].from.dx);
    });

    test('no streaks without a direction or area', () {
      expect(windStreaks(rect, Offset.zero, 0, 1), isEmpty);
      expect(windStreaks(Rect.zero, up, 0, 1), isEmpty);
    });

    test('the drift speed follows the strength within limits', () {
      expect(windStreakSpeed(0), kWindStreakMinSpeed);
      expect(windStreakSpeed(100), kWindStreakMaxSpeed);
      expect(
        windStreakSpeed(6),
        closeTo(6 * kWindStreakSpeedPerStrength, 1e-9),
      );
    });
  });
}
