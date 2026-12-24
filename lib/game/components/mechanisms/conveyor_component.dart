import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/conveyor_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A belt that moves what rests on it (docs/05 §3.6, docs/04 §8.3).
///
/// A static box whose surface carries payloads at [ConveyorDef.speed] m/s,
/// positive toward +x (right) on its top face. `start`, `stop` and `toggle`
/// links change [running]; a stopped belt is a plain box.
///
/// The binding has no setter for a shape's tangent speed, so [preStep]
/// rebuilds the shape in the tick after [running] changed. That also wakes
/// the payloads resting on it. A belt whose state never changes is never
/// rebuilt.
class ConveyorComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the conveyor of [def].
  ConveyorComponent(this.def)
    : running = def.running,
      _builtRunning = def.running,
      super(paint: Paint()..color = const Color(0xFF444C55));

  @override
  final ConveyorDef def;

  /// Whether the belt is moving (or will be from the next tick).
  bool running;

  /// Whether the current shape was built moving.
  bool _builtRunning;

  /// The ticks the belt has been moving, for drawing.
  int get runningTicks => _runningTicks;
  int _runningTicks = 0;

  @override
  void applyLink(LinkAction action) {
    switch (action) {
      case LinkAction.start:
        running = true;
      case LinkAction.stop:
        running = false;
      case LinkAction.toggle:
        running = !running;
      case LinkAction.open || LinkAction.close:
        break;
    }
  }

  @override
  void preStep(int tick) {
    if (running != _builtRunning) {
      _builtRunning = running;
      for (final shape in body.shapes) {
        shape.destroy();
      }
      _createBelt(body);
    }
    if (running) _runningTicks++;
  }

  // Box2D measures the tangent speed along the normal turned to the right,
  // which with y down points to -x on the top face: hence the minus.
  void _createBelt(Body target) => target.createShape(
    Polygon.box(def.size.x / 2, def.size.y / 2),
    partShape(tangentSpeed: _builtRunning ? -def.speed : 0),
  );

  @override
  Body buildBody() {
    final belt = world.createBody(
      BodyDef(position: def.position.vector, userData: ref),
    );
    _createBelt(belt);
    return belt;
  }

  // ---- Rendering (visual only) ----

  /// The belt art, or `null` to draw the placeholder.
  ConveyorArt? art;

  /// How far the surface has moved in metres, positive toward +x.
  double get surfaceTravel => def.speed * _runningTicks * kFixedDt;

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= ConveyorArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    a.render(
      canvas,
      Size(def.size.x, def.size.y),
      phase: surfaceTravel,
      speed: def.speed,
      running: running,
      reduceMotion: FxProbe.reduceMotion(this),
    );
  }
}
