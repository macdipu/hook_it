import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/render_layers.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/game/components/mechanisms/button_component.dart';
import 'package:hook_it/game/components/mechanisms/cog_component.dart';
import 'package:hook_it/game/components/mechanisms/conveyor_component.dart';
import 'package:hook_it/game/components/mechanisms/falling_platform_component.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/components/mechanisms/movement_path.dart';
import 'package:hook_it/game/components/mechanisms/platform_component.dart';
import 'package:hook_it/game/components/mechanisms/pulley_component.dart';
import 'package:hook_it/game/components/mechanisms/seesaw_component.dart';
import 'package:hook_it/game/components/mechanisms/spring_component.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/components/targets/target_component.dart';
import 'package:hook_it/game/components/zones/zone_component.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/win_status.dart';

/// Builds a level's bodies and components from its definition
/// (docs/03-low-level-design.md §2.3, §2.11).
///
/// Lives in `lib/game/` rather than `lib/levels/` because it needs Flame
/// and Forge2D, which `lib/levels/` must not import (`tool/check_imports`).
class LevelFactory {
  /// Creates a factory.
  const LevelFactory();

  /// Creates every entity of [def] in [world] and returns them by id.
  ///
  /// Bodies are created **synchronously, in level-file order** (launcher,
  /// payloads, anchors, targets, solids, mechanisms, hazards, zones, gears),
  /// so two builds of the same level are identical and the simulation can
  /// run headless before any component mounts. Degrees in the file become
  /// radians here. The world's gravity is set from the level.
  ///
  /// When [addComponents] is true (the default) the components are also
  /// added to [world] for drawing; they reuse the bodies built here.
  LevelEntities build(
    LevelDefinition def,
    Forge2DWorld world, {
    bool addComponents = true,
  }) {
    final gravity = def.world.gravity;
    world.physicsWorld.gravity = Vector2(gravity.x, gravity.y);

    final launcher = _LevelLauncher(
      id: LevelEntities.launcherId,
      position: def.launcher.position.vector,
      minAngle: degToRad(def.launcher.minAngle),
      maxAngle: degToRad(def.launcher.maxAngle),
      initialAimAngle: degToRad(
        (def.launcher.minAngle + def.launcher.maxAngle) / 2,
      ),
    )..buildIn(world);

    final payloads = {
      for (final p in def.payloads)
        p.id: PayloadComponent(
          id: p.id,
          kind: p.kind,
          position: p.position.vector,
          initialAngle: degToRad(p.angle),
          initialVelocity: p.initialVelocity?.vector,
          tags: p.tags.toSet(),
          isRequired: p.isRequired,
        )..buildIn(world),
    };

    final anchorPaths = <String, MovementPath>{};
    final anchors = <String, AnchorComponent>{};
    for (final a in def.anchors) {
      final path = a.movement == null ? null : MovementPath(a.movement!);
      final anchor = _LevelAnchor(
        id: a.id,
        position: path?.positionAt(0) ?? a.position.vector,
      )..buildIn(world);
      if (path != null) {
        anchor.body.type = BodyType.kinematic;
        anchorPaths[a.id] = path;
      }
      anchors[a.id] = anchor;
    }

    final payloadKinds = {for (final p in def.payloads) p.id: p.kind};
    final targets = {
      for (final t in def.targets)
        t.id: TargetComponent(t, payloadKinds: payloadKinds)..buildIn(world),
    };
    final solids = {
      for (final s in def.solids) s.id: SolidComponent(s)..buildIn(world),
    };
    final mechanisms = {
      for (final m in def.mechanisms) m.id: _mechanism(m)..buildIn(world),
    };
    final hazards = {
      for (final h in def.hazards) h.id: HazardComponent(h)..buildIn(world),
    };
    final zones = {
      for (final z in def.zones) z.id: ZoneComponent(z)..buildIn(world),
    };
    final gears = {
      for (final g in def.gears) g.id: GearComponent(g)..buildIn(world),
    };

    final entities = LevelEntities(
      definition: def,
      launcher: launcher,
      payloads: payloads,
      anchors: anchors,
      anchorPaths: anchorPaths,
      targets: targets,
      solids: solids,
      mechanisms: mechanisms,
      hazards: hazards,
      zones: zones,
      gears: gears,
      deliveries: [
        for (final d in def.deliveries)
          DeliveryRequirement(
            targetId: d.targetId,
            payloadId: d.payloadId,
            tag: d.payloadId == null ? d.tag : null,
          ),
      ],
    );
    if (addComponents) {
      for (final c in entities.components) {
        c.priority = renderLayerOf(c);
      }
      unawaited(world.addAll(entities.components));
    }
    return entities;
  }

  /// The draw layer of a level entity component (visual only).
  static int renderLayerOf(Component c) => switch (c) {
    ZoneComponent() => kLayerZone,
    TargetComponent() => kLayerTarget,
    SolidComponent() => kLayerSolid,
    MechanismComponent() => kLayerMechanism,
    HazardComponent() => kLayerHazard,
    AnchorComponent() => kLayerAnchor,
    GearComponent() => kLayerGear,
    LauncherComponent() => kLayerLauncher,
    PayloadComponent() => kLayerPayload,
    _ => 0,
  };

  static MechanismComponent _mechanism(MechanismDef def) => switch (def) {
    final LeverDef d => LeverComponent(d),
    final GateDef d => GateComponent(d),
    final PlatformDef d => PlatformComponent(d),
    final PulleyDef d => PulleyComponent(d),
    final SeesawDef d => SeesawComponent(d),
    final SpringDef d => SpringComponent(d),
    final ButtonDef d => ButtonComponent(d),
    final ConveyorDef d => ConveyorComponent(d),
    final CogDef d => CogComponent(d),
    final FallingPlatformDef d => FallingPlatformComponent(d),
    final BranchDef d => BranchComponent(d),
  };
}

/// C's launcher, with its body built by the factory.
class _LevelLauncher extends LauncherComponent with PrebuiltBody {
  _LevelLauncher({
    required super.id,
    required super.position,
    super.minAngle,
    super.maxAngle,
    super.initialAimAngle,
  });
}

/// C's anchor, with its body built by the factory.
class _LevelAnchor extends AnchorComponent with PrebuiltBody {
  _LevelAnchor({required super.id, required super.position});
}
