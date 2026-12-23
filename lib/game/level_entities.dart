import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/components/mechanisms/movement_path.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/solids/solid_component.dart';
import 'package:hook_it/game/components/targets/target_component.dart';
import 'package:hook_it/game/components/zones/zone_component.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/win_status.dart';

/// Everything `LevelFactory.build` created for one level, by entity id.
///
/// Maps keep level-file order. Positions are metres and angles radians.
class LevelEntities {
  /// Creates the registry; only the factory calls this.
  LevelEntities({
    required this.definition,
    required this.launcher,
    required this.payloads,
    required this.anchors,
    required this.anchorPaths,
    required this.targets,
    required this.solids,
    required this.mechanisms,
    required this.hazards,
    required this.zones,
    required this.gears,
    required this.deliveries,
  });

  /// The id of the launcher entity (level files have one unnamed launcher).
  static const EntityId launcherId = 'launcher';

  /// The level this was built from.
  final LevelDefinition definition;

  /// The launcher; its aim limits are in radians.
  final LauncherComponent launcher;

  /// Payloads by id.
  final Map<EntityId, PayloadComponent> payloads;

  /// Anchors by id.
  final Map<EntityId, AnchorComponent> anchors;

  /// The paths of moving anchors (kinematic bodies), by anchor id.
  final Map<EntityId, MovementPath> anchorPaths;

  /// Targets by id.
  final Map<EntityId, TargetComponent> targets;

  /// Solids by id.
  final Map<EntityId, SolidComponent> solids;

  /// Mechanisms by id.
  final Map<EntityId, MechanismComponent> mechanisms;

  /// Hazards by id.
  final Map<EntityId, HazardComponent> hazards;

  /// Zones by id.
  final Map<EntityId, ZoneComponent> zones;

  /// Gears by id.
  final Map<EntityId, GearComponent> gears;

  /// The deliveries that must all be settled at once to win.
  final List<DeliveryRequirement> deliveries;

  /// The launcher's reference.
  EntityRef get launcherRef => launcher.ref;

  /// The pivot the hook is fired from, in metres.
  Vector2 get launcherPosition => launcher.pivot;

  /// The aim limits in radians (converted from the file's degrees).
  ({double min, double max}) get launcherAngles =>
      (min: launcher.minAngle, max: launcher.maxAngle);

  /// Payload ids in file order.
  List<EntityId> get payloadIds => payloads.keys.toList();

  /// Target ids in file order.
  List<EntityId> get targetIds => targets.keys.toList();

  /// Gear ids in file order.
  List<EntityId> get gearIds => gears.keys.toList();

  /// Payloads whose loss fails the level.
  Set<EntityId> get requiredPayloadIds => {
    for (final p in payloads.values)
      if (p.isRequired) p.id,
  };

  /// Tags of each payload, for tag deliveries.
  Map<EntityId, Set<String>> get payloadTags => {
    for (final p in payloads.values) p.id: p.tags,
  };

  /// Every component, in creation (level-file) order.
  List<Component> get components => [
    launcher,
    ...payloads.values,
    ...anchors.values,
    ...targets.values,
    ...solids.values,
    ...mechanisms.values,
    ...hazards.values,
    ...zones.values,
    ...gears.values,
  ];

  /// The body a rope end [ref] attaches to, or `null` if there is none or
  /// it was destroyed.
  ///
  /// Payloads, anchors, the launcher and lever handles ([EntityKind.handle])
  /// are rope ends. A branch tip is an anchor ref with the branch's id; it
  /// resolves to the branch limb (ADR-0020).
  Body? bodyOf(EntityRef ref) {
    final body = switch (ref.kind) {
      EntityKind.launcher when ref.id == launcher.id => launcher.body,
      EntityKind.payload => payloads[ref.id]?.body,
      EntityKind.anchor =>
        anchors[ref.id]?.body ??
            switch (mechanisms[ref.id]) {
              final BranchComponent branch => branch.body,
              _ => null,
            },
      EntityKind.handle => switch (mechanisms[ref.id]) {
        final LeverComponent lever => lever.body,
        _ => null,
      },
      EntityKind.target => targets[ref.id]?.body,
      EntityKind.hazard => hazards[ref.id]?.body,
      EntityKind.mechanism => mechanisms[ref.id]?.body,
      EntityKind.gear => gears[ref.id]?.body,
      EntityKind.solid => solids[ref.id]?.body,
      EntityKind.zone => zones[ref.id]?.body,
      EntityKind.launcher => null,
    };
    return body != null && body.isValid ? body : null;
  }
}
