import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/branch_art.dart';
import 'package:hook_it/game/render/falling_platform_art.dart';
import 'package:hook_it/game/render/solid_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import 'art_test_game.dart';

final List<String> _platformFrames = [
  FallingPlatformArt.frameName(0),
  FallingPlatformArt.frameName(1),
];

const List<String> _branchFrames = [
  kBranchLimbFrame,
  kBranchRootFrame,
  kBranchTipFrame,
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

  group('HookItAtlas theme', () {
    test('owner looks in the theme first, then the atlas itself', () {
      final common = sceneAtlas(image, ['a', 'shared']);
      final theme = sceneAtlas(themeImage, ['b', 'shared']);
      final both = common.withTheme(theme);
      expect(both.theme, same(theme));
      expect(both.image, same(common.image));
      expect(both.owner('a'), same(both));
      expect(both.owner('b'), same(theme));
      expect(both.owner('shared'), same(theme));
      expect(both.owner('missing'), isNull);
      expect(common.owner('b'), isNull);
    });
  });

  group('SolidArt in a themed atlas', () {
    test('forest tiles replace wood and stone, others keep common', () {
      final common = sceneAtlas(image, [
        for (final m in SolidMaterial.values) SolidArt.frameName(m),
      ]);
      final theme = sceneAtlas(themeImage, kForestSolidTiles.values);
      final atlas = common.withTheme(theme);
      for (final m in SolidMaterial.values) {
        final art = SolidArt.resolve(atlas, m)!;
        final themed = kForestSolidTiles[m.name];
        expect(SolidArt.themedFrameName(m), themed);
        expect(
          art.box.atlas,
          themed == null ? same(atlas) : same(theme),
          reason: m.name,
        );
      }
      expect(
        SolidArt.themedFrameName(SolidMaterial.wood),
        'w2_forest_solid_tile_log',
      );
      expect(
        SolidArt.themedFrameName(SolidMaterial.stone),
        'w2_forest_solid_tile_earth',
      );
    });

    test('falls back to the common tile without a theme or its frame', () {
      final common = sceneAtlas(image, [
        SolidArt.frameName(SolidMaterial.wood),
      ]);
      expect(
        SolidArt.resolve(common, SolidMaterial.wood)!.box.atlas,
        same(common),
      );
      final emptyTheme = common.withTheme(sceneAtlas(themeImage, ['x']));
      expect(
        SolidArt.resolve(emptyTheme, SolidMaterial.wood)!.box.atlas,
        same(emptyTheme),
      );
      expect(SolidArt.resolve(null, SolidMaterial.wood), isNull);
    });
  });

  group('FallingPlatformArt', () {
    test('frame names', () {
      expect(
        FallingPlatformArt.frameName(0),
        'w2_forest_mechanism_falling_platform_00',
      );
      expect(
        FallingPlatformArt.frameName(1),
        'w2_forest_mechanism_falling_platform_01',
      );
    });

    test('needs both frames, from the atlas or its theme', () {
      expect(FallingPlatformArt.resolve(null), isNull);
      expect(
        FallingPlatformArt.resolve(sceneAtlas(image, [_platformFrames[0]])),
        isNull,
      );
      final theme = sceneAtlas(themeImage, _platformFrames);
      final art = FallingPlatformArt.resolve(
        sceneAtlas(image, const []).withTheme(theme),
      )!;
      expect(art.intact.atlas, same(theme));
      expect(art.cracked.frame, theme.frame(_platformFrames[1]));
      expect(art.intact.insets, kFallingPlatformInsets);
      expect(art.intact.tile, isTrue);
    });

    test('fills the platform rect in metres, centred on the body', () {
      final rect = FallingPlatformArt.rectFor(const Size(3, 0.4));
      expect(rect, const Rect.fromLTRB(-1.5, -0.2, 1.5, 0.2));
      final art = FallingPlatformArt.resolve(
        sceneAtlas(image, _platformFrames),
      )!;
      // Every piece lands inside the rect, and together they cover it.
      final pieces = art.intact.pieces(rect);
      final covered = pieces
          .map((p) => p.$2)
          .reduce((a, b) => a.expandToInclude(b));
      expect(covered.left, closeTo(rect.left, 1e-9));
      expect(covered.right, closeTo(rect.right, 1e-9));
      expect(covered.top, closeTo(rect.top, 1e-9));
      expect(covered.bottom, closeTo(rect.bottom, 1e-9));
    });

    test('renders both looks without error', () {
      final art = FallingPlatformArt.resolve(
        sceneAtlas(image, _platformFrames),
      )!;
      _draw((c) => art.render(c, const Size(2, 0.3)));
      _draw((c) => art.render(c, const Size(2, 0.3), cracked: true));
    });
  });

  group('branch geometry', () {
    test('branchTip follows the angle, clockwise on screen', () {
      final tip = branchTip(const Offset(1, 2), 2, math.pi / 2);
      expect(tip.dx, closeTo(1, 1e-12));
      expect(tip.dy, closeTo(4, 1e-12));
    });

    test('straight when there is no bend', () {
      final pts = branchArcPoints(Offset.zero, const Offset(2, 0), 0);
      expect(pts, hasLength(kBranchArcSegments + 1));
      expect(pts.first, Offset.zero);
      expect(pts.last, const Offset(2, 0));
      for (final p in pts) {
        expect(p.dy, 0);
      }
      expect(branchArcLength(2, 0), 2);
    });

    test('a clockwise bend bows the limb towards its rest side', () {
      const tip = Offset(2, 0);
      const bend = 0.6;
      final pts = branchArcPoints(Offset.zero, tip, bend, segments: 2);
      expect(pts.first, Offset.zero);
      expect(pts.last, tip);
      final mid = pts[1];
      // Symmetric arc: the middle point is on the chord's bisector...
      expect(mid.dx, closeTo(1, 1e-9));
      // ...above the chord (y down), by the sagitta r(1 - cos(bend/2)).
      final r = 2 / (2 * math.sin(bend / 2));
      expect(mid.dy, closeTo(-r * (1 - math.cos(bend / 2)), 1e-9));
      // The formula reaches the tip on its own (the last point is not
      // just snapped there).
      final fine = branchArcPoints(Offset.zero, tip, bend, segments: 1000);
      expect((fine[999] - tip).distance, lessThan(0.01));
      expect(branchArcLength(2, bend), greaterThan(2));
    });

    test('an anticlockwise bend bows the other way', () {
      final mid = branchArcPoints(
        Offset.zero,
        const Offset(2, 0),
        -0.6,
        segments: 2,
      )[1];
      expect(mid.dy, greaterThan(0));
    });
  });

  group('BranchArt', () {
    test('needs all three frames, from the atlas or its theme', () {
      expect(BranchArt.resolve(null), isNull);
      expect(
        BranchArt.resolve(sceneAtlas(image, _branchFrames.take(2))),
        isNull,
      );
      final theme = sceneAtlas(themeImage, _branchFrames);
      final art = BranchArt.resolve(
        sceneAtlas(image, const []).withTheme(theme),
      )!;
      expect(art.limb.atlas, same(theme));
      expect(art.root.atlas, same(theme));
      expect(art.tip.atlas, same(theme));
    });

    test('limb keeps its ends and stretches the middle', () {
      final art = BranchArt.resolve(sceneAtlas(image, _branchFrames))!;
      // Fixture frames are 1 m (128 px) wide.
      expect(art.thickness, closeTo(1, 1e-9));
      final src = art.limb.source;
      const arc = 3.0;
      expect(art.sourceXAt(0, arc), closeTo(src.left, 1e-9));
      expect(art.sourceXAt(arc, arc), closeTo(src.right, 1e-9));
      // The root end keeps its size: 0.1 m in = 0.1 m of sprite.
      expect(
        art.sourceXAt(kBranchLimbEndInset, arc),
        closeTo(src.left + kBranchLimbEndInset * 128, 1e-9),
      );
      expect(
        art.sourceXAt(arc - kBranchLimbEndInset, arc),
        closeTo(src.right - kBranchLimbEndInset * 128, 1e-9),
      );
      // Half way along is half way through the sprite.
      expect(art.sourceXAt(arc / 2, arc), closeTo(src.center.dx, 1e-9));
    });

    test('renders straight, bent and pointing left without error', () {
      final art = BranchArt.resolve(sceneAtlas(image, _branchFrames))!;
      _draw((c) => art.render(c, root: Offset.zero, tip: const Offset(2, 0)));
      _draw(
        (c) => art.render(
          c,
          root: const Offset(1, 1),
          tip: branchTip(const Offset(1, 1), 2, 0.4),
          bend: 0.4,
        ),
      );
      _draw(
        (c) => art.render(
          c,
          root: Offset.zero,
          tip: const Offset(-2, 0.5),
          bend: -0.3,
        ),
      );
      _draw((c) => art.render(c, root: Offset.zero, tip: Offset.zero));
    });
  });
}
