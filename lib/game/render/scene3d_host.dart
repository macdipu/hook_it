import 'package:flame/components.dart';

/// A game whose bodies may be drawn by the real-time 3D scene (ADR-0022).
///
/// While [scene3d] is on, body components skip their sprites and only flat
/// overlays (aim line, markers, wind, sparks) are drawn in 2D. Visual only.
abstract interface class Scene3dHost {
  /// Whether the 3D scene draws the bodies.
  bool get scene3d;

  /// Whether [component] lives in a game whose 3D scene is on.
  static bool isOn(Component component) {
    final game = component.findGame();
    return game is Scene3dHost && (game! as Scene3dHost).scene3d;
  }
}
