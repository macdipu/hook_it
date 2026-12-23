import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/branch_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A springy branch hinged at its root (docs/05 §3.6, docs/04 §8.2,
/// ADR-0020).
///
/// The limb is a dynamic body whose **origin is the tip**, so a rope
/// attached to it (rope joints use body origins) hangs from the tip, and
/// the hook's anchor magnet aims at it. It turns on a revolute joint around
/// [BranchDef.position] whose spring ([BranchDef.stiffness] Hz,
/// [BranchDef.damping] ratio) pulls it back to [BranchDef.angle]. The limb
/// ignores gravity until it breaks, so it rests exactly at that angle.
///
/// Shapes:
/// * the limb, a box in [kCategoryBranch]: payloads collide with it (one
///   landing on it bends it); solids and the hook ray ignore it;
/// * the tip, a ray-cast-only circle in [kCategoryAnchor] whose `userData`
///   is [tipRef] (`anchor:<id>`). The hook treats it as an anchor, so the
///   rope rules hang the held payload from it (rope state `anchored`).
///
/// With a [BranchDef.breakForce], the world rules call [checkBreak] after
/// each step: when the hinge's reaction force exceeds it, the joint is
/// destroyed, the limb falls under gravity and the tip stops being
/// hookable. A rope hanging from it is then cut by the simulation rules.
/// When the falling limb's tip leaves the world bounds, [discard] removes
/// the branch.
///
/// Angles are radians, 0 = +x, positive = clockwise.
///
/// Drawn as a flat placeholder (limb box and tip circle); the art pass can
/// draw from [root], [tip], [limbAngle], [bend], [isBroken] and [isGone]
/// without touching the bodies.
class BranchComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the branch of [def].
  BranchComponent(this.def)
    : restAngle = degToRad(def.angle),
      super(paint: Paint()..color = const Color(0xFF6E4B2A));

  @override
  final BranchDef def;

  /// The rest angle of the limb, in radians.
  final double restAngle;

  /// The branch art, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  BranchArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= BranchArt.resolve(atlas);

  // The limb body's origin is the tip and the limb runs along -x, so in
  // the body frame the root sits at (-length, 0).
  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    a.render(
      canvas,
      root: Offset(-def.length, 0),
      tip: Offset.zero,
      bend: isBroken ? 0 : bend,
    );
  }

  /// The reference of the hookable tip: an anchor with the branch's id.
  EntityRef get tipRef => EntityRef(EntityKind.anchor, def.id);

  late RevoluteJoint _joint;

  int? _brokenTick;
  bool _gone = false;

  /// Whether the limb has snapped off.
  bool get isBroken => _brokenTick != null;

  /// The tick the limb snapped, or `null`.
  int? get brokenTick => _brokenTick;

  /// Whether the broken limb left the level and was destroyed.
  bool get isGone => _gone;

  /// The hinge point in metres.
  Vector2 get root => def.position.vector;

  /// The tip position in metres (the rest tip once gone).
  Vector2 get tip =>
      body.isValid ? body.position : root + unitVector(restAngle) * def.length;

  /// The limb's world angle in radians (the rest angle once gone).
  double get limbAngle => body.isValid ? body.angle : restAngle;

  /// How far the limb is bent from rest, in radians (positive =
  /// clockwise); 0 once broken.
  double get bend => _joint.isValid ? _joint.angle : 0;

  /// The hinge's reaction force from the last step, in newtons; 0 once
  /// broken.
  double get hingeForce => _joint.isValid ? _joint.constraintForce.length : 0;

  /// Snaps the limb when [hingeForce] exceeds [BranchDef.breakForce].
  /// Returns `true` in the tick it breaks. Call only outside the physics
  /// step (the world rules call it in `postStep`).
  bool checkBreak(int tick) {
    final limit = def.breakForce;
    if (limit == null || isBroken || _gone) return false;
    if (hingeForce <= limit) return false;
    _brokenTick = tick;
    _joint.destroy();
    body
      ..gravityScale = 1
      ..isAwake = true;
    for (final shape in body.shapes) {
      if (shape.filter.categoryBits == kCategoryAnchor) {
        // No mask: queries skip it, so the falling tip is not hookable.
        shape.filter = Filter(categoryBits: kCategoryAnchor, maskBits: 0);
      }
    }
    return true;
  }

  /// Destroys the branch's bodies and removes the component. Call only
  /// outside the physics step.
  void discard() {
    if (_gone) return;
    _gone = true;
    extraBodies.forEach(world.destroyBody);
    world.destroyBody(body);
    removeFromParent();
  }

  @override
  Body buildBody() {
    final length = def.length;
    // The root turns with the rest angle, so the joint's relative angle
    // starts at 0 and never nears ±π (a reference angle of π makes Box2D
    // unwind it and the spring pulls the wrong way).
    final rootBody = createExtraBody(
      BodyDef(
        position: root,
        rotation: Rot.fromAngle(restAngle),
        userData: ref,
      ),
    );
    final limb =
        world.createBody(
            BodyDef(
              type: BodyType.dynamic,
              position: root + unitVector(restAngle) * length,
              rotation: Rot.fromAngle(restAngle),
              gravityScale: 0,
              userData: tipRef,
            ),
          )
          ..createShape(
            Polygon.offsetBox(
              length / 2,
              kBranchThickness / 2,
              center: Vector2(-length / 2, 0),
            ),
            ShapeDef(
              density: kBranchDensity,
              material: SurfaceMaterial(friction: kBranchFriction),
              filter: Filter(
                categoryBits: kCategoryBranch,
                maskBits: kMaskBranch,
              ),
              userData: ref,
            ),
          )
          ..createShape(
            Circle(radius: kBranchTipRadius),
            ShapeDef(
              density: 0,
              filter: Filter(
                categoryBits: kCategoryAnchor,
                maskBits: kMaskAnchor,
              ),
              userData: tipRef,
            ),
          );
    _joint = world.physicsWorld.createRevoluteJoint(
      RevoluteJointDef(
        bodyA: rootBody,
        bodyB: limb,
        localAnchorB: Vector2(-length, 0),
        enableSpring: true,
        hertz: def.stiffness,
        dampingRatio: def.damping,
      ),
    );
    return limb;
  }
}
