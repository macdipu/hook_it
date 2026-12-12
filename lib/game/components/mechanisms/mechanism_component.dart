import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// Interactive level machinery (docs/05-level-format-spec.md §3.6).
///
/// Subclasses build their bodies and joints in `buildBody`; the main body
/// is drawn, extra bodies (pivots, second platforms) made with
/// [createExtraBody] are destroyed with the component. Behaviour runs only
/// inside fixed ticks, called by the world rules: [preStep] before the
/// physics step and [applyLink] when another mechanism's link fires.
abstract class MechanismComponent extends LevelBodyComponent {
  /// Creates a mechanism drawn with [paint].
  MechanismComponent({super.paint});

  /// The level-file definition (angles in degrees).
  MechanismDef get def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the `userData` of the mechanism's bodies and
  /// shapes (lever handles use [EntityKind.handle] instead).
  EntityRef get ref => EntityRef(EntityKind.mechanism, def.id);

  final List<Body> _extraBodies = [];

  /// Bodies besides the main [body], in creation order.
  List<Body> get extraBodies => List.unmodifiable(_extraBodies);

  /// Creates a body that belongs to this mechanism but is not its main
  /// body.
  @protected
  Body createExtraBody(BodyDef definition) {
    final extra = world.createBody(definition);
    _extraBodies.add(extra);
    return extra;
  }

  /// A solid mechanism shape in [kCategoryMechanism].
  @protected
  ShapeDef partShape({
    double density = kMechanismDensity,
    double tangentSpeed = 0,
  }) => ShapeDef(
    density: density,
    material: SurfaceMaterial(
      // The tuning constant decides, not the library default.
      // ignore: avoid_redundant_argument_values
      friction: kMechanismFriction,
      tangentSpeed: tangentSpeed,
    ),
    filter: Filter(categoryBits: kCategoryMechanism, maskBits: kMaskMechanism),
    userData: ref,
  );

  /// Runs before the physics step of [tick]: kinematic movement.
  void preStep(int tick) {}

  /// Responds to a link [action] from a lever or button. Actions that do
  /// not apply to this mechanism are ignored.
  void applyLink(LinkAction action) {}

  @override
  void onRemove() {
    _extraBodies.forEach(world.destroyBody);
    super.onRemove();
  }
}
