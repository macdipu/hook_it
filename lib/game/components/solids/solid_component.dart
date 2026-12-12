import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// The surface of a solid material: friction and restitution.
typedef SurfaceValues = ({double friction, double restitution});

/// Friction and restitution per solid material (docs/05 §3.5).
const Map<SolidMaterial, SurfaceValues> kSolidSurfaces = {
  SolidMaterial.wood: (friction: kWoodFriction, restitution: kWoodRestitution),
  SolidMaterial.metal: (
    friction: kMetalFriction,
    restitution: kMetalRestitution,
  ),
  SolidMaterial.stone: (
    friction: kStoneFriction,
    restitution: kStoneRestitution,
  ),
  SolidMaterial.rubber: (
    friction: kRubberFriction,
    restitution: kRubberRestitution,
  ),
  SolidMaterial.ice: (friction: kIceFriction, restitution: kIceRestitution),
};

/// Static level geometry (docs/05-level-format-spec.md §3.5).
///
/// One static body in [kCategorySolid]. `box` and `circle` bodies sit at
/// their centre; `poly` and `chain` bodies sit at the origin with their
/// points in world coordinates. A `chain` is built from one two-sided
/// segment per pair of points, so every listed segment is solid (Box2D's
/// own chains turn the end segments into invisible ghosts).
class SolidComponent extends LevelBodyComponent {
  /// Creates the solid of [def].
  SolidComponent(this.def)
    : super(paint: Paint()..color = _colors[def.material]!);

  /// The level-file definition (angles in degrees).
  final SolidDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.solid, def.id);

  static const Map<SolidMaterial, Color> _colors = {
    SolidMaterial.wood: Color(0xFF5B4632),
    SolidMaterial.metal: Color(0xFF59626B),
    SolidMaterial.stone: Color(0xFF4E5450),
    SolidMaterial.rubber: Color(0xFF3B3B44),
    SolidMaterial.ice: Color(0xFF8FC6DA),
  };

  ShapeDef _shapeDef() {
    final surface = kSolidSurfaces[def.material]!;
    return ShapeDef(
      material: SurfaceMaterial(
        friction: surface.friction,
        restitution: surface.restitution,
      ),
      // kCategorySolid happens to equal the default category.
      // ignore: avoid_redundant_argument_values
      filter: Filter(categoryBits: kCategorySolid, maskBits: kMaskSolid),
      userData: ref,
    );
  }

  @override
  Body buildBody() {
    final shapeDef = _shapeDef();
    switch (def) {
      case BoxSolidDef(:final position, :final size, :final angle):
        return world.createBody(
          BodyDef(
            position: position.vector,
            rotation: Rot.fromAngle(degToRad(angle)),
            userData: ref,
          ),
        )..createShape(Polygon.box(size.x / 2, size.y / 2), shapeDef);
      case CircleSolidDef(:final position, :final radius):
        return world.createBody(
          BodyDef(position: position.vector, userData: ref),
        )..createShape(Circle(radius: radius), shapeDef);
      case PolySolidDef(:final points):
        return world.createBody(BodyDef(userData: ref))
          ..createShape(Polygon([for (final p in points) p.vector]), shapeDef);
      case ChainSolidDef(:final points):
        final body = world.createBody(BodyDef(userData: ref));
        for (var i = 1; i < points.length; i++) {
          body.createShape(
            Segment(point1: points[i - 1].vector, point2: points[i].vector),
            shapeDef,
          );
        }
        return body;
    }
  }
}
