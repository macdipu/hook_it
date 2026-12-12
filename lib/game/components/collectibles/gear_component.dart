import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// An optional collectible (docs/05-level-format-spec.md §3.9).
///
/// A static sensor circle of [kGearRadius] in [kCategoryCollectible]; any
/// payload overlapping it collects it.
class GearComponent extends LevelBodyComponent {
  /// Creates the gear of [def].
  GearComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFFE8C547));

  /// The level-file definition.
  final GearDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.gear, def.id);

  @override
  Body buildBody() =>
      world.createBody(BodyDef(position: def.position.vector, userData: ref))
        ..createShape(
          Circle(radius: kGearRadius),
          ShapeDef(
            isSensor: true,
            enableSensorEvents: true,
            filter: Filter(
              categoryBits: kCategoryCollectible,
              maskBits: kMaskCollectible,
            ),
            userData: ref,
          ),
        );
}
