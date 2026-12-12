import 'dart:ui';

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/render_math.dart';

/// The sprites of one payload kind, resolved from the common atlas
/// (docs/14-art-pipeline.md §3, ADR-0015).
///
/// Visual only. Draws from a pose the caller passes in; it never reads or
/// changes a body.
sealed class PayloadArt {
  PayloadArt._(this.atlas, this.shadow);

  /// The atlas the frames come from.
  final HookItAtlas atlas;

  /// The soft shadow blob, or `null` when the atlas has none.
  final AtlasFrame? shadow;

  final Paint _shadowPaint = Paint();

  /// The atlas name prefix of [kind]'s frames, for example
  /// `common_payload_wood_box` for [PayloadKind.woodBox].
  static String framePrefix(PayloadKind kind) =>
      'common_payload_${_snake(kind.name)}';

  /// Resolves the frames of [kind] in [atlas].
  ///
  /// Kinds with numbered frames (`<prefix>_00`, `_01`, …) are boxy and get
  /// a [BoxyPayloadArt]; kinds with an `<prefix>_albedo` frame are round
  /// and get a [RoundPayloadArt]. Returns `null` when [atlas] is `null`
  /// or holds neither, so the caller can draw its placeholder.
  static PayloadArt? resolve(HookItAtlas? atlas, PayloadKind kind) {
    if (atlas == null) return null;
    final prefix = framePrefix(kind);
    final shadow = atlas.frame('${prefix}_shadow');
    final frames = <AtlasFrame>[];
    for (var i = 0; ; i++) {
      final f = atlas.frame('${prefix}_${i.toString().padLeft(2, '0')}');
      if (f == null) break;
      frames.add(f);
    }
    if (frames.isNotEmpty) return BoxyPayloadArt._(atlas, shadow, frames);
    final albedo = atlas.frame('${prefix}_albedo');
    if (albedo == null) return null;
    return RoundPayloadArt._(
      atlas,
      shadow,
      albedo,
      atlas.frame('${prefix}_shading'),
    );
  }

  /// The body sprite's untrimmed size in metres (source px / px per
  /// metre; ADR-0005).
  Vector2 get worldSize;

  /// Draws the payload with its centre at [position] (metres), turned
  /// [angle] radians, and its shadow centred on [shadowAt] at
  /// [shadowOpacity] (0–1). No shadow is drawn when [shadowAt] is `null`.
  ///
  /// The shadow is drawn first and never rotates.
  void render(
    Canvas canvas, {
    required Vector2 position,
    required double angle,
    Vector2? shadowAt,
    double shadowOpacity = 1,
  }) {
    final s = shadow;
    if (s != null && shadowAt != null && shadowOpacity > 0) {
      _shadowPaint.color = Color.fromRGBO(0, 0, 0, shadowOpacity.clamp(0, 1));
      canvas
        ..save()
        ..translate(shadowAt.x, shadowAt.y);
      atlas.drawFrame(canvas, s, _shadowPaint);
      canvas.restore();
    }
    renderBody(canvas, position, angle);
  }

  /// Draws the body layers (no shadow) at [position], turned [angle].
  void renderBody(Canvas canvas, Vector2 position, double angle);

  static String _snake(String camel) =>
      camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
}

/// A boxy payload drawn from pre-rendered rotation frames.
final class BoxyPayloadArt extends PayloadArt {
  BoxyPayloadArt._(super.atlas, super.shadow, this.frames) : super._();

  /// The lit rotation frames; frame `i` is the body turned
  /// `i × 2π / frames.length` clockwise.
  final List<AtlasFrame> frames;

  final Paint _paint = Paint();

  @override
  Vector2 get worldSize => Vector2(
    frames.first.widthMetres(atlas.pxPerMetre),
    frames.first.heightMetres(atlas.pxPerMetre),
  );

  /// The frame shown at [angle] radians.
  AtlasFrame frameFor(double angle) =>
      frames[rotationFrameIndex(angle, frames.length)];

  /// Draws the nearest frame, turned by the small remainder between the
  /// frame's angle and [angle] so slow spins stay smooth.
  @override
  void renderBody(Canvas canvas, Vector2 position, double angle) {
    final index = rotationFrameIndex(angle, frames.length);
    final residual = shortestAngleDelta(
      rotationFrameAngle(index, frames.length),
      angle,
    );
    canvas
      ..save()
      ..translate(position.x, position.y)
      ..rotate(residual);
    atlas.drawFrame(canvas, frames[index], _paint);
    canvas.restore();
  }
}

/// A round payload drawn as layers: albedo (rotates with the body), then
/// shading over it with [BlendMode.hardLight] (does not rotate).
final class RoundPayloadArt extends PayloadArt {
  RoundPayloadArt._(super.atlas, super.shadow, this.albedo, this.shading)
    : _shadingPaint = Paint()..blendMode = BlendMode.hardLight,
      super._();

  /// The base-colour layer.
  final AtlasFrame albedo;

  /// The lighting layer, or `null` when the atlas has none.
  final AtlasFrame? shading;

  final Paint _albedoPaint = Paint();
  final Paint _shadingPaint;

  @override
  Vector2 get worldSize => Vector2(
    albedo.widthMetres(atlas.pxPerMetre),
    albedo.heightMetres(atlas.pxPerMetre),
  );

  @override
  void renderBody(Canvas canvas, Vector2 position, double angle) {
    canvas
      ..save()
      ..translate(position.x, position.y)
      ..save()
      ..rotate(angle);
    atlas.drawFrame(canvas, albedo, _albedoPaint);
    canvas.restore();
    final s = shading;
    if (s != null) atlas.drawFrame(canvas, s, _shadingPaint);
    canvas.restore();
  }
}
