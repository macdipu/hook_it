import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/cog_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A toothed wheel that turns and pushes payloads (docs/05 §3.6,
/// docs/04 §8.3, ADR-0021).
///
/// A kinematic body: a hub circle of [rootRadius] and one convex trapezoid
/// per tooth, reaching to [CogDef.radius]. Tooth 0 starts pointing at +x.
///
/// Its angle is a pure function of the ticks it has been running
/// ([angleAt]). `start`, `stop` and `toggle` links change [running]; a
/// stopped cog holds its angle and later carries on from it.
class CogComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the cog of [def].
  CogComponent(this.def)
    : running = def.running,
      super(paint: Paint()..color = const Color(0xFFB08A3E));

  @override
  final CogDef def;

  /// Whether the cog is turning.
  bool running;

  /// The ticks the cog has been running.
  int get elapsedTicks => _elapsed;
  int _elapsed = 0;

  /// The radius at the foot of the teeth, in metres.
  double get rootRadius => def.radius * (1 - kCogToothDepth);

  /// The angle in radians after [ticks] running ticks (positive =
  /// clockwise, not wrapped).
  double angleAt(int ticks) => degToRad(def.speed) * ticks * kFixedDt;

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
    if (!running) {
      body.angularVelocity = 0;
      return;
    }
    _elapsed++;
    // Steer to the exact angle, so rounding never adds up.
    final target = angleAt(_elapsed);
    final rotation = body.rotation;
    final current = math.atan2(rotation.sin, rotation.cos);
    final error = target - current;
    final delta = math.atan2(math.sin(error), math.cos(error));
    body.angularVelocity = delta / kFixedDt;
  }

  @override
  Body buildBody() {
    final cog = world.createBody(
      BodyDef(
        type: BodyType.kinematic,
        position: def.position.vector,
        userData: ref,
      ),
    )..createShape(Circle(radius: rootRadius), partShape());
    final pitch = 2 * math.pi / def.teeth;
    final tip = pitch * kCogToothTipHalfAngle;
    final root = pitch * kCogToothRootHalfAngle;
    for (var i = 0; i < def.teeth; i++) {
      final centre = i * pitch;
      cog.createShape(
        Polygon([
          unitVector(centre - root) * rootRadius,
          unitVector(centre - tip) * def.radius,
          unitVector(centre + tip) * def.radius,
          unitVector(centre + root) * rootRadius,
        ]),
        partShape(),
      );
    }
    return cog;
  }

  // ---- Rendering (visual only) ----

  /// The cog art, or `null` to draw the placeholder.
  CogArt? art;

  /// The drawn teeth, taken from the collision shape: the same height, and
  /// the same width halfway up (the sprite tapers a little more than the
  /// physics tooth, so the widths differ slightly at the root and tip).
  CogShape get artShape {
    final pitch = 2 * math.pi / def.teeth;
    final root = 2 * rootRadius * math.sin(pitch * kCogToothRootHalfAngle);
    final tip = 2 * def.radius * math.sin(pitch * kCogToothTipHalfAngle);
    return (
      rootRadius: rootRadius,
      toothWidth: (root + tip) / (1 + kCogToothTipFraction),
    );
  }

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= CogArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    // The art turns the wheel itself, so its hub cap can stay still.
    final angle = body.angle;
    canvas
      ..save()
      ..rotate(-angle);
    a.render(
      canvas,
      radius: def.radius,
      teeth: def.teeth,
      angle: angle,
      shape: artShape,
    );
    canvas.restore();
  }
}
