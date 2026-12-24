import 'dart:math' as math;

import 'package:hook_it/core/constants/level_constants.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/vec2.dart';
import 'package:hook_it/levels/validation_issue.dart';

/// An extra validation rule plugged into [LevelValidator].
///
/// The replay lane adds L009 (solution exists) and L010 (solution wins)
/// this way, since they need files and the simulation.
typedef LevelCheck = Iterable<ValidationIssue> Function(LevelDefinition level);

/// The prefix of a tag reference in `targets[].accepts`.
const String kTagPrefix = 'tag:';

const double _degToRad = math.pi / 180;

/// Tolerance for geometric comparisons (m, m²).
const double _epsilon = 1e-9;

/// Tolerance when summing turning angles (radians).
const double _angleEpsilon = 1e-6;

/// Checks a parsed level against docs/05-level-format-spec.md §4.
///
/// Pure Dart, so the game and `tool/validate_levels.dart` share it. Rules:
///
/// * **L001** `schemaVersion` equals [kLevelSchemaVersion] (after
///   migration).
/// * **L002** ids are unique across payloads, anchors, targets, solids,
///   mechanisms, hazards, zones and gears.
/// * **L003** every delivery names an existing target and exactly one of an
///   existing payload or a tag at least one payload carries; the target
///   accepts that payload (by id or `tag:`); every `accepts` entry names an
///   existing payload or a carried tag.
/// * **L004** every entity reference point is inside `[0, width] ×
///   [0, height]` (edges count as inside): centres, poly and chain points,
///   electric `from`/`to`, pulley platforms, seesaw pivots and movement
///   path points. Extents aren't checked, so a floor may overhang.
/// * **L005** the launcher isn't inside or on the edge of a box (rotated by
///   its angle in degrees), circle or poly solid. Chains are open lines and
///   are skipped.
/// * **L006** poly solids have [kMinPolyVertices]..[kMaxPolyVertices]
///   vertices, are strictly convex and simple, and are clockwise on screen
///   (y down). Clockwise is a positive shoelace sum
///   `Σ (x[i]·y[i+1] − x[i+1]·y[i])`.
/// * **L007** `stars.maxMoves` ≥ 1.
/// * **L008** lever and button links target existing mechanisms.
/// * **L011** (warning) body dimensions below [kMinBodySize]: payload specs,
///   box and target sizes, circle and saw diameters, mechanism sizes and
///   lever handles, branch lengths, cog diameters and tooth widths.
/// * **L012** (warning) more than [kMaxDynamicBodies] dynamic bodies:
///   payloads, levers, seesaws, falling platforms, branches and three
///   for each pulley (both platforms and the hidden rocker).
/// * **L013** mechanism fields in range: falling platform size > 0
///   and `fallDelay` ≥ 0; branch `length` > 0, `stiffness` > 0,
///   `damping` ≥ 0 and `breakForce` > 0 when present. World 3: pulley
///   platform sizes, `ratio` and `travel` > 0; cog `radius` > 0 and
///   [kMinCogTeeth]..[kMaxCogTeeth] teeth.
/// * **L014** (warning) cog tooth tips faster than [kMaxCogTipSpeed].
///
/// L009 and L010 need solution files and the simulation; pass them as
/// [extraChecks].
final class LevelValidator {
  /// Creates a validator that also runs [extraChecks].
  const LevelValidator({this.extraChecks = const []});

  /// Additional rules, run after the built-in ones.
  final List<LevelCheck> extraChecks;

  /// Returns every issue in [level]; empty when the level is clean.
  List<ValidationIssue> validate(LevelDefinition level) => [
    ..._schemaVersion(level),
    ..._uniqueIds(level),
    ..._references(level),
    ..._bounds(level),
    ..._launcher(level),
    ..._polygons(level),
    ..._maxMoves(level),
    ..._links(level),
    ..._sizes(level),
    ..._bodyCount(level),
    ..._values(level),
    for (final check in extraChecks) ...check(level),
  ];

  Iterable<ValidationIssue> _schemaVersion(LevelDefinition level) sync* {
    if (level.schemaVersion != kLevelSchemaVersion) {
      yield ValidationIssue(
        LevelIssueCode.schemaVersion,
        'schemaVersion ${level.schemaVersion} is not $kLevelSchemaVersion',
      );
    }
  }

