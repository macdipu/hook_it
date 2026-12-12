import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:meta/meta.dart';

/// The outcome of one tick of hook travel.
@immutable
sealed class HookStep {
  const HookStep();
}

/// The hook is still flying; it moved to [position].
final class HookFlying extends HookStep {
  /// Creates the step.
  const HookFlying(this.position, this.travelled);

  /// The hook position after this tick, in metres.
  final Vector2 position;

  /// The total distance flown from the launcher, in metres.
  final double travelled;
}

/// The hook hit something this tick.
final class HookHit extends HookStep {
  /// Creates the step.
  const HookHit(this.hit, this.point, {this.entity, this.body});

  /// What was hit, for the rope rules.
  final HitInfo hit;

  /// Where the hook stops: the centre of mass of a payload, the centre of
  /// an anchor or handle, or the ray point on a solid.
  final Vector2 point;

  /// The entity that was hit, or `null` for an unnamed solid.
  final EntityRef? entity;

  /// The body that was hit; the rope attaches to its origin.
  final Body? body;
}

/// The hook reached [kMaxRopeLength] without a hit.
final class HookMissed extends HookStep {
  /// Creates the step.
  const HookMissed(this.position);

  /// The hook position at maximum range, in metres.
  final Vector2 position;
}

/// The full predicted flight of a hook, for the aim preview.
@immutable
final class HookTrace {
  /// Creates a trace from [origin] that ends with [result].
  const HookTrace(this.origin, this.result);

  /// The launcher pivot the hook starts from.
  final Vector2 origin;

  /// The final step: a [HookHit] or a [HookMissed].
  final HookStep result;

  /// Where the aim line ends.
  Vector2 get end => switch (result) {
    HookHit(:final point) => point,
    HookMissed(:final position) => position,
    HookFlying(:final position) => position,
  };

  /// The anchor, payload or handle the hook will attach to, or `null`.
  EntityRef? get snapTarget => switch (result) {
    HookHit(:final hit, :final entity) when hit.kind != HitKind.solid => entity,
    _ => null,
  };
}

/// Resolves hook travel by sweep ray casts (ADR-0013,
/// docs/03-low-level-design.md §2.4).
///
/// The hook projectile and the aim preview both use this class and step in
/// the same per-tick segments, so the preview shows exactly what the hook
/// will hit in an unchanged world. It only reads the world.
///
/// Within one segment the first of these wins, ordered by distance along
/// the ray and then by entity id (a solid wins a tie, so it blocks):
/// - a shape the centre ray hits (`PAYLOAD | ANCHOR | HANDLE | SOLID |
///   MECHANISM`); solid mechanism parts (closed gates, platforms) block
///   like solids, while mechanism sensors (button plates) and lever arms
///   are skipped;
/// - a payload within [kPayloadAssistRadius] of the ray, found by two rays
///   offset to each side, unless a solid on that ray comes first;
/// - an anchor whose centre is within [kAnchorAssistRadius] of the ray.
///
/// Nothing beyond the first solid on the centre ray counts.
class HookSweep {
  /// Creates a sweep over [world].
  const HookSweep(this.world);

  /// The physics world to query.
  final World world;

  static final QueryFilter _hookFilter = QueryFilter(
    categoryBits: kQueryCategoryBits,
    maskBits: kHookRayMask,
  );

  static final QueryFilter _anchorFilter = QueryFilter(
    categoryBits: kQueryCategoryBits,
    maskBits: kCategoryAnchor,
  );

  /// Advances a hook at [from] flying along the unit vector [direction] by
  /// one tick (`kHookSpeed * kFixedDt`), given it has already flown
  /// [travelled] metres.
  HookStep step(Vector2 from, Vector2 direction, double travelled) {
    final remaining = kMaxRopeLength - travelled;
    final length = math.min(kHookSpeed * kFixedDt, remaining);
    if (length <= 0) return HookMissed(from.clone());
    final hit = _resolveSegment(from, direction, length);
    if (hit != null) return hit;
    final to = from + direction * length;
    final flown = travelled + length;
    if (flown >= kMaxRopeLength) return HookMissed(to);
    return HookFlying(to, flown);
  }

  /// Predicts the whole flight from [origin] at [angleRad] (0 = +x,
  /// positive = clockwise) by repeating [step] until it hits or misses.
  HookTrace trace(Vector2 origin, double angleRad) {
    final direction = directionOf(angleRad);
    var position = origin.clone();
    var travelled = 0.0;
    while (true) {
      final s = step(position, direction, travelled);
      switch (s) {
        case HookFlying():
          position = s.position;
          travelled = s.travelled;
        case HookHit() || HookMissed():
          return HookTrace(origin.clone(), s);
      }
    }
  }

