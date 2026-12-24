import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/cog_art.dart';
import 'package:hook_it/game/render/conveyor_art.dart';
import 'package:hook_it/game/render/factory_barrier_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/nine_slice.dart';
import 'package:hook_it/game/render/pulley_art.dart';
import 'package:hook_it/game/render/scroll_strip.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import 'art_test_game.dart';

final List<String> _conveyorFrames = [
  kConveyorBeltFrame,
  kConveyorPanelFrame,
  kConveyorRollerFrame,
  ConveyorArt.chevronFrame(lit: false),
  ConveyorArt.chevronFrame(lit: true),
];
const List<String> _cogFrames = [kCogBodyFrame, kCogToothFrame, kCogHubFrame];
const List<String> _pulleyFrames = [
  kPulleyPlatformFrame,
  kPulleyWheelFrame,
  kPulleyMountFrame,
  kPulleyCableFrame,
];
final List<String> _barrierFrames = [
  FactoryBarrierArt.frameName(live: true),
  FactoryBarrierArt.frameName(live: false),
];

void _draw(void Function(Canvas canvas) paint) {
  final recorder = PictureRecorder();
  paint(Canvas(recorder));
  recorder.endRecording().dispose();
}

void main() {
  late Image image;
  late Image themeImage;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
    themeImage = await createTestImage(width: 256, height: 256);
  });

  HookItAtlas themed(Iterable<String> names) =>
      sceneAtlas(image, const []).withTheme(sceneAtlas(themeImage, names));

  test('every art class needs all its frames, found in the world atlas', () {
    final cases = <(List<String>, Object? Function(HookItAtlas?))>[
      (_conveyorFrames, ConveyorArt.resolve),
      (_cogFrames, CogArt.resolve),
      (_pulleyFrames, PulleyArt.resolve),
      (_barrierFrames, FactoryBarrierArt.resolve),
    ];
    for (final (frames, resolve) in cases) {
      expect(resolve(null), isNull);
      expect(resolve(themed(frames)), isNotNull);
      for (final missing in frames) {
        expect(
          resolve(themed(frames.where((f) => f != missing))),
          isNull,
          reason: missing,
        );
      }
    }
  });

  group('SolidArt in the factory', () {
    test('metal, stone and wood use factory tiles, others keep common', () {
      final common = sceneAtlas(image, [
        for (final m in SolidMaterial.values) SolidArt.frameName(m),
      ]);
      final theme = sceneAtlas(themeImage, kFactorySolidTiles.values);
      final atlas = common.withTheme(theme);
      for (final m in SolidMaterial.values) {
        final box = SolidArt.resolve(atlas, m)!.box;
        final isFactory = kFactorySolidTiles.containsKey(m.name);
        expect(box.atlas, same(isFactory ? theme : atlas), reason: m.name);
        expect(box.crop, isFactory, reason: m.name);
      }
    });
  });

  group('sliceAxis crop', () {
    List<SliceSpan> axis(double length, {required bool crop}) => sliceAxis(
      srcStart: 0,
      srcEnd: 100,
      insetStart: 0.1,
      insetEnd: 0.1,
      dstStart: 0,
      dstEnd: length,
      pxPerMetre: 100,
      tile: true,
      crop: crop,
    );

    test('cuts a short middle instead of squeezing it', () {
      final middle = axis(0.5, crop: true)[1];
      expect(middle.srcStart, closeTo(10, 1e-9));
      expect(middle.srcEnd - middle.srcStart, closeTo(30, 1e-9));
      expect(middle.dstEnd - middle.dstStart, closeTo(0.3, 1e-9));
      // Without crop the whole 80 px middle is squeezed in, as before.
      final squeezed = axis(0.5, crop: false)[1];
      expect(squeezed.srcEnd - squeezed.srcStart, closeTo(80, 1e-9));
    });

    test('changes nothing when the middle has room', () {
      expect(axis(3, crop: true), axis(3, crop: false));
    });
  });

  group('scrollPieces', () {
    test('cover the run without gaps and show (x - phase) mod 1', () {
      for (final phase in [0.0, 0.3, -0.3, 1.0, 17.45, -4.2]) {
        final pieces = scrollPieces(2.6, phase);
        var x = 0.0;
        for (final p in pieces) {
          expect(p.dst, closeTo(x, 1e-9));
          expect(p.src + p.length, lessThanOrEqualTo(1 + 1e-9));
          final want = (x - phase) % 1;
          final off = (p.src - want).abs();
          expect(math.min(off, 1 - off), closeTo(0, 1e-9));
          x += p.length;
        }
        expect(x, closeTo(2.6, 1e-9));
      }
      expect(scrollPieces(0, 1), isEmpty);
    });

    test('a positive phase moves the pattern right', () {
      // The strip's start, at x = 0 before, is at x = 0.2 after 0.2 m.
      expect(scrollPieces(1, 0).first.src, 0);
      final moved = scrollPieces(1, 0.2);
      expect(moved[1].src, 0);
      expect(moved[1].dst, closeTo(0.2, 1e-9));
    });
  });

  group('ConveyorArt', () {
    const size = Size(4, 0.3);

    test('fills the conveyor rect with a whole number of cleats', () {
      final loop = ConveyorLoop(ConveyorArt.rectFor(size));
      expect(loop.rect, const Rect.fromLTRB(-2, -0.15, 2, 0.15));
      expect(loop.radius, 0.15);
      expect(loop.left, const Offset(-1.85, 0));
      expect(loop.right, const Offset(1.85, 0));
      expect(loop.cleats * loop.pitch, closeTo(loop.length, 1e-9));
      expect(loop.pitch, closeTo(kConveyorCleatPitch, 0.02));
    });

    test('cleats go clockwise round both rollers for a positive phase', () {
      // 0.25 m belt radius: half a turn holds several cleats.
      final loop = ConveyorLoop(ConveyorArt.rectFor(const Size(4, 1)));
      for (final onRight in [true, false]) {
        final before = loop.rollerCleats(0.01, onRight: onRight);
        final after = loop.rollerCleats(0.02, onRight: onRight);
        expect(before, isNotEmpty);
        expect(after[1] - before[1], closeTo(0.01 / loop.radius, 1e-9));
      }
    });

    test('the gap in the lamps steps right with a positive phase', () {
      List<int> dark(double phase) => [
        for (var i = 0; i < 6; i++)
          if (!ConveyorArt.chevronLit(i, phase, 0.4)) i,
      ];
      expect(dark(0), [0, 3]);
      expect(dark(0.41), [1, 4]);
      expect(dark(0.81), [2, 5]);
      expect(dark(-0.01), [2, 5]);
    });

    test('lamps are evenly spaced, none on a short belt', () {
      expect(ConveyorArt.chevronCentres(-1, 1, 0.5), [
        -0.75,
        -0.25,
        0.25,
        0.75,
      ]);
      expect(ConveyorArt.chevronCentres(0, 0.3, 0.4), isEmpty);
    });

    test('renders running, stopped, reversed, still and tiny', () {
      final art = ConveyorArt.resolve(themed(_conveyorFrames))!;
      for (final s in const [size, Size(4, 1), Size(0.3, 0.3), Size(0.2, 1)]) {
        for (final (speed, running, reduce) in [
          (2.0, true, false),
          (-2.0, true, false),
          (2.0, false, false),
          (2.0, true, true),
          (0.0, true, false),
        ]) {
          _draw(
            (c) => art.render(
              c,
              s,
              phase: speed * 1.7,
              speed: speed,
              running: running,
              reduceMotion: reduce,
            ),
          );
        }
      }
    });
  });

  group('CogArt', () {
    test('teeth fit the pitch and reach the radius for any count', () {
      for (final radius in [0.3, 0.8, 2.0]) {
        for (final teeth in [3, 6, 8, 13, 40]) {
          final s = cogShape(radius, teeth);
          final pitch = 2 * math.pi * s.rootRadius / teeth;
          expect(s.rootRadius, greaterThan(radius * 0.5));
          expect(s.rootRadius, lessThan(radius));
          expect(s.toothWidth, lessThan(pitch));
          expect(s.toothWidth, greaterThan(0));
        }
      }
      // The default eight teeth: a fifth of the radius tall.
      expect(cogShape(1, 8).rootRadius, closeTo(0.8, 1e-9));
    });

    test('tooth 0 points along +x and teeth turn with the cog', () {
      expect(CogArt.toothAngle(0, 8, 0), 0);
      expect(CogArt.toothAngle(2, 8, 0), closeTo(math.pi / 2, 1e-12));
      expect(CogArt.toothAngle(0, 8, 0.3), 0.3);
    });

    test('renders any tooth count and a given shape', () {
      final art = CogArt.resolve(themed(_cogFrames))!;
      for (final teeth in [3, 8, 24]) {
        _draw((c) => art.render(c, radius: 0.7, teeth: teeth, angle: 1.2));
      }
      _draw(
        (c) => art.render(
          c,
          radius: 1,
          teeth: 8,
          angle: 0,
          shape: (rootRadius: 0.7, toothWidth: 0.3),
        ),
      );
    });
  });

  group('PulleyRig', () {
    PulleyRig rig({
      Offset a = const Offset(2, 10),
      Offset b = const Offset(7, 11),
      double travelA = 2,
      double travelB = 2,
    }) => PulleyRig(
      startA: a,
      startB: b,
      sizeA: const Size(2, 0.3),
      sizeB: const Size(2, 0.3),
      travelA: travelA,
      travelB: travelB,
    );

    test('cables fall straight onto the trays from the outer sides', () {
      final r = rig();
      expect(r.wheelA.dx - r.wheelRadius, closeTo(2, 1e-9));
      expect(r.wheelB.dx + r.wheelRadius, closeTo(7, 1e-9));
      expect(r.wheelA.dy, r.wheelB.dy);
      final swapped = rig(a: const Offset(7, 10), b: const Offset(2, 11));
      expect(swapped.wheelA.dx + swapped.wheelRadius, closeTo(7, 1e-9));
      expect(swapped.wheelB.dx - swapped.wheelRadius, closeTo(2, 1e-9));
    });

    test('sheaves clear both trays at full travel, inside the level', () {
      final r = rig(travelB: 4);
      // B reaches highest: its top edge at 11 - 0.15 - 4.
      expect(
        r.wheelA.dy + r.wheelRadius + kPulleySlingHeight,
        lessThan(11 - 0.15 - 4),
      );
      expect(rig(a: const Offset(2, 1)).wheelA.dy, kPulleyWheelMinY);
    });

    test('close trays get smaller sheaves that do not overlap', () {
      final r = rig(b: const Offset(2.8, 10));
      expect(r.wheelRadius, lessThan(kPulleyWheelRadius));
      expect(
        r.wheelB.dx - r.wheelA.dx,
        greaterThanOrEqualTo(2 * r.wheelRadius - 1e-9),
      );
    });

    test('both sheaves turn the way the cable runs', () {
      final r = rig();
      // A on the left sinks, B rises: both turn anticlockwise together.
      expect(r.angleA(0.3), closeTo(-0.3 / r.wheelRadius, 1e-9));
      expect(r.angleB(-0.3), closeTo(r.angleA(0.3), 1e-9));
      expect(r.angleA(0), 0);
    });

    test('renders at rest, moved, swapped and stacked', () {
      final art = PulleyArt.resolve(themed(_pulleyFrames))!;
      for (final r in [
        rig(),
        rig(a: const Offset(7, 10), b: const Offset(2, 11)),
        rig(a: const Offset(4, 5), b: const Offset(4, 9)),
        rig(a: const Offset(2, 0.6)),
      ]) {
        for (final d in [0.0, 1.0, -1.0]) {
          _draw(
            (c) => art.render(
              c,
              r,
              centreA: r.startA + Offset(0, d),
              centreB: r.startB - Offset(0, d),
            ),
          );
        }
      }
    });
  });

  group('FactoryBarrierArt', () {
    test('live and off use different emitters', () {
      expect(_barrierFrames, [
        'w3_factory_hazard_barrier_node_00',
        'w3_factory_hazard_barrier_node_01',
      ]);
      final art = FactoryBarrierArt.resolve(themed(_barrierFrames))!;
      expect(art.live.frame, isNot(same(art.off.frame)));
    });

    test('off dots lie strictly between the emitters', () {
      final dots = FactoryBarrierArt.offDots(Offset.zero, const Offset(0, 3));
      expect(dots, hasLength(9));
      expect(dots.first.dy, closeTo(0.3, 1e-9));
      expect(dots.last.dy, closeTo(2.7, 1e-9));
      expect(FactoryBarrierArt.offDots(Offset.zero, Offset.zero), isEmpty);
    });

    test('renders both states, any direction, and a zero length', () {
      final art = FactoryBarrierArt.resolve(themed(_barrierFrames))!;
      for (final to in const [Offset(0, 3), Offset(-2, 1), Offset.zero]) {
        for (final live in [true, false]) {
          _draw(
            (c) => art.render(c, Offset.zero, to, live: live, seconds: 1.3),
          );
        }
      }
    });
  });
}
