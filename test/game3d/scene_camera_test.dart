import 'package:flame_3d/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/game3d/scene_camera.dart';
import 'package:hook_it/game3d/scene_lighting.dart';

/// The 3D picture must line up with the 2D game's touches and overlays
/// (ADR-0022), wherever the eye is.
void main() {
  /// Where [p] lands on a [size] screen, in pixels from the top left.
  Vector2 project(SceneCamera camera, Vector3 p, Vector2 size) {
    final clip = (camera.projectionMatrix * camera.viewMatrix as Matrix4)
        .transform(Vector4(p.x, p.y, p.z, 1));
    expect(clip.z / clip.w, inInclusiveRange(0, 1));
    return Vector2(
      (clip.x / clip.w + 1) / 2 * size.x,
      (1 - clip.y / clip.w) / 2 * size.y,
    );
  }

  for (final (name, size, corner, scale) in [
    ('tall phone', Vector2(400, 900), Vector2(0, (900 - 711.2) / 2), 40.0),
    ('tablet', Vector2(1000, 889), Vector2(250, 0), 50.0),
  ]) {
    for (final eye in [Vector3(0, 3, 17), Vector3(1.8, 2.6, 17)]) {
      test('level metres match the 2D camera on a $name, eye $eye', () {
        final camera = SceneCamera(levelWidth: 10, levelHeight: 17.78);
        camera.viewport.size = size;
        camera.eye.setFrom(eye);
        for (final (x, y) in [(0.0, 0.0), (10.0, 17.78), (3.2, 11.6)]) {
          final at = project(camera, Vector3(x, -y, 0), size);
          expect(at.x, closeTo(corner.x + x * scale, 0.02));
          expect(at.y, closeTo(corner.y + y * scale, 0.02));
        }
      });
    }
  }

  test('shadows land on the wall, away from the light', () {
    final light = SceneLighting.of(WorldTheme.workshop);
    final shadow = light.shadowMatrix(-1.5).transform3(Vector3(3, -4, 0));
    expect(shadow.z, closeTo(-1.5, 1e-9));
    expect(shadow.x, greaterThan(3));
    expect(shadow.y, lessThan(-4));
  });
}
