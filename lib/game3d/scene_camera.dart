import 'dart:math' as math;

import 'package:flame_3d/camera.dart';
import 'package:flame_3d/core.dart';

/// A camera whose view of the play plane never moves (ADR-0022).
///
/// The physics plane z = 0 is always mapped to the same screen rectangle as
/// the 2D game's letterboxed camera, wherever the eye is: the frustum is
/// skewed (off-axis) instead of turned. So moving the eye gives parallax and
/// shows the tops and sides of things, while touches, the aim line and the
/// colliders stay exactly on the picture.
class SceneCamera extends CameraComponent3D {
  /// Creates the camera for a level of [levelWidth] x [levelHeight] metres.
  SceneCamera({
    required this.levelWidth,
    required this.levelHeight,
    super.world,
  });

  /// The level width in metres.
  final double levelWidth;

  /// The level height in metres.
  final double levelHeight;

  /// The eye relative to the middle of the level.
  final Vector3 eye = Vector3(0, 3, 17);

  static const double _nearestZ = 4;
  static const double _farthestZ = -12;

  final Matrix4 _view = Matrix4.identity();
  final Matrix4 _projection = Matrix4.zero();

  /// The eye in scene coordinates.
  Vector3 get scenePosition =>
      Vector3(levelWidth / 2 + eye.x, -levelHeight / 2 + eye.y, eye.z);

  @override
  Matrix4 get viewMatrix {
    final p = scenePosition;
    return _view
      ..setIdentity()
      ..setTranslationRaw(-p.x, -p.y, -p.z);
  }

  @override
  Matrix4 get projectionMatrix {
    final size = viewport.virtualSize;
    // Pixels per metre of the 2D camera's fitted, centred viewport.
    final scale = math.min(size.x / levelWidth, size.y / levelHeight);
    final halfW = size.x / scale / 2;
    final halfH = size.y / scale / 2;
    final near = eye.z - _nearestZ;
    final far = eye.z - _farthestZ;
    final k = near / eye.z;
    final left = (-halfW - eye.x) * k;
    final right = (halfW - eye.x) * k;
    final bottom = (-halfH - eye.y) * k;
    final top = (halfH - eye.y) * k;
    // Depth 0..1, as Impeller expects.
    return _projection
      ..setZero()
      ..setEntry(0, 0, 2 * near / (right - left))
      ..setEntry(0, 2, (right + left) / (right - left))
      ..setEntry(1, 1, 2 * near / (top - bottom))
      ..setEntry(1, 2, (top + bottom) / (top - bottom))
      ..setEntry(2, 2, -far / (far - near))
      ..setEntry(2, 3, -far * near / (far - near))
      ..setEntry(3, 2, -1);
  }
}
