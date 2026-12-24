import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/game/components/mechanisms/button_component.dart';
import 'package:hook_it/game/components/mechanisms/falling_platform_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/mechanisms/spring_component.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/events/visual_event.dart' show MechanismAct;
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/tick_rules.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/contact_log.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:meta/meta.dart';

/// What the level world did in one tick, for the win rules and the UI.
@immutable
final class WorldTickReport {
  /// Creates a report for [tick].
  const WorldTickReport({
    required this.tick,
    this.inTargets = const [],
    this.destroyed = const {},
    this.outOfBounds = const {},
    this.gearsCollected = const [],
    this.exploded = const [],
    this.events = const [],
    this.fallingPlatforms = const [],
    this.brokenBranches = const [],
    this.removedAt = const {},
    this.acts = const [],
  });

  /// The tick this report is about.
  final int tick;

  /// Accepted payloads whose centre is inside a target, in file order.
  final List<PayloadInTarget> inTargets;

  /// Payloads destroyed this tick (hazards, blasts).
  final Set<EntityId> destroyed;

  /// Payloads that left the world this tick (also removed).
  final Set<EntityId> outOfBounds;

  /// Gears collected this tick.
  final List<EntityId> gearsCollected;

  /// Barrels that exploded this tick.
  final List<EntityId> exploded;

  /// This tick's contact events, sorted as `ContactLog.drain` returns them.
  final List<ContactEvent> events;

  /// Falling platforms that started falling this tick, in file order.
  final List<EntityId> fallingPlatforms;

  /// Branches that snapped this tick, in file order. A rope hanging from
  /// one of them is cut by the simulation rules.
  final List<EntityId> brokenBranches;

  /// Where each payload was that was destroyed or left the world this tick;
  /// for effects only.
  final Map<EntityId, Vector2> removedAt;

  /// What the mechanisms did this tick; for effects only.
  final List<(EntityId, MechanismAct)> acts;
}

/// The level-object rules run inside each fixed tick (docs/03 §2.2, §2.9).
///
/// [preStep] drives kinematic movers (moving anchors, saws, platforms),
/// gates, electric barriers and zone forces (water, wind, low gravity).
/// [postStep] copies Box2D's contact and sensor events into [contacts]
/// (ADR-0017), drains them in a deterministic order and processes them:
/// hazards → gears → barrel triggers → springs, buttons and falling-platform
/// touches → blasts → destruction → levers → falling platforms and branch
/// breaks → out-of-bounds → target overlaps. Bodies are only
/// destroyed here, after the step, never while events are recorded.
///
/// It has no commands and no rope logic: compose it with the rope rules
/// (WP F) and feed [lastReport] to the `WinEvaluator`.
class WorldRules implements TickRules {
  /// Creates rules for [entities] built in [world].
  WorldRules(this.entities, this.world, {ContactLog? contacts})
    : contacts = contacts ?? ContactLog();

  /// The level's entities.
  final LevelEntities entities;

  /// The world they live in.
  final Forge2DWorld world;

  /// The contact events of the current tick.
  final ContactLog contacts;

  final Set<EntityId> _lostPayloads = {};
  final Set<EntityId> _collectedGears = {};
  final Map<EntityId, double> _gravityScales = {};
  final Map<EntityId, Vector2> _removedAt = {};
  final List<(EntityId, MechanismAct)> _acts = [];

  /// Payloads destroyed or out of bounds so far.
  Set<EntityId> get lostPayloads => Set.unmodifiable(_lostPayloads);

  /// Gears collected so far.
  Set<EntityId> get collectedGears => Set.unmodifiable(_collectedGears);

  /// The report of the last [postStep].
  WorldTickReport get lastReport => _lastReport;
  WorldTickReport _lastReport = const WorldTickReport(tick: -1);

  /// Whether payload [id] still exists.
  bool isAlive(EntityId id) =>
      !_lostPayloads.contains(id) && entities.payloads.containsKey(id);

  Iterable<PayloadComponent> get _alivePayloads =>
      entities.payloads.values.where((p) => isAlive(p.id));

  @override
  void applyCommands(int tick) {}

  @override
  void preStep(int tick) {
    for (final MapEntry(key: id, value: path) in entities.anchorPaths.entries) {
      final body = entities.anchors[id]!.body;
      body.linearVelocity = path.velocityTowards(body.position, tick + 1);
    }
    for (final mechanism in entities.mechanisms.values) {
      mechanism.preStep(tick);
    }
    for (final hazard in entities.hazards.values) {
      final path = hazard.path;
      if (path != null) {
        hazard.body.linearVelocity = path.velocityTowards(
          hazard.body.position,
          tick + 1,
        );
      }
      if (hazard.def is ElectricDef) hazard.isLive = hazard.isLiveAt(tick);
    }
    _applyZones();
  }

