import 'dart:typed_data';
import 'dart:ui' show Color, Image, instantiateImageCodec;

import 'package:flame/flame.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/parser.dart';
import 'package:flame_3d/resources.dart';
import 'package:hook_it/game3d/scene_material.dart';
import 'package:hook_it/game3d/scene_node.dart';

/// A Blender model ready to draw.
class SceneModel {
  /// Wraps [mesh] and its [texture].
  SceneModel(this.mesh, this.texture) : bounds = mesh.aabb;

  /// The geometry, using the shared scene material.
  final Mesh mesh;

  /// The colour | masks atlas.
  final Texture texture;

  /// The size of the model in metres.
  final Aabb3 bounds;

  /// Its width, height and depth.
  Vector3 get size => bounds.max - bounds.min;

  /// A new node drawing this model.
  SceneNode node({bool castsShadow = true}) =>
      SceneNode(mesh, texture: texture, castsShadow: castsShadow);

  /// The transform that centres the model and stretches it to [width] x
  /// [height] metres, keeping its depth unless [depth] is given.
  Matrix4 fit(double width, double height, {double? depth}) {
    final s = size;
    final c = bounds.center;
    return Matrix4.identity()
      ..scaleByDouble(
        width / s.x,
        height / s.y,
        depth == null ? 1 : depth / s.z,
        1,
      )
      ..translateByDouble(-c.x, -c.y, -c.z, 1);
  }
}

/// Loads the scene's models and textures once per app run.
abstract final class SceneAssets {
  static final Map<String, Future<SceneModel>> _models = {};
  static final Map<String, Future<Texture>> _textures = {};

  /// The model `assets/models/<name>.glb`.
  static Future<SceneModel> model(String name) =>
      _models[name] ??= _loadModel(name);

  /// The tile texture `assets/models/tiles/<name>.png`.
  static Future<Texture> tile(String name) => _texture('models/tiles/$name');

  /// The backdrop `assets/models/backdrops/<name>.jpg`.
  static Future<Texture> backdrop(String name) =>
      _texture('models/backdrops/$name', extension: 'jpg');

  static Future<SceneModel> _loadModel(String name) async {
    final model = await ModelParser.parse('models/$name.glb');
    final mesh = Mesh();
    Texture texture = Texture.standard;
    for (final node in model.nodes.values) {
      for (final surface in node.mesh?.surfaces ?? const <Surface>[]) {
        final material = surface.material;
        if (material is SpatialMaterial) texture = material.albedoTexture;
        surface.material = SceneMaterial.shared;
        mesh.addSurface(surface);
      }
    }
    return SceneModel(mesh, texture);
  }

  static Future<Texture> _texture(String path, {String extension = 'png'}) =>
      _textures[path] ??= () async {
        // Flame's image cache looks under assets/images/, so read it here.
        final bytes = await Flame.assets.readBinaryFile('$path.$extension');
        final codec = await _decode(bytes);
        return await ImageTexture.create(codec);
      }();

  /// A lit 2 x 1 atlas of one [color] with the given masks.
  static Texture solid(
    Color color, {
    double metal = 0,
    double rough = 0.6,
    double glow = 0,
  }) => _solids.putIfAbsent(
    '$color $metal $rough $glow',
    () => _solidTexture(color, metal, rough, glow),
  );

  /// Plain matt white, for meshes coloured by their node's tint.
  static Texture get matt => solid(const Color(0xFFFFFFFF), rough: 0.85);

  static final Map<String, Texture> _solids = {};

  static Future<Image> _decode(Uint8List bytes) async {
    final codec = await instantiateImageCodec(bytes);
    return (await codec.getNextFrame()).image;
  }

  static Texture _solidTexture(
    Color color,
    double metal,
    double rough,
    double glow,
  ) {
    int byte(double v) => (v * 255).round().clamp(0, 255);
    // Four texels wide, so sampling the middle of a half never blends.
    final left = [byte(color.r), byte(color.g), byte(color.b), 255];
    final right = [byte(metal), byte(rough), byte(glow), 255];
    return Texture(
      Uint8List.fromList([...left, ...left, ...right, ...right]).buffer
          .asByteData(),
      width: 4,
      height: 1,
    );
  }
}
