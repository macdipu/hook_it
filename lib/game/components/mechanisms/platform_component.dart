import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/components/mechanisms/movement_path.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A kinematic platform moving along a path (docs/05 §3.6, §3.10).
///
/// Its position is a function of the ticks it has been running: every tick
/// of the level for an untriggered platform; for a `triggered` one, only
/// the ticks since a `start` link (a `stop` link pauses it, `toggle`
/// flips). It starts at the path's position for 0 ticks.
class PlatformComponent extends MechanismComponent {
  /// Creates the platform of [def].
  PlatformComponent(this.def)
    : path = MovementPath(def.movement),
      running = !def.triggered,
      super(paint: Paint()..color = const Color(0xFF6B7A5A));

  @override
  final PlatformDef def;

  /// The path the platform follows.
  final MovementPath path;

  /// Whether the platform is moving.
  bool running;

  /// The ticks the platform has been running.
  int get elapsedTicks => _elapsed;
  int _elapsed = 0;

  @override
  void applyLink(LinkAction action) {
    switch (action) {
      case LinkAction.start || LinkAction.open:
        running = true;
      case LinkAction.stop || LinkAction.close:
        running = false;
      case LinkAction.toggle:
        running = !running;
    }
  }

  @override
  void preStep(int tick) {
    if (!running) {
      body.linearVelocity = Vector2.zero();
      return;
    }
    body.linearVelocity = path.velocityTowards(body.position, _elapsed + 1);
    _elapsed++;
  }

  @override
  Body buildBody() => world.createBody(
    BodyDef(
      type: BodyType.kinematic,
      position: path.positionAt(0),
      userData: ref,
    ),
  )..createShape(Polygon.box(def.size.x / 2, def.size.y / 2), partShape());
}
