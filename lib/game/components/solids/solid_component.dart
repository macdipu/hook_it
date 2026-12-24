import 'dart:ui' show Picture, PictureRecorder;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/game/render/chain_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/game/render/solid_art.dart';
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
///
/// With the common atlas loaded, boxes draw their material tile 9-slice
/// and polygons and circles are filled with it ([SolidArt]); the drawing is
/// recorded once, since the body never moves. Chains draw a tiled strip
/// of their material along every segment ([renderChainArt]). Every solid
/// without art keeps the flat placeholder colour.
class SolidComponent extends LevelBodyComponent with SceneArtRendering {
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

  /// The material tile, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  SolidArt? art;

  Picture? _picture;

  /// Open chains have no 3D mesh; they keep their strip.
  @override
  bool get hasSceneModel => def is! ChainSolidDef;

  @override
  void resolveArt(HookItAtlas? atlas) =>
      art ??= SolidArt.resolve(atlas, def.material);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    canvas.drawPicture(_picture ??= _record(a));
  }

  /// Records the art in the body's frame (metres).
  Picture _record(SolidArt a) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    switch (def) {
      case BoxSolidDef(:final size):
        a.renderBox(
          canvas,
          Rect.fromCenter(center: Offset.zero, width: size.x, height: size.y),
        );
      case CircleSolidDef(:final radius):
        a.renderShape(
          canvas,
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius)),
        );
      case PolySolidDef(:final points):
        // The body sits at the origin, so world points are body points.
        a.renderShape(
          canvas,
          Path()..addPolygon([for (final p in points) Offset(p.x, p.y)], true),
        );
      case ChainSolidDef(:final points):
        // Like polygons, chain bodies sit at the origin.
        renderChainArt(canvas, a, [for (final p in points) Offset(p.x, p.y)]);
    }
    return recorder.endRecording();
  }

  @override
  void onRemove() {
    _picture?.dispose();
    _picture = null;
    super.onRemove();
  }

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
