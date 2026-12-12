import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:material_ui/material_ui.dart';

/// A deliverable object (docs/03-low-level-design.md §2.3, §2.7).
///
/// Renders its collider as a placeholder until the layered 3D-look sprites
/// arrive (ADR-0015).
class PayloadComponent extends BodyComponent {
  PayloadComponent({
    required this.id,
    required this.kind,
    required Vector2 position,
    this.initialAngle = 0,
  }) : spec = kPayloadSpecs[kind]!,
       _initialPosition = position.clone(),
       super(paint: Paint()..color = _colors[kind]!);

  final String id;
  final PayloadKind kind;
  final PayloadSpec spec;

  /// Initial angle in radians.
  final double initialAngle;

  final Vector2 _initialPosition;

  static const Map<PayloadKind, Color> _colors = {
    PayloadKind.rubberBall: Color(0xFFE04848),
    PayloadKind.ironBall: Color(0xFF6E7681),
    PayloadKind.woodBox: Color(0xFFB07A42),
    PayloadKind.balloon: Color(0xFFF2A0C8),
    PayloadKind.boomBarrel: Color(0xFFF08A24),
    PayloadKind.iceBlock: Color(0xFFA8DCF0),
  };

  @override
  Body createBody() {
    final body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: _initialPosition,
        rotation: Rot.fromAngle(initialAngle),
        gravityScale: spec.gravityScale,
        linearDamping: spec.linearDamping,
        isBullet: spec.bullet,
      ),
    );
    final geometry = switch (spec.shape) {
      PayloadShape.circle => Circle(radius: spec.radius),
      PayloadShape.box => Polygon.box(spec.width / 2, spec.height / 2),
    };
    body.createShape(
      geometry,
      ShapeDef(
        density: spec.density,
        material: SurfaceMaterial(
          friction: spec.friction,
          restitution: spec.restitution,
        ),
      ),
    );
    return body;
  }
}
