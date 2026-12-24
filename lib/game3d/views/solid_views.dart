import 'dart:math' as math;

import 'package:flame_3d/core.dart';
import 'package:flame_3d/resources.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/game3d/mesh_builder.dart';
import 'package:hook_it/game3d/scene_node.dart';
import 'package:hook_it/game3d/views/entity_view.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

/// The tile texture of [material] in [theme], as in the sprite art: the
/// forest has logs and earth, the factory plates and bricks.
String tileNameFor(SolidMaterial material, WorldTheme theme) =>
    switch ((theme, material)) {
      (WorldTheme.forest, SolidMaterial.wood) => 'forest_log',
      (WorldTheme.forest, SolidMaterial.stone) => 'forest_earth',
      (WorldTheme.factory, SolidMaterial.metal) => 'factory_plate',
      (WorldTheme.factory, SolidMaterial.stone) => 'factory_brick',
      (WorldTheme.factory, SolidMaterial.wood) => 'factory_crate',
      _ => material.name,
    };

/// Level geometry; it never moves, so it is placed once.
class SolidView extends EntityView {
  /// Creates the view of [def] with its [tile] texture.
  SolidView(SolidDef def, Texture tile) {
    final node = SceneNode(
      _meshOf(def),
      texture: tile,
      shading: SceneShading.tiled,
      gloss: 0.6,
    );
    switch (def) {
      case BoxSolidDef(:final position, :final angle):
        node.place(position.x, position.y, angle: degToRad(angle));
      case CircleSolidDef(:final position):
        node.place(position.x, position.y);
      case PolySolidDef() || ChainSolidDef():
        node.place(0, 0);
    }
    nodes = [node];
  }

  /// Whether [def] has a 3D look; open chains keep their 2D strip.
  static bool supports(SolidDef def) => def is! ChainSolidDef;

  @override
  late final List<SceneNode> nodes;

  @override
  bool get isGone => false;

  @override
  void sync(SceneFrame frame) {}

  static Mesh _meshOf(SolidDef def) => switch (def) {
    BoxSolidDef(:final size, :final material) => MeshBuilder.box(
      size.x,
      size.y,
      grain: material == SolidMaterial.wood,
    ),
    CircleSolidDef(:final radius) => MeshBuilder.prism([
      for (var i = 0; i < 28; i++)
        Vector2(
          math.cos(i / 28 * 2 * math.pi) * radius,
          math.sin(i / 28 * 2 * math.pi) * radius,
        ),
    ], uv: (p) => Vector2(p.x, -p.y)),
    PolySolidDef(:final points) => _poly(points),
    ChainSolidDef() => throw ArgumentError('Chains have no 3D mesh'),
  };

  static Mesh _poly(List<Vec2> points) {
    // Clockwise on screen (y down) is counter-clockwise reversed in y up.
    final outline = [for (final p in points.reversed) Vector2(p.x, -p.y)];
    // The tile runs along the longest edge.
    var along = Vector2(1, 0);
    var best = 0.0;
    for (var i = 0; i < outline.length; i++) {
      final d = outline[(i + 1) % outline.length] - outline[i];
      if (d.length > best) {
        best = d.length;
        along = d.normalized();
      }
    }
    if (along.x < 0) along = -along;
    final across = Vector2(along.y, -along.x);
    final origin = outline.first;
    return MeshBuilder.prism(
      outline,
      uv: (p) {
        final d = p - origin;
        return Vector2(d.dot(along) * 1.5, d.dot(across) * 1.5);
      },
    );
  }
}
