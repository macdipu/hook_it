import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/payload_art.dart';

import 'atlas_fixture.dart';

/// Records the image draws; every other call is a no-op.
class _RecordingCanvas extends Fake implements Canvas {
  final List<(Rect src, BlendMode blend, double rotation)> draws = [];
  double _rotation = 0;
  final List<double> _stack = [];

  @override
  void save() => _stack.add(_rotation);

  @override
  void restore() => _rotation = _stack.removeLast();

  @override
  void translate(double dx, double dy) {}

  @override
  void rotate(double radians) => _rotation += radians;

  @override
  void drawImageRect(Image image, Rect src, Rect dst, Paint paint) =>
      draws.add((src, paint.blendMode, _rotation));
}

void main() {
  late Image image;

  setUpAll(() async {
    image = await createTestImage(width: 64, height: 64);
  });

  HookItAtlas atlasOf(Map<String, Map<String, Object?>> frames) => HookItAtlas(
    data: AtlasData.parse(atlasJson(frames, pxPerMetre: 16)),
    image: image,
  );

  // 32 boxy frames: frame i has its x at i so draws can be told apart.
  final boxFrames = {
    for (var i = 0; i < 32; i++)
      'common_payload_wood_box_${i.toString().padLeft(2, '0')}': frameJson(
        x: i.toDouble(),
      ),
    'common_payload_wood_box_shadow': frameJson(y: 40, pass: 'shadow'),
  };
  final ballFrames = {
    'common_payload_rubber_ball_albedo': frameJson(y: 10, pass: 'albedo'),
    'common_payload_rubber_ball_shading': frameJson(
      y: 20,
      pass: 'shading',
      blend: 'hardLight',
    ),
    'common_payload_rubber_ball_shadow': frameJson(y: 30, pass: 'shadow'),
  };

  test('frame prefixes are snake_case kind names', () {
    expect(
      PayloadArt.framePrefix(PayloadKind.boomBarrel),
      'common_payload_boom_barrel',
    );
  });

  group('resolve', () {
    test('numbered frames make boxy art', () {
      final art = PayloadArt.resolve(atlasOf(boxFrames), PayloadKind.woodBox);
      expect(art, isA<BoxyPayloadArt>());
      expect((art! as BoxyPayloadArt).frames, hasLength(32));
      expect(art.shadow, isNotNull);
    });

    test('an albedo frame makes round art', () {
      final art = PayloadArt.resolve(
        atlasOf(ballFrames),
        PayloadKind.rubberBall,
      );
      expect(art, isA<RoundPayloadArt>());
      expect((art! as RoundPayloadArt).shading, isNotNull);
    });

    test('is null without an atlas or without frames for the kind', () {
      expect(PayloadArt.resolve(null, PayloadKind.woodBox), isNull);
      expect(
        PayloadArt.resolve(atlasOf(ballFrames), PayloadKind.woodBox),
        isNull,
      );
    });

    test('world size is source size / px per metre', () {
      final art = PayloadArt.resolve(atlasOf(boxFrames), PayloadKind.woodBox)!;
      // frameJson sources are 16 × 20 px at 16 px/m.
      expect(art.worldSize, Vector2(1, 1.25));
    });
  });

  group('render', () {
    test('boxy: shadow first, then the frame nearest the angle', () {
      final art =
          PayloadArt.resolve(atlasOf(boxFrames), PayloadKind.woodBox)!
              as BoxyPayloadArt;
      final canvas = _RecordingCanvas();
      const step = 2 * math.pi / 32;
      art.render(
        canvas,
        position: Vector2(1, 2),
        angle: -3 * step - 0.01,
        shadowAt: Vector2(1, 3),
      );
      expect(canvas.draws, hasLength(2));
      expect(canvas.draws[0].$1.top, 40); // shadow, unrotated
      expect(canvas.draws[0].$3, 0);
      expect(canvas.draws[1].$1.left, 29); // frame 29 = -3 steps
      expect(canvas.draws[1].$3, closeTo(-0.01, 1e-9)); // small remainder
    });

    test('round: shadow, albedo rotated, then hard-light shading', () {
      final art = PayloadArt.resolve(
        atlasOf(ballFrames),
        PayloadKind.rubberBall,
      )!;
      final canvas = _RecordingCanvas();
      art.render(
        canvas,
        position: Vector2.zero(),
        angle: 1.2,
        shadowAt: Vector2(0, 1),
      );
      expect([for (final d in canvas.draws) d.$1.top], [30, 10, 20]);
      expect(canvas.draws[1].$3, 1.2);
      expect(canvas.draws[2].$3, 0);
      expect(canvas.draws[2].$2, BlendMode.hardLight);
      expect(canvas.draws[1].$2, BlendMode.srcOver);
    });

    test('no shadow without a surface point or at zero opacity', () {
      final art = PayloadArt.resolve(
        atlasOf(ballFrames),
        PayloadKind.rubberBall,
      )!;
      final canvas = _RecordingCanvas();
      art
        ..render(canvas, position: Vector2.zero(), angle: 0)
        ..render(
          canvas,
          position: Vector2.zero(),
          angle: 0,
          shadowAt: Vector2.zero(),
          shadowOpacity: 0,
        );
      expect(canvas.draws.where((d) => d.$1.top == 30), isEmpty);
    });
  });
}