  void _applyZones() {
    final gravity = world.physicsWorld.gravity;
    for (final payload in _alivePayloads) {
      final body = payload.body;
      final mass = body.mass;
      final centre = body.worldCenterOfMass;
      var gravityScale = payload.spec.gravityScale;
      for (final zone in entities.zones.values) {
        switch (zone.def) {
          case WaterZoneDef(:final drag):
            final fraction = zone.overlapFraction(_aabbOf(body));
            if (fraction <= 0) continue;
            final buoyancy = gravity * (-mass * fraction * payload.buoyancy);
            final resistance = body.linearVelocity * (-drag * mass * fraction);
            body.applyForce(buoyancy + resistance);
          case WindZoneDef(:final strength):
            if (!zone.coversPoint(centre)) continue;
            body.applyForce(zone.windDirection * (strength * mass));
          case LowGravityZoneDef(gravityScale: final scale):
            if (zone.coversPoint(centre)) gravityScale *= scale;
        }
      }
      // Box2D stores floats, so compare with what was last set, not read.
      if ((_gravityScales[payload.id] ?? payload.spec.gravityScale) !=
          gravityScale) {
        body.gravityScale = gravityScale;
        _gravityScales[payload.id] = gravityScale;
      }
    }
  }

  static Aabb _aabbOf(Body body) {
    final boxes = [for (final s in body.shapes) s.aabb];
    var lo = boxes.first.lowerBound.clone();
    var hi = boxes.first.upperBound.clone();
    for (final b in boxes.skip(1)) {
      lo = Vector2(
        math.min(lo.x, b.lowerBound.x),
        math.min(lo.y, b.lowerBound.y),
      );
      hi = Vector2(
        math.max(hi.x, b.upperBound.x),
        math.max(hi.y, b.upperBound.y),
      );
    }
    return Aabb(lo, hi);
  }

