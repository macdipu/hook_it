/// Payload materials (docs/04-physics-spec.md §5). Starting values, tuned in
/// the sandbox. Changing any value needs a replay-test run.
library;

/// The kinds of payload a level can contain (docs/05-level-format-spec.md
/// §3.2). The names match the JSON `kind` values.
enum PayloadKind {
  rubberBall,
  ironBall,
  woodBox,
  balloon,
  boomBarrel,
  iceBlock,
}

/// Collider shape of a payload.
enum PayloadShape { circle, box }

/// Physical and gameplay properties of one payload kind. Sizes in metres.
class PayloadSpec {
  const PayloadSpec({
    required this.shape,
    required this.density,
    required this.friction,
    required this.restitution,
    this.radius = 0,
    this.width = 0,
    this.height = 0,
    this.gravityScale = 1,
    this.linearDamping = 0,
    this.bullet = false,
    this.floats = false,
    this.metallic = false,
    this.flammable = false,
    this.fragileToSpikes = false,
    this.explosive = false,
  });

  final PayloadShape shape;

  /// Circle radius (m); only for [PayloadShape.circle].
  final double radius;

  /// Box size (m); only for [PayloadShape.box].
  final double width;
  final double height;

  final double density;
  final double friction;

  /// Bounciness of the payload's surface, in `[0, 1]`.
  ///
  /// Box2D v3 mixes restitution by max, so this is the least the payload
  /// bounces on anything; a rubber solid makes any payload bounce at
  /// `kRubberRestitution` (docs/04 §5.1).
  final double restitution;
  final double gravityScale;
  final double linearDamping;

  /// Continuous collision for small, fast payloads.
  final bool bullet;

  final bool floats;
  final bool metallic;
  final bool flammable;
  final bool fragileToSpikes;
  final bool explosive;
}

const Map<PayloadKind, PayloadSpec> kPayloadSpecs = {
  PayloadKind.rubberBall: PayloadSpec(
    shape: PayloadShape.circle,
    radius: 0.35,
    density: 1,
    friction: 0.6,
    // Moderate on hard surfaces; rubber solids give it 0.7 (docs/04 §5.1).
    restitution: 0.45,
    bullet: true,
  ),
  PayloadKind.ironBall: PayloadSpec(
    shape: PayloadShape.circle,
    radius: 0.4,
    density: 7.5,
    friction: 0.5,
    restitution: 0.1,
    metallic: true,
  ),
  PayloadKind.woodBox: PayloadSpec(
    shape: PayloadShape.box,
    width: 0.8,
    height: 0.8,
    density: 0.6,
    friction: 0.8,
    restitution: 0.15,
    floats: true,
    flammable: true,
  ),
  PayloadKind.balloon: PayloadSpec(
    shape: PayloadShape.circle,
    radius: 0.4,
    density: 0.05,
    friction: 0.2,
    restitution: 0.3,
    gravityScale: -0.35,
    linearDamping: 1.5,
    flammable: true,
    fragileToSpikes: true,
  ),
  PayloadKind.boomBarrel: PayloadSpec(
    shape: PayloadShape.box,
    width: 0.7,
    height: 0.9,
    density: 1.2,
    friction: 0.6,
    restitution: 0.1,
    explosive: true,
  ),
  PayloadKind.iceBlock: PayloadSpec(
    shape: PayloadShape.box,
    width: 0.8,
    height: 0.8,
    density: 0.9,
    friction: 0.02,
    restitution: 0.05,
  ),
};