  Iterable<ValidationIssue> _uniqueIds(LevelDefinition level) sync* {
    final seen = <String>{};
    final reported = <String>{};
    for (final id in _allIds(level)) {
      if (!seen.add(id) && reported.add(id)) {
        yield ValidationIssue(
          LevelIssueCode.duplicateId,
          'Id "$id" is used more than once',
          entityId: id,
        );
      }
    }
  }

  Iterable<String> _allIds(LevelDefinition level) => [
    for (final e in level.payloads) e.id,
    for (final e in level.anchors) e.id,
    for (final e in level.targets) e.id,
    for (final e in level.solids) e.id,
    for (final e in level.mechanisms) e.id,
    for (final e in level.hazards) e.id,
    for (final e in level.zones) e.id,
    for (final e in level.gears) e.id,
  ];

  Iterable<ValidationIssue> _references(LevelDefinition level) sync* {
    final payloads = {for (final p in level.payloads) p.id: p};
    final targets = {for (final t in level.targets) t.id: t};
    final tags = {for (final p in level.payloads) ...p.tags};

    for (final target in level.targets) {
      for (final entry in target.accepts) {
        final ok = entry.startsWith(kTagPrefix)
            ? tags.contains(entry.substring(kTagPrefix.length))
            : payloads.containsKey(entry);
        if (!ok) {
          yield ValidationIssue(
            LevelIssueCode.badReference,
            'accepts "$entry", which matches no payload',
            entityId: target.id,
          );
        }
      }
    }

    for (final DeliveryDef(:targetId, :payloadId, :tag) in level.deliveries) {
      final target = targets[targetId];
      if (target == null) {
        yield ValidationIssue(
          LevelIssueCode.badReference,
          'Delivery names missing target "$targetId"',
          entityId: targetId,
        );
      }
      switch ((payloadId, tag)) {
        case (null, null) || (String(), String()):
          yield ValidationIssue(
            LevelIssueCode.badReference,
            'Delivery to "$targetId" needs exactly one of payloadId or tag',
            entityId: targetId,
          );
        case (final String id, null):
          final payload = payloads[id];
          if (payload == null) {
            yield ValidationIssue(
              LevelIssueCode.badReference,
              'Delivery names missing payload "$id"',
              entityId: id,
            );
          } else if (target != null && !_accepts(target, payload)) {
            yield ValidationIssue(
              LevelIssueCode.badReference,
              'Target "$targetId" does not accept payload "$id"',
              entityId: targetId,
            );
          }
        case (null, final String tag):
          final tagged = level.payloads.where((p) => p.tags.contains(tag));
          if (tagged.isEmpty) {
            yield ValidationIssue(
              LevelIssueCode.badReference,
              'Delivery names tag "$tag", which no payload has',
              entityId: targetId,
            );
          } else if (target != null &&
              !tagged.any((p) => _accepts(target, p))) {
            yield ValidationIssue(
              LevelIssueCode.badReference,
              'Target "$targetId" accepts no payload tagged "$tag"',
              entityId: targetId,
            );
          }
      }
    }
  }

  bool _accepts(TargetDef target, PayloadDef payload) =>
      target.accepts.contains(payload.id) ||
      payload.tags.any((t) => target.accepts.contains('$kTagPrefix$t'));

  Iterable<ValidationIssue> _bounds(LevelDefinition level) sync* {
    final WorldBounds(:width, :height) = level.world;
    bool inside(Vec2 p) =>
        p.x >= 0 && p.x <= width && p.y >= 0 && p.y <= height;
    for (final (id, what, point) in _points(level)) {
      if (!inside(point)) {
        yield ValidationIssue(
          LevelIssueCode.outOfBounds,
          '$what $point is outside the world ($width × $height m)',
          entityId: id,
        );
      }
    }
  }

