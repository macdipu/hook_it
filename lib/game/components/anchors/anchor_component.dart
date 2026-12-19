import 'dart:ui' as ui;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/anchor_glow.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/game/render/sprite_art.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A static hook point to swing from (docs/03-low-level-design.md §2.3).
///
/// A small sensor circle in [kCategoryAnchor] whose mask is
/// [kCategoryQueryOnly]: it collides with and senses nothing, but the hook
/// ray still finds it (Box2D v3 query filtering needs a non-zero mask).
/// It draws the rendered brass ring ([frameName]) when the atlas has it,
/// otherwise its collider circle.
///
/// A soft halo ([glow]) fades in and pulses behind it while it is [lit]:
/// while the aim line (or a hint) snaps to it, or while the rope is tied
/// to it. Cosmetic only.
class AnchorComponent extends BodyComponent with SceneArtRendering {
  /// Creates anchor [id] at [position] (metres).
  AnchorComponent({required this.id, required Vector2 position})
    : _position = position.clone(),
      super(paint: Paint()..color = const Color(0xFFD4A84A));

  /// The entity id from the level file.
  final EntityId id;

  final Vector2 _position;

  /// The radius of the sensor circle, in metres.
  static const double radius = 0.15;

  /// Atlas name of the anchor sprite.
  static const String frameName = 'common_anchor_ring';

  /// The ring sprite, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  SpriteArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) =>
      art ??= SpriteArt.resolve(atlas, frameName);

  /// The cosmetic halo.
  final AnchorGlow glow = AnchorGlow();

  final Paint _glowPaint = Paint()
    ..shader = ui.Gradient.radial(Offset.zero, kAnchorGlowRadius, [
      kAnchorGlowColor,
      kAnchorGlowColor.withValues(alpha: 0),
    ]);

  /// Whether the aim line snaps to this anchor or the rope is tied to it
  /// (read through [FxProbe]; `false` outside a level).
  bool get lit =>
      FxProbe.aimSnapOf(this) == ref || FxProbe.isRopeEnd(this, ref);

  @override
  void update(double dt) {
    super.update(dt);
    glow.update(dt, lit: lit);
  }

  @override
  void render(Canvas canvas) {
    final b = glow.brightness(reduceMotion: FxProbe.reduceMotion(this));
    if (b > 0) {
      _glowPaint.color = Color.fromRGBO(0, 0, 0, b);
      canvas.drawCircle(Offset.zero, kAnchorGlowRadius, _glowPaint);
    }
    final a = art;
    if (a == null) {
      super.render(canvas);
    } else {
      a.render(canvas);
    }
  }

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.anchor, id);

  @override
  Body createBody() {
    return world.createBody(BodyDef(position: _position))
      ..userData = ref
      ..createShape(
        Circle(radius: radius),
        ShapeDef(
          isSensor: true,
          userData: ref,
          filter: Filter(categoryBits: kCategoryAnchor, maskBits: kMaskAnchor),
        ),
      );
  }
}
