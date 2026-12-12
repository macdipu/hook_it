import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

/// A tick-driven path for kinematic movers (docs/04-physics-spec.md §3,
/// docs/05-level-format-spec.md §3.10).
///
/// The position is a pure function of the tick: no state is kept between
/// ticks and no frame `dt` is used. The mover travels at constant speed
/// along the polyline:
/// - [MovementMode.pingpong] goes from the first point to the last and
///   back within one [MovementDef.period];
/// - [MovementMode.loop] goes through every point and back to the first
///   along a closing segment within one period.
///
/// [MovementDef.phase] is a fraction of the period, so `0.5` starts half a
/// cycle in. Path points are world positions in metres.
class MovementPath {
  /// Creates the path of [def].
  MovementPath(this.def)
    : _points = [
        for (final p in def.path) Vector2(p.x, p.y),
        if (def.mode == MovementMode.loop && def.path.length > 1)
          Vector2(def.path.first.x, def.path.first.y),
      ] {
    var total = 0.0;
    _cumulative.add(0);
    for (var i = 1; i < _points.length; i++) {
      total += _points[i].distanceTo(_points[i - 1]);
      _cumulative.add(total);
    }
    _length = total;
  }

  /// The movement definition.
  final MovementDef def;

  final List<Vector2> _points;
  final List<double> _cumulative = [];
  late final double _length;

  /// The position at [tick] (time `tick * kFixedDt`), in metres.
  Vector2 positionAt(int tick) {
    if (_points.isEmpty) return Vector2.zero();
    if (_points.length == 1 || _length == 0 || def.period <= 0) {
      return _points.first.clone();
    }
    final cycles = tick * kFixedDt / def.period + def.phase;
    final u = cycles - cycles.floorToDouble();
    final s = switch (def.mode) {
      MovementMode.pingpong => u < 0.5 ? 2 * u : 2 - 2 * u,
      MovementMode.loop => u,
    };
    return _pointAtDistance(s * _length);
  }

  /// The velocity that carries a body from [current] to the position of
  /// [nextTick] in exactly one fixed step.
  Vector2 velocityTowards(Vector2 current, int nextTick) =>
      (positionAt(nextTick) - current)..scale(1 / kFixedDt);

  Vector2 _pointAtDistance(double distance) {
    for (var i = 1; i < _points.length; i++) {
      if (distance <= _cumulative[i] || i == _points.length - 1) {
        final segment = _cumulative[i] - _cumulative[i - 1];
        final t = segment == 0
            ? 0.0
            : ((distance - _cumulative[i - 1]) / segment).clamp(0.0, 1.0);
        final a = _points[i - 1];
        final b = _points[i];
        return a + (b - a) * t;
      }
    }
    return _points.last.clone();
  }
}
