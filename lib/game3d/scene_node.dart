import 'package:flame_3d/core.dart';
import 'package:flame_3d/resources.dart';

/// How a [SceneNode] is shaded.
enum SceneShading {
  /// Lit, with the colour | masks atlas of `tool/art/export_glb.py`.
  model,

  /// Like [model], but the texture repeats every 1.0 of UV.
  tiled,

  /// The texture as it is, without light (backdrops, shadows).
  unlit,
}

/// One mesh placed in the level scene.
///
/// Plain data: the views move nodes every frame and `SceneRenderer` draws
/// them. The scene uses metres like the level files, but y points up and z
/// points at the player; the play plane is z = 0.
class SceneNode {
  /// Creates a node drawing [mesh] with [texture].
  SceneNode(
    this.mesh, {
    Texture? texture,
    this.shading = SceneShading.model,
    this.castsShadow = true,
    Vector4? tint,
    this.emission = 0,
    this.gloss = 1,
  }) : texture = texture ?? Texture.standard,
       tint = tint ?? Vector4(1, 1, 1, 1);

  /// The geometry; shared between nodes.
  final Mesh mesh;

  /// The texture; shared between nodes.
  final Texture texture;

  /// How it is lit.
  final SceneShading shading;

  /// Whether it throws a shadow on the back wall.
  bool castsShadow;

  /// Whether it is drawn at all.
  bool visible = true;

  /// Colour multiplier; `w` is the opacity.
  final Vector4 tint;

  /// Extra glow, 0 (none) to 1 (full).
  double emission;

  /// Scales the highlight.
  double gloss;

  /// Blends the result towards a colour; `w` is the amount.
  final Vector4 flash = Vector4.zero();

  /// The node's place in the scene.
  final Matrix4 matrix = Matrix4.identity();

  /// Places the node at level position ([x], [y]) (metres, y down), turned
  /// clockwise by [angle] radians like a physics body, at depth [z].
  ///
  /// [local] is applied first, in the node's own frame.
  void place(
    double x,
    double y, {
    double angle = 0,
    double z = 0,
    double sx = 1,
    double sy = 1,
    double sz = 1,
    Matrix4? local,
  }) {
    matrix
      ..setIdentity()
      ..setTranslationRaw(x, -y, z);
    if (angle != 0) matrix.rotateZ(-angle);
    matrix.scaleByDouble(sx, sy, sz, 1);
    if (local != null) matrix.multiply(local);
  }
}
