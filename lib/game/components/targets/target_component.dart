import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/targets/target_marker_painter.dart';
import 'package:hook_it/game/components/targets/target_markers.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/game/render/target_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A receiver payloads are delivered to (docs/05-level-format-spec.md
/// §3.4).
///
/// A static sensor rectangle in [kCategoryTarget]. A payload counts as in
/// the target when its centre of mass is inside the rectangle; [accepts]
/// decides which payloads count at all.
///
/// Above the rectangle it draws one marker per `accepts` entry (payload
/// kind glyphs and tag chips, see [targetMarkersFor]); that drawing is
/// visual only and never touches the body.
class TargetComponent extends LevelBodyComponent with SceneArtRendering {
  /// Creates the target of [def].
  ///
  /// [_payloadKinds] maps payload ids to kinds for the markers; when it is
  /// `null` the kinds are read from the sibling [PayloadComponent]s the
  /// first time the target is drawn.
  TargetComponent(this.def, {this._payloadKinds})
    : super(paint: Paint()..color = const Color(0x6648C878));

  /// The level-file definition (angles in degrees).
  final TargetDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.target, def.id);

  /// The tag prefix in `accepts` entries (`tag:<tag>`).
  static const String tagPrefix = 'tag:';

  /// Whether the payload [payloadId] with [tags] counts for this target.
  ///
  /// An empty `accepts` list accepts every payload.
  bool accepts(EntityId payloadId, Set<String> tags) {
    if (def.accepts.isEmpty) return true;
    for (final entry in def.accepts) {
      if (entry.startsWith(tagPrefix)) {
        if (tags.contains(entry.substring(tagPrefix.length))) return true;
      } else if (entry == payloadId) {
        return true;
      }
    }
    return false;
  }

  /// Whether [point] (world, metres) is inside the sensor rectangle.
  bool containsWorldPoint(Vector2 point) =>
      body.shapes.any((s) => s.testPoint(point));

  @override
  Body buildBody() =>
      world.createBody(
        BodyDef(
          position: def.position.vector,
          rotation: Rot.fromAngle(degToRad(def.angle)),
          userData: ref,
        ),
      )..createShape(
        Polygon.box(def.size.x / 2, def.size.y / 2),
        ShapeDef(
          isSensor: true,
          enableSensorEvents: true,
          filter: Filter(categoryBits: kCategoryTarget, maskBits: kMaskTarget),
          userData: ref,
        ),
      );

  // ---- Rendering (visual only) ----

  final Map<EntityId, PayloadKind>? _payloadKinds;
  final TargetMarkerPainter _markerPainter = TargetMarkerPainter();
  List<TargetMarker>? _markers;
  List<Vector2> _markerCentres = const [];

  /// The markers drawn above the target, or `null` before they are known.
  List<TargetMarker>? get markers => _markers;

  void _resolveMarkers() {
    final kinds =
        _payloadKinds ??
        {
          for (final p
              in parent?.children.whereType<PayloadComponent>() ??
                  const <PayloadComponent>[])
            p.id: p.kind,
        };
    final markers = _markers = targetMarkersFor(def.accepts, kinds);
    _markerCentres = layoutTargetMarkers(markers.length, def.size.vector);
  }

  /// The target art, or `null` to draw the placeholder.
  TargetArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) =>
      art ??= TargetArt.resolve(atlas, def.kind);

  /// Always drawn: the 3D scene has the basket, but not its markers.
  @override
  bool get hasSceneModel => false;

  @override
  void render(Canvas canvas) {
    final a = art;
    if (Scene3dHost.isOn(this)) {
      // Only the markers below.
    } else if (a == null) {
      super.render(canvas);
    } else {
      a.render(
        canvas,
        Rect.fromCenter(
          center: Offset.zero,
          width: def.size.x,
          height: def.size.y,
        ),
      );
    }
    if (_markers == null && (_payloadKinds != null || parent != null)) {
      _resolveMarkers();
    }
    final markers = _markers;
    if (markers == null || markers.isEmpty) return;
    _markerPainter.paint(canvas, markers, _markerCentres);
  }

  @override
  void onRemove() {
    _markerPainter.dispose();
    super.onRemove();
  }
}
