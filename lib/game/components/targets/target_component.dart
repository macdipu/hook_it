import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A receiver payloads are delivered to (docs/05-level-format-spec.md
/// §3.4).
///
/// A static sensor rectangle in [kCategoryTarget]. A payload counts as in
/// the target when its centre of mass is inside the rectangle; [accepts]
/// decides which payloads count at all.
class TargetComponent extends LevelBodyComponent {
  /// Creates the target of [def].
  TargetComponent(this.def)
    : super(paint: Paint()..color = const Color(0x6648C878));

  /// The level-file definition (angles in degrees).
  final TargetDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.target, def.id);

  /// The tag prefix in `accepts` entries (`tag:<tag>`).
  static const String tagPrefix = 'tag:';

  /// Whether the payload [payloadId] with [tags] counts for this target.
  ///
  /// An empty `accepts` list accepts every payload.
  bool accepts(EntityId payloadId, Set<String> tags) {
    if (def.accepts.isEmpty) return true;
    for (final entry in def.accepts) {
      if (entry.startsWith(tagPrefix)) {
        if (tags.contains(entry.substring(tagPrefix.length))) return true;
      } else if (entry == payloadId) {
        return true;
      }
    }
    return false;
  }

  /// Whether [point] (world, metres) is inside the sensor rectangle.
  bool containsWorldPoint(Vector2 point) =>
      body.shapes.any((s) => s.testPoint(point));

  @override
  Body buildBody() =>
      world.createBody(
        BodyDef(
          position: def.position.vector,
          rotation: Rot.fromAngle(degToRad(def.angle)),
          userData: ref,
        ),
      )..createShape(
        Polygon.box(def.size.x / 2, def.size.y / 2),
        ShapeDef(
          isSensor: true,
          enableSensorEvents: true,
          filter: Filter(categoryBits: kCategoryTarget, maskBits: kMaskTarget),
          userData: ref,
        ),
      );
}
