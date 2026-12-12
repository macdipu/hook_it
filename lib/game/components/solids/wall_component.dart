import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:material_ui/material_ui.dart';

/// A static box solid (docs/05-level-format-spec.md §3.5, `type: box`).
class WallComponent extends BodyComponent {
  WallComponent({
    required Vector2 position,
    required Vector2 size,
    this.initialAngle = 0,
    this.friction = 0.6,
    this.restitution = 0,
  }) : _position = position.clone(),
       _size = size.clone(),
       super(paint: Paint()..color = const Color(0xFF5B4632));

  final Vector2 _position;
  final Vector2 _size;

  /// Angle in radians.
  final double initialAngle;
  final double friction;
  final double restitution;

  @override
  Body createBody() {
    return world.createBody(
      BodyDef(position: _position, rotation: Rot.fromAngle(initialAngle)),
    )..createShape(
      Polygon.box(_size.x / 2, _size.y / 2),
      ShapeDef(
        material: SurfaceMaterial(friction: friction, restitution: restitution),
      ),
    );
  }
}
