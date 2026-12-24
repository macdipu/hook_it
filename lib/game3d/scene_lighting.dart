import 'package:flame_3d/core.dart';
import 'package:hook_it/game/render/world_theme.dart';

/// The light of a level scene, sent to `shaders/scene.frag`.
class SceneLighting {
  /// Creates the lighting; colours are linear RGB.
  SceneLighting({
    required this.keyDir,
    required this.keyColor,
    required this.skyColor,
    required this.groundColor,
    required this.fogColor,
    required this.shadowOpacity,
    required this.backdropLight,
  });

  /// The light of [theme].
  factory SceneLighting.of(WorldTheme theme) => switch (theme) {
    WorldTheme.workshop => SceneLighting(
      keyDir: Vector4(-0.45, 0.75, 1.1, 0),
      keyColor: Vector4(1.35, 1.14, 0.86, 1),
      skyColor: Vector4(0.42, 0.46, 0.58, 1),
      groundColor: Vector4(0.20, 0.15, 0.12, 1),
      fogColor: Vector4(0.16, 0.11, 0.09, 0.05),
      shadowOpacity: 0.42,
      backdropLight: 0.8,
    ),
    WorldTheme.forest => SceneLighting(
      keyDir: Vector4(-0.4, 0.8, 1.15, 0),
      keyColor: Vector4(1.35, 1.25, 0.92, 1),
      skyColor: Vector4(0.44, 0.58, 0.58, 1),
      groundColor: Vector4(0.17, 0.21, 0.11, 1),
      fogColor: Vector4(0.38, 0.55, 0.45, 0.05),
      shadowOpacity: 0.26,
      backdropLight: 0.9,
    ),
    WorldTheme.factory => SceneLighting(
      keyDir: Vector4(-0.45, 0.7, 1.1, 0),
      keyColor: Vector4(1.25, 1.06, 0.9, 1),
      skyColor: Vector4(0.42, 0.52, 0.66, 1),
      groundColor: Vector4(0.24, 0.13, 0.08, 1),
      fogColor: Vector4(0.12, 0.14, 0.18, 0.06),
      shadowOpacity: 0.42,
      backdropLight: 0.55,
    ),
  };

  /// Direction towards the key light.
  final Vector4 keyDir;

  /// The key light.
  final Vector4 keyColor;

  /// Ambient light from above.
  final Vector4 skyColor;

  /// Ambient light from below.
  final Vector4 groundColor;

  /// Colour (sRGB) far objects fade to; `w` is the strength per metre.
  final Vector4 fogColor;

  /// How dark the shadows on the back wall are.
  final double shadowOpacity;

  /// How bright the backdrop picture is; dimmer keeps painted gears and
  /// pipes from reading as parts of the puzzle.
  final double backdropLight;

  /// The moving point light; `w` is its range in metres.
  final Vector4 pointPos = Vector4(0, 0, 0, 1);

  /// The colour of the point light.
  final Vector4 pointColor = Vector4.zero();

  /// The camera position.
  final Vector4 eye = Vector4(0, 0, 1, 1);

  /// The matrix that flattens a caster onto the wall at depth [wall].
  Matrix4 shadowMatrix(double wall) {
    final dx = keyDir.x / keyDir.z;
    final dy = keyDir.y / keyDir.z;
    // p - dir * (p.z - wall) / dir.z
    return Matrix4.columns(
      Vector4(1, 0, 0, 0),
      Vector4(0, 1, 0, 0),
      Vector4(-dx, -dy, 0, 0),
      Vector4(dx * wall, dy * wall, wall, 1),
    );
  }
}