  /// Every reference point of every entity, as (id, label, point).
  Iterable<(String?, String, Vec2)> _points(LevelDefinition level) sync* {
    yield (null, 'launcher position', level.launcher.position);
    for (final p in level.payloads) {
      yield (p.id, 'position', p.position);
    }
    for (final a in level.anchors) {
      yield (a.id, 'position', a.position);
      yield* _path(a.id, a.movement);
    }
    for (final t in level.targets) {
      yield (t.id, 'position', t.position);
    }
    for (final solid in level.solids) {
      switch (solid) {
        case BoxSolidDef(:final id, :final position) ||
            CircleSolidDef(:final id, :final position):
          yield (id, 'position', position);
        case PolySolidDef(:final id, :final points) ||
            ChainSolidDef(:final id, :final points):
          for (final p in points) {
            yield (id, 'point', p);
          }
      }
    }
    for (final mechanism in level.mechanisms) {
      switch (mechanism) {
        case LeverDef(:final id, :final position) ||
            GateDef(:final id, :final position) ||
            SpringDef(:final id, :final position) ||
            ButtonDef(:final id, :final position) ||
            ConveyorDef(:final id, :final position) ||
            FallingPlatformDef(:final id, :final position) ||
            CogDef(:final id, :final position) ||
            BranchDef(:final id, :final position):
          yield (id, 'position', position);
        case PlatformDef(:final id, :final position, :final movement):
          yield (id, 'position', position);
          yield* _path(id, movement);
        case PulleyDef(:final id, :final platformA, :final platformB):
          yield (id, 'platformA position', platformA.position);
          yield (id, 'platformB position', platformB.position);
        case SeesawDef(:final id, :final position, :final pivot):
          yield (id, 'position', position);
          yield (id, 'pivot', pivot);
      }
    }
    for (final hazard in level.hazards) {
      switch (hazard) {
        case SpikesDef(:final id, :final position) ||
            FireDef(:final id, :final position):
          yield (id, 'position', position);
        case SawDef(:final id, :final position, :final movement):
          yield (id, 'position', position);
          yield* _path(id, movement);
        case ElectricDef(:final id, :final from, :final to):
          yield (id, 'from', from);
          yield (id, 'to', to);
      }
    }
    for (final zone in level.zones) {
      final (id, position) = switch (zone) {
        WaterZoneDef(:final id, :final position) ||
        WindZoneDef(:final id, :final position) ||
        LowGravityZoneDef(:final id, :final position) => (id, position),
      };
      yield (id, 'position', position);
    }
    for (final g in level.gears) {
      yield (g.id, 'position', g.position);
    }
  }

  Iterable<(String?, String, Vec2)> _path(String id, MovementDef? movement) => [
    for (final p in movement?.path ?? const <Vec2>[]) (id, 'path point', p),
  ];

  Iterable<ValidationIssue> _launcher(LevelDefinition level) sync* {
    final p = level.launcher.position;
    for (final solid in level.solids) {
      final inside = switch (solid) {
        BoxSolidDef(:final position, :final size, :final angle) => _inBox(
          p,
          position,
          size,
          angle,
        ),
        CircleSolidDef(:final position, :final radius) =>
          _distance(p, position) <= radius + _epsilon,
        PolySolidDef(:final points) => _inConvex(p, points),
        ChainSolidDef() => false,
      };
      if (inside) {
        yield ValidationIssue(
          LevelIssueCode.launcherInSolid,
          'Launcher at $p is inside solid "${solid.id}"',
          entityId: solid.id,
        );
      }
    }
  }

  bool _inBox(Vec2 p, Vec2 centre, Vec2 size, double angleDeg) {
    final a = -angleDeg * _degToRad;
    final dx = p.x - centre.x;
    final dy = p.y - centre.y;
    final lx = dx * math.cos(a) - dy * math.sin(a);
    final ly = dx * math.sin(a) + dy * math.cos(a);
    return lx.abs() <= size.x / 2 + _epsilon &&
        ly.abs() <= size.y / 2 + _epsilon;
  }