  @override
  void postStep(int tick) {
    _removedAt.clear();
    _acts.clear();
    _record();
    final events = contacts.drain();
    final destroyed = <EntityId>{};
    final ignite = <EntityId>{};
    final gears = <EntityId>[];

    // 1. Hazards.
    for (final event in events) {
      if (event
          case SensorEntered(
            a: EntityRef(kind: EntityKind.hazard, id: final hazardId),
            b: EntityRef(kind: EntityKind.payload, id: final payloadId),
          )
          when isAlive(payloadId)) {
        final hazard = entities.hazards[hazardId];
        final payload = entities.payloads[payloadId]!;
        if (hazard != null) _hazardHit(hazard, payload, destroyed, ignite);
      }
    }

    // 2. Gears.
    for (final event in events) {
      if (event
          case SensorEntered(
            a: EntityRef(kind: EntityKind.gear, id: final gearId),
            b: EntityRef(kind: EntityKind.payload, id: final payloadId),
          )
          when isAlive(payloadId) &&
              !destroyed.contains(payloadId) &&
              !_collectedGears.contains(gearId)) {
        _collectedGears.add(gearId);
        gears.add(gearId);
      }
    }

    // 3. Barrel triggers: impulse ≈ mass × approach speed.
    for (final event in events) {
      if (event is! ContactHit) continue;
      for (final ref in [event.a, event.b]) {
        if (ref.kind != EntityKind.payload || !isAlive(ref.id)) continue;
        final payload = entities.payloads[ref.id]!;
        if (!payload.spec.explosive) continue;
        if (payload.body.mass * event.approachSpeed >= kBarrelTriggerImpulse) {
          ignite.add(ref.id);
        }
      }
    }

    // 4. Springs and buttons.
    for (final event in events) {
      switch (event) {
        case ContactBegan(:final a, :final b):
          _springContact(a, b, tick) || _springContact(b, a, tick);
          _platformContact(a, b, tick) || _platformContact(b, a, tick);
        case SensorEntered(
          a: EntityRef(kind: EntityKind.mechanism, :final id),
          b: EntityRef(kind: EntityKind.payload, id: final payloadId),
        ):
          if (entities.mechanisms[id] case final ButtonComponent button) {
            button.occupants.add(payloadId);
          }
        case SensorExited(
          a: EntityRef(kind: EntityKind.mechanism, :final id),
          b: EntityRef(kind: EntityKind.payload, id: final payloadId),
        ):
          if (entities.mechanisms[id] case final ButtonComponent button) {
            button.occupants.remove(payloadId);
          }
        case _:
          break;
      }
    }

    // 5. Blasts, then destruction.
    final exploded = [
      for (final id in entities.payloads.keys)
        if (ignite.contains(id) && isAlive(id)) id,
    ];
    for (final id in exploded) {
      _blast(entities.payloads[id]!);
      destroyed.add(id);
    }
    for (final id in entities.payloads.keys) {
      if (destroyed.contains(id)) _removePayload(id);
    }
    for (final id in gears) {
      final gear = entities.gears[id]!;
      world.destroyBody(gear.body);
      gear.removeFromParent();
    }

    // 6. Levers and buttons fire their links.
    for (final mechanism in entities.mechanisms.values) {
      switch (mechanism) {
        case final LeverComponent lever:
          final wasFired = lever.fired;
          lever.takeTriggeredLinks().forEach(_applyLink);
          if (lever.fired && !wasFired) {
            _acts.add((lever.id, MechanismAct.lever));
          }
        case final ButtonComponent button:
          _updateButton(button);
        case _:
          break;
      }
    }

    // 7. Falling platforms fall, overloaded branches snap.
    final falling = <EntityId>[];
    final broken = <EntityId>[];
    for (final mechanism in entities.mechanisms.values) {
      switch (mechanism) {
        case final FallingPlatformComponent platform:
          if (platform.updateFall(tick)) {
            falling.add(platform.id);
            _acts.add((platform.id, MechanismAct.gaveWay));
          }
        case final BranchComponent branch:
          if (branch.checkBreak(tick)) {
            broken.add(branch.id);
            _acts.add((branch.id, MechanismAct.gaveWay));
          }
        case _:
          break;
      }
    }

    // 8. Out of bounds. Falling platforms and broken limbs are removed
    // too, but they are not payloads, so it is not a fail.
    final outOfBounds = <EntityId>{};
    for (final payload in _alivePayloads.toList()) {
      if (_isOutside(payload.body.worldCenterOfMass)) {
        outOfBounds.add(payload.id);
        _removePayload(payload.id);
      }
    }
    for (final mechanism in entities.mechanisms.values) {
      switch (mechanism) {
        case final FallingPlatformComponent p when p.isFalling && !p.isGone:
          if (_isOutside(p.body.worldCenterOfMass)) p.discard();
        case final BranchComponent b when b.isBroken && !b.isGone:
          if (_isOutside(b.body.worldCenterOfMass)) b.discard();
        case _:
          break;
      }
    }

    // 9. Target overlaps.
    final inTargets = <PayloadInTarget>[];
    for (final payload in _alivePayloads) {
      final centre = payload.body.worldCenterOfMass;
      for (final target in entities.targets.values) {
        if (!target.accepts(payload.id, payload.tags)) continue;
        if (!target.containsWorldPoint(centre)) continue;
        inTargets.add(
          PayloadInTarget(
            payloadId: payload.id,
            targetId: target.id,
            speed: payload.body.linearVelocity.length,
          ),
        );
      }
    }

    _lastReport = WorldTickReport(
      tick: tick,
      inTargets: List.unmodifiable(inTargets),
      destroyed: Set.unmodifiable(destroyed),
      outOfBounds: Set.unmodifiable(outOfBounds),
      gearsCollected: List.unmodifiable(gears),
      exploded: List.unmodifiable(exploded),
      events: List.unmodifiable(events),
      fallingPlatforms: List.unmodifiable(falling),
      brokenBranches: List.unmodifiable(broken),
      removedAt: Map.unmodifiable(_removedAt),
      acts: List.unmodifiable(_acts),
    );
  }

  void _hazardHit(
    HazardComponent hazard,
    PayloadComponent payload,
    Set<EntityId> destroyed,
    Set<EntityId> ignite,
  ) {
    switch (hazard.def) {
      case SpikesDef() || SawDef():
        destroyed.add(payload.id);
      case FireDef():
        if (payload.spec.explosive) {
          ignite.add(payload.id);
        } else if (payload.spec.flammable) {
          destroyed.add(payload.id);
        }
      case ElectricDef():
        break;
    }
  }

  bool _springContact(EntityRef spring, EntityRef other, int tick) {
    if (spring.kind != EntityKind.mechanism) return false;
    if (other.kind != EntityKind.payload || !isAlive(other.id)) return false;
    final mechanism = entities.mechanisms[spring.id];
    if (mechanism is! SpringComponent) return false;
    final impulse = mechanism.fire(tick);
    if (impulse != null) {
      entities.payloads[other.id]!.body.applyLinearImpulse(impulse);
      _acts.add((spring.id, MechanismAct.spring));
    }
    return true;
  }

