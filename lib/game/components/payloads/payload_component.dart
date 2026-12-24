import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/payloads/payload_art_rendering.dart';
import 'package:hook_it/game/feedback/juice.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A deliverable object (docs/03-low-level-design.md §2.3, §2.7).
///
/// A dynamic body with one shape in [kCategoryPayload], its material from
/// [kPayloadSpecs]. The shape reports contact, hit and sensor events, so
/// targets, gears, hazards, zones, springs and barrels can see it.
///
/// Draws its atlas sprites ([PayloadArtRendering], ADR-0015), or its
/// collider as a placeholder when the atlas has none.
class PayloadComponent extends LevelBodyComponent with PayloadArtRendering {
  /// Creates payload [id] of [kind] at [position] (metres), rotated by
  /// [initialAngle] radians and moving at [initialVelocity] m/s.
  PayloadComponent({
    required this.id,
    required this.kind,
    required Vector2 position,
    this.initialAngle = 0,
    Vector2? initialVelocity,
    this.tags = const {},
    this.isRequired = true,
  }) : spec = kPayloadSpecs[kind]!,
       _initialPosition = position.clone(),
       _initialVelocity = initialVelocity?.clone() ?? Vector2.zero(),
       super(paint: Paint()..color = _colors[kind]!);

  /// The entity id from the level file.
  final EntityId id;

  /// The payload kind.
  @override
  final PayloadKind kind;

  /// The material and gameplay flags of [kind].
  final PayloadSpec spec;

  /// Initial angle in radians.
  final double initialAngle;

  /// The tags deliveries can match on.
  final Set<String> tags;

  /// Whether losing this payload fails the level.
  final bool isRequired;

  /// How the picture of it is squashed by the last hit (cosmetic).
  @override
  final ImpactSquash squash = ImpactSquash();

  final Vector2 _initialPosition;
  final Vector2 _initialVelocity;

  /// The reference stored as the body and shape `userData`.
  @override
  EntityRef get ref => EntityRef(EntityKind.payload, id);

  /// How strongly water lifts this payload, as a multiple of its weight.
  double get buoyancy => spec.floats
      ? kBuoyancyFloating
      : spec.metallic
      ? kBuoyancyMetallic
      : kBuoyancyDefault;

  static const Map<PayloadKind, Color> _colors = {
    PayloadKind.rubberBall: Color(0xFFE04848),
    PayloadKind.ironBall: Color(0xFF6E7681),
    PayloadKind.woodBox: Color(0xFFB07A42),
    PayloadKind.balloon: Color(0xFFF2A0C8),
    PayloadKind.boomBarrel: Color(0xFFF08A24),
    PayloadKind.iceBlock: Color(0xFFA8DCF0),
  };

  @override
  Body buildBody() {
    final body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: _initialPosition,
        rotation: Rot.fromAngle(initialAngle),
        linearVelocity: _initialVelocity,
        gravityScale: spec.gravityScale,
        linearDamping: spec.linearDamping,
        isBullet: spec.bullet,
        userData: ref,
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
        filter: Filter(categoryBits: kCategoryPayload, maskBits: kMaskPayload),
        userData: ref,
        enableSensorEvents: true,
        enableContactEvents: true,
        enableHitEvents: true,
      ),
    );
    return body;
  }
}
