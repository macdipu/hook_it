import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

part 'level_definition.freezed.dart';
part 'level_definition.g.dart';

/// The level schema version this build reads (docs/05 §5).
const int kLevelSchemaVersion = 1;

/// A whole level file (docs/05-level-format-spec.md §2).
///
/// Entities are listed in file order; the factory creates them in that
/// order, which keeps the simulation deterministic.
@freezed
abstract class LevelDefinition with _$LevelDefinition {
  /// Creates a level definition.
  const factory LevelDefinition({
    required int schemaVersion,
    required String id,
    required String worldId,
    required int index,
    required String name,
    required WorldBounds world,
    required LauncherDef launcher,
    required StarRules stars,
    @Default(<PayloadDef>[]) List<PayloadDef> payloads,
    @Default(<AnchorDef>[]) List<AnchorDef> anchors,
    @Default(<TargetDef>[]) List<TargetDef> targets,
    @Default(<SolidDef>[]) List<SolidDef> solids,
    @Default(<MechanismDef>[]) List<MechanismDef> mechanisms,
    @Default(<HazardDef>[]) List<HazardDef> hazards,
    @Default(<ZoneDef>[]) List<ZoneDef> zones,
    @Default(<GearDef>[]) List<GearDef> gears,
    @Default(<DeliveryDef>[]) List<DeliveryDef> deliveries,
    TutorialDef? tutorial,
  }) = _LevelDefinition;

  /// Reads a level from JSON that is already at [kLevelSchemaVersion].
  ///
  /// Use `LevelParser` for files that may need migrating.
  factory LevelDefinition.fromJson(Map<String, dynamic> json) =>
      _$LevelDefinitionFromJson(json);
}
