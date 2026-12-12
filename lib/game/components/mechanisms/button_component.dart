import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A pressure plate (docs/05 §3.6).
///
/// A static sensor rectangle in [kCategoryMechanism] that detects payloads.
/// The world rules keep [occupants] up to date from sensor events; the
/// plate is pressed while their total mass reaches
/// [ButtonDef.massThreshold]. Pressing fires the links; releasing fires
/// the opposite actions (`open` ↔ `close`, `start` ↔ `stop`, `toggle`
/// again), so a gate stays open only while the plate is held down.
class ButtonComponent extends MechanismComponent {
  /// Creates the button of [def].
  ButtonComponent(this.def)
    : super(paint: Paint()..color = const Color(0xAAD04040));

  @override
  final ButtonDef def;

  /// The payloads currently on the plate.
  final Set<EntityId> occupants = {};

  /// Whether the plate is pressed.
  bool pressed = false;

  /// The links to fire when the plate is released.
  List<LinkDef> get releaseLinks => [
    for (final link in def.links)
      LinkDef(targetId: link.targetId, action: _opposite(link.action)),
  ];

  static LinkAction _opposite(LinkAction action) => switch (action) {
    LinkAction.open => LinkAction.close,
    LinkAction.close => LinkAction.open,
    LinkAction.start => LinkAction.stop,
    LinkAction.stop => LinkAction.start,
    LinkAction.toggle => LinkAction.toggle,
  };

  @override
  Body buildBody() =>
      world.createBody(BodyDef(position: def.position.vector, userData: ref))
        ..createShape(
          Polygon.box(def.size.x / 2, def.size.y / 2),
          ShapeDef(
            isSensor: true,
            enableSensorEvents: true,
            filter: Filter(
              categoryBits: kCategoryMechanism,
              maskBits: kCategoryPayload,
            ),
            userData: ref,
          ),
        );
}