  /// The unit direction of [angleRad] (0 = +x, positive = clockwise).
  static Vector2 directionOf(double angleRad) =>
      Vector2(math.cos(angleRad), math.sin(angleRad));

  HookHit? _resolveSegment(Vector2 from, Vector2 dir, double length) {
    final translation = dir * length;
    final candidates = <_Candidate>[];

    // 1. The centre ray. Hits past the first solid are hidden by it.
    var solidFraction = double.infinity;
    for (final hit in world.castRayAll(
      from,
      translation,
      filter: _hookFilter,
    )) {
      final c = _Candidate.fromShape(hit.shape, hit.fraction, hit.point);
      if (c == null) continue;
      candidates.add(c);
      if (c.kind == HitKind.solid) {
        solidFraction = math.min(solidFraction, hit.fraction);
      }
    }

    // 2. Payload magnet: rays offset by the assist radius on each side.
    final normal = Vector2(-dir.y, dir.x) * kPayloadAssistRadius;
    for (final offset in [normal, -normal]) {
      var blockedAt = double.infinity;
      final hits = world.castRayAll(
        from + offset,
        translation,
        filter: _hookFilter,
      );
      for (final hit in hits) {
        final c = _Candidate.fromShape(hit.shape, hit.fraction, hit.point);
        if (c == null) continue;
        if (c.kind == HitKind.solid) {
          blockedAt = math.min(blockedAt, hit.fraction);
        } else if (c.kind == HitKind.payload && hit.fraction < blockedAt) {
          candidates.add(c);
        }
      }
    }

    // 3. Anchor magnet: closest approach of each nearby anchor centre.
    final to = from + translation;
    final aabb = Aabb(
      Vector2(math.min(from.x, to.x), math.min(from.y, to.y)) -
          Vector2.all(kAnchorAssistRadius),
      Vector2(math.max(from.x, to.x), math.max(from.y, to.y)) +
          Vector2.all(kAnchorAssistRadius),
    );
    for (final shape in world.overlapAabb(aabb, filter: _anchorFilter)) {
      final ref = entityRefOf(shape);
      if (ref?.kind != EntityKind.anchor) continue;
      final centre = shape.body.position;
      final t = ((centre - from).dot(dir) / length).clamp(0.0, 1.0);
      final closest = from + translation * t;
      if (closest.distanceTo(centre) <= kAnchorAssistRadius) {
        final c = _Candidate.fromShape(shape, t, closest);
        if (c != null) candidates.add(c);
      }
    }

    final valid = candidates.where((c) => c.fraction <= solidFraction).toList()
      ..sort();
    if (valid.isEmpty) return null;
    return valid.first.toHit();
  }
}

/// One possible hit within a segment, ordered by fraction then entity id.
final class _Candidate implements Comparable<_Candidate> {
  _Candidate(this.kind, this.entity, this.body, this.fraction, this.rayPoint);

  /// The candidate for [shape], or `null` when the hook ignores it.
  ///
  /// Mechanism sensors (button plates) and mechanism parts on a lever arm
  /// (a body whose `userData` is the handle) do not stop the hook; every
  /// other mechanism part blocks like a solid.
  static _Candidate? fromShape(Shape shape, double fraction, Vector2 point) {
    if (shape.filter.categoryBits & kCategoryMechanism != 0) {
      if (shape.isSensor) return null;
      final owner = shape.body.userData;
      if (owner is EntityRef && owner.kind == EntityKind.handle) return null;
    }
    final ref = entityRefOf(shape);
    final kind = switch (ref?.kind) {
      EntityKind.payload => HitKind.payload,
      EntityKind.anchor => HitKind.anchor,
      EntityKind.handle => HitKind.handle,
      _ => HitKind.solid,
    };
    return _Candidate(kind, ref, shape.body, fraction, point.clone());
  }

  final HitKind kind;
  final EntityRef? entity;
  final Body body;
  final double fraction;
  final Vector2 rayPoint;

  /// Solids sort before named entities at the same fraction, so they block.
  String get _idKey => kind == HitKind.solid ? '' : entity?.id ?? '';

  @override
  int compareTo(_Candidate other) {
    final byFraction = fraction.compareTo(other.fraction);
    if (byFraction != 0) return byFraction;
    final bySolid = (kind == HitKind.solid ? 0 : 1).compareTo(
      other.kind == HitKind.solid ? 0 : 1,
    );
    if (bySolid != 0) return bySolid;
    return _idKey.compareTo(other._idKey);
  }

  HookHit toHit() {
    final point = switch (kind) {
      HitKind.payload => body.worldCenterOfMass,
      HitKind.anchor || HitKind.handle => body.position,
      HitKind.solid => rayPoint,
    };
    return HookHit(
      HitInfo(kind, kind == HitKind.solid ? null : entity?.id),
      point,
      entity: entity,
      body: body,
    );
  }
}
