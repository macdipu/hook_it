import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/mechanisms/movement_path.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// A danger (docs/05-level-format-spec.md §3.7, docs/04 §4).
///
/// - `spikes`: static sensor box in [kCategoryHazard]; destroys payloads.
/// - `saw`: sensor circle in [kCategoryHazard] (destroys payloads) plus a
///   cutter circle in [kCategoryHazardCutter] (cuts the rope); kinematic
///   and driven by [path] when it has a `movement`.
/// - `fire`: sensor box in [kCategoryZone]; destroys flammable payloads
///   and ignites explosive ones.
/// - `electric`: a segment in [kCategoryHazardCutter] that cuts the rope
///   while live (see [isLiveAt]).
///
/// Cutters collide with nothing: their mask is [kCategoryQueryOnly], so
/// only the rope-cut ray finds them.
class HazardComponent extends LevelBodyComponent {
  /// Creates the hazard of [def].
  HazardComponent(this.def)
    : path = switch (def) {
        SawDef(:final movement?) => MovementPath(movement),
        _ => null,
      },
      super(paint: Paint()..color = _colorOf(def));

  /// The level-file definition (angles in degrees).
  final HazardDef def;

  /// The path of a moving saw, or `null` for a fixed hazard.
  final MovementPath? path;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.hazard, def.id);

  Shape? _electric;
  bool _live = true;

  static Color _colorOf(HazardDef def) => switch (def) {
    SpikesDef() => const Color(0xFFB8BCC4),
    SawDef() => const Color(0xFFD0D4DA),
    FireDef() => const Color(0x99FF6A1A),
    ElectricDef() => const Color(0xFF7FD8FF),
  };

  /// Whether the electric barrier is live at [tick].
  ///
  /// Always live without a `period`; otherwise live for the first `onTicks`
  /// ticks (default half the period) of every period. Other hazards are
  /// always live.
  bool isLiveAt(int tick) {
    if (def case ElectricDef(:final period?, :final onTicks)) {
      final periodTicks = (period * kTicksPerSecond).round();
      if (periodTicks <= 0) return true;
      return tick % periodTicks < (onTicks ?? periodTicks ~/ 2);
    }
    return true;
  }

  /// Whether the electric barrier is currently live (visible to the rope
  /// ray).
  bool get isLive => _live;

  /// Switches an electric barrier on or off by changing its filter. Call
  /// only between steps (`preStep`).
  set isLive(bool value) {
    final shape = _electric;
    if (shape == null || value == _live) return;
    _live = value;
    shape.filter = _cutterFilter(live: value);
  }

  static Filter _cutterFilter({bool live = true}) => Filter(
    categoryBits: live ? kCategoryHazardCutter : 0,
    maskBits: kMaskHazardCutter,
  );

  ShapeDef _sensor(int category, int mask) => ShapeDef(
    isSensor: true,
    enableSensorEvents: true,
    filter: Filter(categoryBits: category, maskBits: mask),
    userData: ref,
  );

  ShapeDef _cutter() => ShapeDef(filter: _cutterFilter(), userData: ref);

  @override
  Body buildBody() {
    switch (def) {
      case SpikesDef(:final position, :final size, :final angle):
        return world.createBody(
          BodyDef(
            position: position.vector,
            rotation: Rot.fromAngle(degToRad(angle)),
            userData: ref,
          ),
        )..createShape(
          Polygon.box(size.x / 2, size.y / 2),
          _sensor(kCategoryHazard, kMaskHazard),
        );
      case SawDef(:final position, :final radius):
        final start = path?.positionAt(0) ?? position.vector;
        return world.createBody(
            BodyDef(
              type: path == null ? BodyType.static : BodyType.kinematic,
              position: start,
              userData: ref,
            ),
          )
          ..createShape(
            Circle(radius: radius),
            _sensor(kCategoryHazard, kMaskHazard),
          )
          ..createShape(Circle(radius: radius), _cutter());
      case FireDef(:final position, :final size):
        return world.createBody(
          BodyDef(position: position.vector, userData: ref),
        )..createShape(
          Polygon.box(size.x / 2, size.y / 2),
          _sensor(kCategoryZone, kMaskZone),
        );
      case ElectricDef(:final from, :final to):
        final body = world.createBody(BodyDef(userData: ref));
        _electric = body.createShape(
          Segment(point1: from.vector, point2: to.vector),
          _cutter(),
        );
        return body;
    }
  }
}
