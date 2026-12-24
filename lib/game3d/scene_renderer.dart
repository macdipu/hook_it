import 'dart:ui' show Canvas;

import 'package:flame_3d/camera.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/graphics.dart';
import 'package:hook_it/game3d/scene_constants.dart';
import 'package:hook_it/game3d/scene_lighting.dart';
import 'package:hook_it/game3d/scene_material.dart';
import 'package:hook_it/game3d/scene_node.dart';

/// Draws the whole level scene: backdrop, wall shadows, then the nodes.
///
/// One [Object3D] instead of one per node, because the order is known: the
/// shadows go between the backdrop and everything that throws them, and
/// see-through nodes come last.
class SceneRenderer extends Object3D {
  /// Creates the renderer for a scene lit by [lighting].
  SceneRenderer(this.lighting)
    : _shadowProjection = lighting.shadowMatrix(kSceneShadowPlane);

  /// The scene's light.
  final SceneLighting lighting;

  /// Drawn first, without shadows.
  final List<SceneNode> backdrop = [];

  /// Everything else.
  final List<SceneNode> nodes = [];

  final Matrix4 _shadowProjection;

  @override
  void renderTree(Canvas canvas) {
    world.context.submitDraw(this, worldTransformMatrix);
  }

  @override
  bool isVisible(CameraComponent3D camera) => true;

  @override
  void draw(covariant RenderContext3D context) {
    final material = SceneMaterial.shared
      ..lighting = lighting
      ..shadow = null;
    for (final node in backdrop) {
      _draw(context, material, node);
    }
    material.shadow = lighting.shadowOpacity;
    for (final node in nodes) {
      if (!node.visible || !node.castsShadow) continue;
      material.node = node;
      context.model
        ..setFrom(_shadowProjection)
        ..multiply(node.matrix);
      context.drawMesh(node.mesh);
    }
    material.shadow = null;
    for (final node in nodes) {
      if (node.tint.w >= 1) _draw(context, material, node);
    }
    for (final node in nodes) {
      if (node.tint.w < 1) _draw(context, material, node);
    }
  }

  void _draw(RenderContext3D context, SceneMaterial material, SceneNode node) {
    if (!node.visible) return;
    material.node = node;
    context.model.setFrom(node.matrix);
    context.drawMesh(node.mesh);
  }
}
