import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/rope_joint.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/solids/wall_component.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:material_ui/material_ui.dart';

/// Physics sandbox (docs/04-physics-spec.md §9, milestone M1). DEBUG_TOOLS
/// only. One payload of each kind and a rubber ball swinging on a rope.
///
/// Hard-coded until the level pipeline exists (M3); then it becomes
/// `sandbox.json`.
class SandboxGame extends Forge2DGame<LevelWorld> {
  SandboxGame()
    : super(
        world: LevelWorld(),
        metersToPixels: 1,
        camera: CameraComponent.withFixedResolution(
          width: kDesignWorldWidth,
          height: kDesignWorldHeight,
        ),
      );

  @override
  Color backgroundColor() => const Color(0xFF1E2A2A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..position = Vector2.zero();
    await _build();
  }

  /// Rebuilds the scene from scratch and restarts at tick 0.
  Future<void> reset() async {
    world
      ..removeAll(world.children)
      ..clock.reset();
    await _build();
  }

  Future<void> _build() async {
    const w = kDesignWorldWidth;
    const h = kDesignWorldHeight;
    final walls = [
      WallComponent(position: Vector2(w / 2, h - 0.3), size: Vector2(w, 0.6)),
      WallComponent(position: Vector2(0.15, h / 2), size: Vector2(0.3, h)),
      WallComponent(position: Vector2(w - 0.15, h / 2), size: Vector2(0.3, h)),
      WallComponent(
        position: Vector2(6.5, 11),
        size: Vector2(3.5, 0.3),
        initialAngle: -0.2,
      ),
    ];
    final payloads = [
      for (final (i, kind) in PayloadKind.values.indexed)
        PayloadComponent(
          id: 'p${i + 1}',
          kind: kind,
          position: Vector2(1.2 + i * 1.4, 13),
        ),
    ];
    final anchor = _AnchorComponent(Vector2(3, 3));
    final swinging = PayloadComponent(
      id: 'swing',
      kind: PayloadKind.rubberBall,
      position: Vector2(7, 3),
    );
    await world.addAll([...walls, ...payloads, anchor, swinging]);
    world.physicsWorld.createDistanceJoint(
      ropeJointDef(bodyA: anchor.body, bodyB: swinging.body, maxLength: 4),
    );
    await world.add(_RopeLine(anchor, swinging));
  }
}

/// Static hook point; rendered as a small ring.
class _AnchorComponent extends BodyComponent {
  _AnchorComponent(Vector2 position)
    : _position = position.clone(),
      super(paint: Paint()..color = const Color(0xFFD4A84A));

  final Vector2 _position;

  @override
  Body createBody() =>
      world.createBody(BodyDef(position: _position))
        ..createShape(Circle(radius: 0.15), ShapeDef(isSensor: true));
}

/// Straight debug line between the rope ends (the Verlet rope comes in M2).
class _RopeLine extends Component {
  _RopeLine(this.a, this.b);

  final BodyComponent a;
  final BodyComponent b;

  static final Paint _paint = Paint()
    ..color = const Color(0xFFEDE3CF)
    ..strokeWidth = 0.05;

  @override
  void render(Canvas canvas) {
    canvas.drawLine(
      a.body.position.toOffset(),
      b.body.position.toOffset(),
      _paint,
    );
  }
}
