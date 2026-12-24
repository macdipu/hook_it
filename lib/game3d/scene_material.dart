import 'package:flame_3d/core.dart';
import 'package:flame_3d/graphics.dart';
import 'package:flame_3d/resources.dart';
import 'package:hook_it/game3d/scene_lighting.dart';
import 'package:hook_it/game3d/scene_node.dart';

/// The one material of the level scene (`shaders/scene.*`).
///
/// Every mesh shares it, so there is a single GPU pipeline. The renderer
/// sets [node] before each draw; flame_3d copies the uniforms when it binds
/// them, so the next draw can change them again.
class SceneMaterial extends Material {
  /// Creates the material; needs the GPU backend.
  SceneMaterial()
    : super(
        vertexShader: VertexShader.fromAsset(
          _bundle,
          slots: ['VertexInfo', 'JointMatrices'],
        ),
        fragmentShader: FragmentShader.fromAsset(
          _bundle,
          slots: ['albedoTexture', 'Material', 'Scene'],
        ),
      );

  static const _bundle = 'assets/shaders/scene.shaderbundle';

  /// The instance all meshes use.
  static final SceneMaterial shared = SceneMaterial();

  /// The node about to be drawn.
  SceneNode? node;

  /// Set to draw [node] as a flat shadow of this opacity.
  double? shadow;

  /// The scene's light.
  SceneLighting? lighting;

  final Matrix4 _viewProjection = Matrix4.identity();
  final Matrix4 _normal = Matrix4.identity();
  final Vector4 _params = Vector4.zero();
  final Vector4 _tint = Vector4.zero();
  static final Vector4 _none = Vector4.zero();

  @override
  void apply(covariant RenderContext3D context) {
    final n = node!;
    final light = lighting!;
    final flat = shadow;
    _viewProjection
      ..setFrom(context.projection)
      ..multiply(context.view);
    // A flattened shadow has no inverse, and no lighting either.
    if (flat == null) {
      _normal
        ..copyInverse(context.model)
        ..transpose();
    }
    vertexShader
      ..setMatrix4('VertexInfo.model', context.model)
      ..setMatrix4('VertexInfo.normalModel', _normal)
      ..setMatrix4('VertexInfo.viewProjection', _viewProjection)
      // flame_3d leaves unbound blocks out, and GLES wants every one.
      ..setMatrix4('JointMatrices.joints[0]', _identity);

    if (flat != null) {
      _params.setValues(1, 0, 0, 0);
      _tint.setValues(0.02, 0.01, 0.03, flat * n.tint.w);
    } else {
      _params.setValues(
        n.shading == SceneShading.unlit ? 1 : 0,
        n.shading == SceneShading.tiled ? 1 : 0,
        n.emission,
        n.gloss,
      );
      _tint.setFrom(n.tint);
    }
    fragmentShader
      ..setTexture('albedoTexture', flat != null ? Texture.standard : n.texture)
      ..setVector4('Material.tint', _tint)
      ..setVector4('Material.params', _params)
      ..setVector4('Material.flash', flat != null ? _none : n.flash)
      ..setVector4('Scene.eye', light.eye)
      ..setVector4('Scene.keyDir', light.keyDir)
      ..setVector4('Scene.keyColor', light.keyColor)
      ..setVector4('Scene.skyColor', light.skyColor)
      ..setVector4('Scene.groundColor', light.groundColor)
      ..setVector4('Scene.pointPos', light.pointPos)
      ..setVector4('Scene.pointColor', light.pointColor)
      ..setVector4('Scene.fogColor', light.fogColor);
  }

  static final Matrix4 _identity = Matrix4.identity();
}
