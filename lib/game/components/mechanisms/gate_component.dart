import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A kinematic sliding gate (docs/05 §3.6).
///
/// Closed at [GateDef.position], open at `position + openOffset`. Each
/// tick [preStep] sets the velocity that moves it towards its goal at
/// [GateDef.speed] m/s, landing exactly on the goal in the last step. Links
/// `open`, `close` and `toggle` change the goal.
class GateComponent extends MechanismComponent {
  /// Creates the gate of [def].
  GateComponent(this.def)
    : isOpen = def.startsOpen,
      super(paint: Paint()..color = const Color(0xFF8A6D4B));

  @override
  final GateDef def;

  /// Whether the gate is heading to (or resting at) its open position.
  bool isOpen;

  /// The closed position, in metres.
  Vector2 get closedPosition => def.position.vector;

  /// The open position, in metres.
  Vector2 get openPosition => def.position.vector + def.openOffset.vector;

  /// Where the gate is heading.
  Vector2 get goal => isOpen ? openPosition : closedPosition;

  @override
  void applyLink(LinkAction action) {
    switch (action) {
      case LinkAction.open:
        isOpen = true;
      case LinkAction.close:
        isOpen = false;
      case LinkAction.toggle:
        isOpen = !isOpen;
      case LinkAction.start || LinkAction.stop:
        break;
    }
  }

  @override
  void preStep(int tick) {
    final delta = goal - body.position;
    final distance = delta.length;
    final step = def.speed * kFixedDt;
    if (distance < kGateArrivalEpsilon) {
      body.linearVelocity = Vector2.zero();
    } else if (distance <= step) {
      body.linearVelocity = delta..scale(1 / kFixedDt);
    } else {
      body.linearVelocity = delta..scale(def.speed / distance);
    }
  }

  @override
  Body buildBody() => world.createBody(
    BodyDef(
      type: BodyType.kinematic,
      position: def.startsOpen ? openPosition : closedPosition,
      userData: ref,
    ),
  )..createShape(Polygon.box(def.size.x / 2, def.size.y / 2), partShape());
}
