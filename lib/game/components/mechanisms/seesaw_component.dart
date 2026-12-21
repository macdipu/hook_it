import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/mechanism_art.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A plank on a pivot (docs/05 §3.6).
///
/// A dynamic plank of [SeesawDef.size] centred on [SeesawDef.position],
/// hinged by a revolute joint at the world point [SeesawDef.pivot].
///
/// With the common atlas loaded it draws [SeesawArt] (fulcrum and plank);
/// otherwise the flat placeholder.
class SeesawComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the seesaw of [def].
  SeesawComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFF9C7448));

  @override
  final SeesawDef def;

  // ---- Rendering (visual only) ----

  /// The seesaw art, or `null` to draw the placeholder.
  SeesawArt? art;

  /// The pivot in the plank's frame: the plank is created at
  /// [SeesawDef.position] unturned, and the hinge stays put in its frame.
  Offset get localPivot =>
      Offset(def.pivot.x - def.position.x, def.pivot.y - def.position.y);

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= SeesawArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    a.render(
      canvas,
      Rect.fromCenter(
        center: Offset.zero,
        width: def.size.x,
        height: def.size.y,
      ),
      localPivot: localPivot,
      angle: body.angle,
    );
  }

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
