import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/vec2.dart';

/// Something a player has to be told about the first time it appears
/// (docs/06-controls-and-ux.md §5).
///
/// The names are saved with the player's progress and are the keys of
/// `mechanicName` and `mechanicHint` in `lib/l10n/app_en.arb`. A level needs
/// no entry anywhere: its mechanics are read off its entities by
/// [mechanicsOf], so new levels introduce things by themselves. A new kind of
/// entity does not compile until it has a mechanic here.
enum Mechanic {
  lever,
  button,
  gate,
  platform,
  seesaw,
  spring,
  fallingPlatform,
  branch,
  conveyor,
  pulley,
  cog,
  movingAnchor,
  spikes,
  saw,
  fire,
  electric,
  water,
  wind,
  lowGravity,
  balloon,
  boomBarrel,
  iceBlock,
  rubber,
  ice,
}

/// A mechanic and where in the level it is.
typedef MechanicSpot = ({Mechanic mechanic, Vec2 at});

/// The mechanics of [level] with a place to point at, each once, the ones the
/// player operates first.
///
/// The launcher, the rope, plain rings, gears and targets are left out: the
/// tutorial and the goal card teach those.
List<MechanicSpot> mechanicsOf(LevelDefinition level) {
  final spots = <Mechanic, Vec2>{};
  void add(Mechanic? mechanic, Vec2 at) {
    if (mechanic != null) spots.putIfAbsent(mechanic, () => at);
  }

  for (final m in level.mechanisms) {
    switch (m) {
      case LeverDef(:final position):
        add(Mechanic.lever, position);
      case ButtonDef(:final position):
        add(Mechanic.button, position);
      case GateDef(:final position):
        add(Mechanic.gate, position);
      case PlatformDef(:final position):
        add(Mechanic.platform, position);
      case SeesawDef(:final position):
        add(Mechanic.seesaw, position);
      case SpringDef(:final position):
        add(Mechanic.spring, position);
      case FallingPlatformDef(:final position):
        add(Mechanic.fallingPlatform, position);
      case BranchDef(:final position):
        add(Mechanic.branch, position);
      case ConveyorDef(:final position):
        add(Mechanic.conveyor, position);
      case PulleyDef(:final platformA):
        add(Mechanic.pulley, platformA.position);
      case CogDef(:final position):
        add(Mechanic.cog, position);
    }
  }
  for (final a in level.anchors) {
    if (a.movement != null) add(Mechanic.movingAnchor, a.position);
  }
  for (final h in level.hazards) {
    switch (h) {
      case SpikesDef(:final position):
        add(Mechanic.spikes, position);
      case SawDef(:final position):
        add(Mechanic.saw, position);
      case FireDef(:final position):
        add(Mechanic.fire, position);
      case ElectricDef(:final from, :final to):
        add(Mechanic.electric, Vec2((from.x + to.x) / 2, (from.y + to.y) / 2));
    }
  }
  for (final z in level.zones) {
    switch (z) {
      case WaterZoneDef(:final position):
        add(Mechanic.water, position);
      case WindZoneDef(:final position):
        add(Mechanic.wind, position);
      case LowGravityZoneDef(:final position):
        add(Mechanic.lowGravity, position);
    }
  }
  for (final p in level.payloads) {
    add(switch (p.kind) {
      PayloadKind.balloon => Mechanic.balloon,
      PayloadKind.boomBarrel => Mechanic.boomBarrel,
      PayloadKind.iceBlock => Mechanic.iceBlock,
      PayloadKind.rubberBall ||
      PayloadKind.ironBall ||
      PayloadKind.woodBox => null,
    }, p.position);
  }
  for (final s in level.solids) {
    if (s is! BoxSolidDef) continue;
    add(switch (s.material) {
      SolidMaterial.rubber => Mechanic.rubber,
      SolidMaterial.ice => Mechanic.ice,
      SolidMaterial.wood || SolidMaterial.metal || SolidMaterial.stone => null,
    }, s.position);
  }
  return [
    for (final MapEntry(:key, :value) in spots.entries)
      (mechanic: key, at: value),
  ];
}

/// The mechanics of [level] a player who knows [seen] has not met yet, at
/// most [limit].
List<MechanicSpot> newMechanics(
  LevelDefinition level,
  Set<String> seen, {
  int limit = 3,
}) =>
    mechanicsOf(level)
        .where((s) => !seen.contains(s.mechanic.name))
        .take(limit)
        .toList();
