import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A plank on a pivot (docs/05 §3.6).
///
/// A dynamic plank of [SeesawDef.size] centred on [SeesawDef.position],
/// hinged by a revolute joint at the world point [SeesawDef.pivot].
class SeesawComponent extends MechanismComponent {
  /// Creates the seesaw of [def].
  SeesawComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFF9C7448));

  @override
  final SeesawDef def;

  @override
  Body buildBody() {
    final pivot = def.pivot.vector;
    final pivotBody = createExtraBody(BodyDef(position: pivot, userData: ref));
    final plank = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: def.position.vector,
        userData: ref,
      ),
    )..createShape(Polygon.box(def.size.x / 2, def.size.y / 2), partShape());
    world.physicsWorld.createRevoluteJoint(
      RevoluteJointDef(
        bodyA: pivotBody,
        bodyB: plank,
        localAnchorB: plank.localPoint(pivot),
      ),
    );
    return plank;
  }
}
