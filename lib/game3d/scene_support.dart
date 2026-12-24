import 'dart:developer' as developer;

import 'package:flame_3d/graphics.dart';

/// Whether this device can draw the real-time 3D scene (ADR-0022).
///
/// flame_3d needs Impeller with Flutter GPU. [initialize] is called once in
/// `main()`; when it fails (tests, old GPUs, unsupported platforms) the game
/// keeps drawing its 2D sprites and plays exactly the same.
abstract final class SceneSupport {
  static bool _available = false;

  /// Whether the 3D scene can be used.
  static bool get isAvailable => _available;

  /// Loads the GPU backend and its shader bundles.
  static Future<bool> initialize() async {
    try {
      await GpuBackend.initialize();
      _available = true;
    } on Object catch (error) {
      developer.log(
        '3D scene unavailable, drawing sprites: $error',
        name: 'hook_it.scene3d',
      );
      _available = false;
    }
    return _available;
  }
}