  /// Records the first payload touch of a falling platform.
  bool _platformContact(EntityRef platform, EntityRef other, int tick) {
    if (platform.kind != EntityKind.mechanism) return false;
    if (other.kind != EntityKind.payload || !isAlive(other.id)) return false;
    final mechanism = entities.mechanisms[platform.id];
    if (mechanism is! FallingPlatformComponent) return false;
    mechanism.touch(tick);
    return true;
  }

  /// Whether [c] is outside the world bounds plus [kOutOfBoundsMargin].
  bool _isOutside(Vector2 c) {
    final bounds = entities.definition.world;
    return c.x < -kOutOfBoundsMargin ||
        c.y < -kOutOfBoundsMargin ||
        c.x > bounds.width + kOutOfBoundsMargin ||
        c.y > bounds.height + kOutOfBoundsMargin;
  }

  void _updateButton(ButtonComponent button) {
    button.occupants.removeWhere((id) => !isAlive(id));
    var mass = 0.0;
    for (final id in button.occupants.toList()..sort()) {
      mass += entities.payloads[id]!.body.mass;
    }
    final pressed = mass >= button.def.massThreshold;
    if (pressed == button.pressed) return;
    button.pressed = pressed;
    _acts.add((button.id, MechanismAct.button));
    (pressed ? button.def.links : button.releaseLinks).forEach(_applyLink);
  }

  void _applyLink(LinkDef link) {
    entities.mechanisms[link.targetId]?.applyLink(link.action);
    _acts.add((link.targetId, MechanismAct.machine));
  }

  /// Pushes every dynamic payload and mechanism body within [kBlastRadius]
  /// of [barrel] away with `kBlastImpulse * (1 - d / r)` (docs/03 §2.8).
  void _blast(PayloadComponent barrel) {
    final centre = barrel.body.worldCenterOfMass;
    final reach = Vector2.all(kBlastRadius);
    final shapes = world.physicsWorld.overlapAabb(
      Aabb(centre - reach, centre + reach),
      filter: QueryFilter(
        categoryBits: kQueryCategoryBits,
        maskBits: kCategoryPayload | kCategoryMechanism,
      ),
    );
    final bodies = <Body, String>{};
    for (final shape in shapes) {
      final body = shape.body;
      if (body == barrel.body || body.type != BodyType.dynamic) continue;
      final ref = entityRefOf(shape);
      final key = '${body.userData ?? ref}';
      final known = bodies[body];
      if (known == null || key.compareTo(known) < 0) bodies[body] = key;
    }
    final ordered = bodies.entries.toList()
      ..sort((x, y) => x.value.compareTo(y.value));
    for (final MapEntry(key: body) in ordered) {
      final offset = body.worldCenterOfMass - centre;
      final distance = offset.length;
      if (distance <= 0 || distance >= kBlastRadius) continue;
      final strength = kBlastImpulse * (1 - distance / kBlastRadius);
      body.applyLinearImpulse(offset..scale(strength / distance));
    }
  }

  void _removePayload(EntityId id) {
    if (!_lostPayloads.add(id)) return;
    final payload = entities.payloads[id]!;
    _removedAt[id] = payload.body.worldCenterOfMass.clone();
    world.destroyBody(payload.body);
    payload.removeFromParent();
  }

  /// Copies Box2D's events of the last step into [contacts]. Reads only.
  void _record() {
    final physics = world.physicsWorld;
    final contactEvents = physics.contactEvents;
    for (final e in contactEvents.begin) {
      _pair(e.shapeA, e.shapeB, ContactBegan.new);
    }
    for (final e in contactEvents.end) {
      _pair(e.shapeA, e.shapeB, ContactEnded.new);
    }
    for (final e in contactEvents.hit) {
      _pair(e.shapeA, e.shapeB, (a, b) {
        final (at, normal) = (e.point, e.normal);
        return ContactHit(
          a,
          b,
          e.approachSpeed,
          pointX: at.x,
          pointY: at.y,
          normalX: normal.x,
          normalY: normal.y,
        );
      });
    }
    final sensorEvents = physics.sensorEvents;
    for (final e in sensorEvents.begin) {
      _pair(e.sensor, e.visitor, SensorEntered.new);
    }
    for (final e in sensorEvents.end) {
      _pair(e.sensor, e.visitor, SensorExited.new);
    }
  }

  void _pair(
    Shape a,
    Shape b,
    ContactEvent Function(EntityRef a, EntityRef b) create,
  ) {
    if (!a.isValid || !b.isValid) return;
    final refA = entityRefOf(a);
    final refB = entityRefOf(b);
    if (refA == null || refB == null) return;
    contacts.record(create(refA, refB));
  }
}
