import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/game/render/sprite_art.dart';
import 'package:hook_it/game/render/zone_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A force region (docs/05-level-format-spec.md §3.8, docs/04 §8).
///
/// A static, axis-aligned sensor rectangle in [kCategoryZone]. The forces
/// themselves are applied by the world rules in `preStep`, from geometry
/// (see [overlapFraction] and [coversPoint]), so they never depend on
/// when Box2D reports sensor events.
///
/// Drawing (visual only, never touches the body): water draws [WaterArt]
/// (translucent fill, caustics and the scrolling [kWaterSurfaceFrame]
/// strip, or a code-drawn wave line without the atlas); wind draws
/// [WindArt] streaks drifting downwind. Both animate from cosmetic time
/// and hold still with reduced motion. Low-gravity zones keep the flat
/// placeholder.
class ZoneComponent extends LevelBodyComponent with SceneArtRendering {
  /// Creates the zone of [def].
  ZoneComponent(this.def) : super(paint: Paint()..color = _colorOf(def));

  /// The level-file definition (angles in degrees).
  final ZoneDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.zone, def.id);

  /// The wind direction as a unit vector; zero for other zones.
  late final Vector2 windDirection = switch (def) {
    WindZoneDef(:final direction) => unitVector(degToRad(direction)),
    _ => Vector2.zero(),
  };

  /// The rectangle's lower (top-left) corner, in metres.
  Vector2 get lower => def.position.vector - def.size.vector / 2;

  /// The rectangle's upper (bottom-right) corner, in metres.
  Vector2 get upper => def.position.vector + def.size.vector / 2;

  static Color _colorOf(ZoneDef def) => switch (def) {
    WaterZoneDef() => const Color(0x553C8CE6),
    WindZoneDef() => const Color(0x33E6F0FF),
    LowGravityZoneDef() => const Color(0x33B48CFF),
  };

  /// Whether [point] is inside the zone.
  bool coversPoint(Vector2 point) {
    final lo = lower;
    final hi = upper;
    return point.x >= lo.x &&
        point.x <= hi.x &&
        point.y >= lo.y &&
        point.y <= hi.y;
  }

  /// The fraction (0–1) of [box] that lies inside the zone.
  double overlapFraction(Aabb box) {
    final lo = lower;
    final hi = upper;
    final w =
        math.min(hi.x, box.upperBound.x) - math.max(lo.x, box.lowerBound.x);
    final h =
        math.min(hi.y, box.upperBound.y) - math.max(lo.y, box.lowerBound.y);
    if (w <= 0 || h <= 0) return 0;
    final area =
        (box.upperBound.x - box.lowerBound.x) *
        (box.upperBound.y - box.lowerBound.y);
    return area <= 0 ? 0 : math.min(1, w * h / area);
  }

  // ---- Rendering (visual only) ----

  /// Water and wind are see-through overlays in both looks.
  @override
  bool get hasSceneModel => false;

  /// The water art, for water zones once the atlas has settled.
  WaterArt? waterArt;

  /// The wind art, for wind zones once the atlas has settled.
  WindArt? windArt;

  /// Cosmetic time in seconds, frozen at 0 with reduced motion.
  double get seconds => _seconds;
  double _seconds = 0;

  Rect get _localRect => Rect.fromCenter(
    center: Offset.zero,
    width: def.size.x,
    height: def.size.y,
  );

  @override
  void resolveArt(HookItAtlas? atlas) {
    switch (def) {
      case WaterZoneDef():
        waterArt ??= WaterArt(
          _localRect,
          SpriteArt.resolve(atlas, kWaterSurfaceFrame),
        );
      case WindZoneDef(:final strength):
        windArt ??= WindArt(
          _localRect,
          Offset(windDirection.x, windDirection.y),
          windStreakSpeed(strength),
        );
      case LowGravityZoneDef():
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _seconds = FxProbe.reduceMotion(this) ? 0 : _seconds + dt;
  }

  @override
  void render(Canvas canvas) {
    final water = waterArt;
    final wind = windArt;
    if (water != null) {
      water.render(canvas, _seconds);
    } else if (wind != null) {
      wind.render(canvas, _seconds);
    } else {
      super.render(canvas);
    }
  }

  @override
  Body buildBody() =>
      world.createBody(BodyDef(position: def.position.vector, userData: ref))
        ..createShape(
          Polygon.box(def.size.x / 2, def.size.y / 2),
          ShapeDef(
            isSensor: true,
            enableSensorEvents: true,
            filter: Filter(categoryBits: kCategoryZone, maskBits: kMaskZone),
            userData: ref,
          ),
        );
}
