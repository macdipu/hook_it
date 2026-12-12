import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// Two platforms joined by a pulley (docs/05 §3.6) — **stub**.
///
/// Box2D v3 has no pulley joint, so for now both platforms are static
/// mechanism boxes: payloads can rest on them but they do not move. A real
/// pulley (two vertical prismatic joints coupled each tick by the
/// [PulleyDef.ratio]) is World 3 work. Platform A is the main body;
/// platform B is an extra body (not drawn).
class PulleyComponent extends MechanismComponent {
  /// Creates the pulley of [def].
  PulleyComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFF7A6A55));

  @override
  final PulleyDef def;

  /// The second platform's body.
  Body get platformB => extraBodies.single;

  @override
  Body buildBody() {
    Body platform(PulleyPlatformDef p, {required bool extra}) {
      final definition = BodyDef(position: p.position.vector, userData: ref);
      final b = extra
          ? createExtraBody(definition)
          : world.createBody(definition);
      return b
        ..createShape(Polygon.box(p.size.x / 2, p.size.y / 2), partShape());
    }

    final a = platform(def.platformA, extra: false);
    platform(def.platformB, extra: true);
    return a;
  }
}