  /// Whether [p] is inside or on [points], for either winding.
  bool _inConvex(Vec2 p, List<Vec2> points) {
    if (points.length < kMinPolyVertices) return false;
    var positive = false;
    var negative = false;
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      final c = _cross(_sub(b, a), _sub(p, a));
      if (c > _epsilon) positive = true;
      if (c < -_epsilon) negative = true;
    }
    return !(positive && negative);
  }

  Iterable<ValidationIssue> _polygons(LevelDefinition level) sync* {
    for (final solid in level.solids.whereType<PolySolidDef>()) {
      final problem = _polygonProblem(solid.points);
      if (problem != null) {
        yield ValidationIssue(
          LevelIssueCode.badPolygon,
          problem,
          entityId: solid.id,
        );
      }
    }
  }

  String? _polygonProblem(List<Vec2> points) {
    final n = points.length;
    if (n < kMinPolyVertices || n > kMaxPolyVertices) {
      return 'Polygon has $n vertices; '
          'needs $kMinPolyVertices..$kMaxPolyVertices';
    }
    var area = 0.0;
    var turning = 0.0;
    for (var i = 0; i < n; i++) {
      final a = points[i];
      final b = points[(i + 1) % n];
      final c = points[(i + 2) % n];
      area += a.x * b.y - b.x * a.y;
      final ab = _sub(b, a);
      final bc = _sub(c, b);
      final cross = _cross(ab, bc);
      if (cross.abs() <= _epsilon) {
        return 'Polygon has a straight or repeated vertex at $b';
      }
      turning += math.atan2(cross, ab.x * bc.x + ab.y * bc.y);
    }
    final convex = _allTurnsSameSign(points);
    // A simple convex polygon turns exactly once (±2π) in total.
    if (!convex || (turning.abs() - 2 * math.pi).abs() > _angleEpsilon) {
      return 'Polygon is not convex';
    }
    if (area <= 0) {
      return 'Polygon is counter-clockwise; list vertices clockwise '
          '(y down)';
    }
    return null;
  }

  bool _allTurnsSameSign(List<Vec2> points) {
    final n = points.length;
    var positive = 0;
    for (var i = 0; i < n; i++) {
      final a = points[i];
      final b = points[(i + 1) % n];
      final c = points[(i + 2) % n];
      if (_cross(_sub(b, a), _sub(c, b)) > 0) positive++;
    }
    return positive == 0 || positive == n;
  }

  Iterable<ValidationIssue> _maxMoves(LevelDefinition level) sync* {
    if (level.stars.maxMoves < 1) {
      yield ValidationIssue(
        LevelIssueCode.maxMoves,
        'stars.maxMoves is ${level.stars.maxMoves}; it must be at least 1',
      );
    }
  }

  Iterable<ValidationIssue> _links(LevelDefinition level) sync* {
    final mechanisms = {for (final m in level.mechanisms) m.id};
    for (final mechanism in level.mechanisms) {
      final links = switch (mechanism) {
        LeverDef(:final links) || ButtonDef(:final links) => links,
        _ => const <LinkDef>[],
      };
      for (final link in links) {
        if (!mechanisms.contains(link.targetId)) {
          yield ValidationIssue(
            LevelIssueCode.badLink,
            'Link targets missing mechanism "${link.targetId}"',
            entityId: mechanism.id,
          );
        }
      }
    }
  }

  Iterable<ValidationIssue> _sizes(LevelDefinition level) sync* {
    for (final (id, what, size) in _dimensions(level)) {
      if (size < kMinBodySize) {
        yield ValidationIssue.warning(
          LevelIssueCode.tooSmall,
          '$what $size m is below $kMinBodySize m',
          entityId: id,
        );
      }
    }
  }

  /// Every body dimension, as (id, label, metres).
  Iterable<(String, String, double)> _dimensions(LevelDefinition level) sync* {
    Iterable<(String, String, double)> box(String id, String what, Vec2 s) => [
      (id, '$what width', s.x),
      (id, '$what height', s.y),
    ];

    for (final p in level.payloads) {
      final spec = kPayloadSpecs[p.kind]!;
      switch (spec.shape) {
        case PayloadShape.circle:
          yield (p.id, 'diameter', spec.radius * 2);
        case PayloadShape.box:
          yield* box(p.id, 'payload', Vec2(spec.width, spec.height));
      }
    }
    for (final t in level.targets) {
      yield* box(t.id, 'target', t.size);
    }
    for (final solid in level.solids) {
      switch (solid) {
        case BoxSolidDef(:final id, :final size):
          yield* box(id, 'box', size);
        case CircleSolidDef(:final id, :final radius):
          yield (id, 'diameter', radius * 2);
        case PolySolidDef() || ChainSolidDef():
          break;
      }
    }
    for (final mechanism in level.mechanisms) {
      switch (mechanism) {
        case LeverDef(:final id, :final handleLength):
          yield (id, 'handleLength', handleLength);
        case GateDef(:final id, :final size) ||
            PlatformDef(:final id, :final size) ||
            SeesawDef(:final id, :final size) ||
            ButtonDef(:final id, :final size) ||
            ConveyorDef(:final id, :final size) ||
            FallingPlatformDef(:final id, :final size):
          yield* box(id, 'mechanism', size);
        case CogDef(:final id, :final radius, :final teeth):
          yield (id, 'diameter', radius * 2);
          if (teeth > 0) {
            yield (id, 'tooth width', _cogToothWidth(radius, teeth));
          }
        case BranchDef(:final id, :final length):
          yield (id, 'length', length);
        case PulleyDef(:final id, :final platformA, :final platformB):
          yield* box(id, 'platformA', platformA.size);
          yield* box(id, 'platformB', platformB.size);
        case SpringDef():
          break;
      }
    }
    for (final hazard in level.hazards) {
      switch (hazard) {
        case SpikesDef(:final id, :final size) ||
            FireDef(:final id, :final size):
          yield* box(id, 'hazard', size);
        case SawDef(:final id, :final radius):
          yield (id, 'diameter', radius * 2);
        case ElectricDef():
          break;
      }
    }
  }

  Iterable<ValidationIssue> _values(LevelDefinition level) sync* {
    ValidationIssue bad(String id, String message) =>
        ValidationIssue(LevelIssueCode.badValue, message, entityId: id);

    for (final mechanism in level.mechanisms) {
      switch (mechanism) {
        case FallingPlatformDef(:final id, :final size, :final fallDelay):
          if (size.x <= 0 || size.y <= 0) {
            yield bad(id, 'size [${size.x}, ${size.y}] must be positive');
          }
          if (fallDelay < 0) {
            yield bad(id, 'fallDelay $fallDelay s must not be negative');
          }
        case BranchDef(
          :final id,
          :final length,
          :final stiffness,
          :final damping,
          :final breakForce,
        ):
          if (length <= 0) yield bad(id, 'length $length m must be positive');
          if (stiffness <= 0) {
            yield bad(id, 'stiffness $stiffness Hz must be positive');
          }
          if (damping < 0) {
            yield bad(id, 'damping $damping must not be negative');
          }
          if (breakForce != null && breakForce <= 0) {
            yield bad(id, 'breakForce $breakForce N must be positive');
          }
        case PulleyDef(
          :final id,
          :final platformA,
          :final platformB,
          :final ratio,
          :final travel,
        ):
          for (final (name, size) in [
            ('platformA', platformA.size),
            ('platformB', platformB.size),
          ]) {
            if (size.x <= 0 || size.y <= 0) {
              yield bad(
                id,
                '$name size [${size.x}, ${size.y}] must be positive',
              );
            }
          }
          if (ratio <= 0) yield bad(id, 'ratio $ratio must be positive');
          if (travel <= 0) yield bad(id, 'travel $travel m must be positive');
        case CogDef(:final id, :final radius, :final teeth, :final speed):
          if (radius <= 0) yield bad(id, 'radius $radius m must be positive');
          if (teeth < kMinCogTeeth || teeth > kMaxCogTeeth) {
            yield bad(id, 'teeth $teeth must be $kMinCogTeeth..$kMaxCogTeeth');
          }
          final tipSpeed = speed.abs() * _degToRad * radius;
          if (tipSpeed > kMaxCogTipSpeed) {
            yield ValidationIssue.warning(
              LevelIssueCode.tooFast,
              'Tooth tips move at ${tipSpeed.toStringAsFixed(1)} m/s; above '
              '$kMaxCogTipSpeed m/s they can knock payloads through walls',
              entityId: id,
            );
          }
        case _:
          break;
      }
    }
  }

  /// The width of a cog tooth at its tip, in metres.
  double _cogToothWidth(double radius, int teeth) =>
      2 * radius * math.sin(2 * math.pi / teeth * kCogToothTipHalfAngle);

  Iterable<ValidationIssue> _bodyCount(LevelDefinition level) sync* {
    var count = level.payloads.length;
    for (final mechanism in level.mechanisms) {
      count += switch (mechanism) {
        // Both platforms and the hidden rocker (ADR-0021).
        PulleyDef() => 3,
        LeverDef() || SeesawDef() || FallingPlatformDef() || BranchDef() => 1,
        _ => 0,
      };
    }
    if (count > kMaxDynamicBodies) {
      yield ValidationIssue.warning(
        LevelIssueCode.tooManyBodies,
        '$count dynamic bodies; more than $kMaxDynamicBodies may run slowly',
      );
    }
  }
}

Vec2 _sub(Vec2 a, Vec2 b) => Vec2(a.x - b.x, a.y - b.y);

double _cross(Vec2 a, Vec2 b) => a.x * b.y - a.y * b.x;

double _distance(Vec2 a, Vec2 b) =>
    math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));
