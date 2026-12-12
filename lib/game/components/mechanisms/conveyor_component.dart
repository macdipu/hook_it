import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A belt that moves what rests on it (docs/05 §3.6, World 3).
///
/// A static box whose surface tangent speed is [ConveyorDef.speed] m/s
/// (Box2D v3 `SurfaceMaterial.tangentSpeed`). `start` / `stop` links are
/// not supported yet: the binding has no setter for a shape's tangent
/// speed.
class ConveyorComponent extends MechanismComponent {
  /// Creates the conveyor of [def].
  ConveyorComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFF444C55));

  @override
  final ConveyorDef def;

  @override
  Body buildBody() =>
      world.createBody(BodyDef(position: def.position.vector, userData: ref))
        ..createShape(
          Polygon.box(def.size.x / 2, def.size.y / 2),
          partShape(tangentSpeed: def.speed),
        );
}
