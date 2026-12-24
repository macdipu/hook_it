/// Level entity definitions (docs/05-level-format-spec.md §3).
///
/// Values mirror the JSON exactly: lengths in metres, **angles in degrees**
/// (the factory converts them to radians). Defaults match the spec.
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/levels/model/vec2.dart';

part 'entity_defs.freezed.dart';
part 'entity_defs.g.dart';

/// The level's world rectangle and gravity.
@freezed
abstract class WorldBounds with _$WorldBounds {
  /// Creates world bounds.
  const factory WorldBounds({
    required double width,
    required double height,
    @Default(Vec2(0, 10)) Vec2 gravity,
  }) = _WorldBounds;

  /// Reads world bounds from JSON.
  factory WorldBounds.fromJson(Map<String, dynamic> json) =>
      _$WorldBoundsFromJson(json);
}

/// The fixed launcher (§3.1).
@freezed
abstract class LauncherDef with _$LauncherDef {
  /// Creates a launcher definition.
  const factory LauncherDef({
    required Vec2 position,
    @Default(-180) double minAngle,
    @Default(0) double maxAngle,
    @Default('normal') String hookType,
  }) = _LauncherDef;

  /// Reads a launcher definition from JSON.
  factory LauncherDef.fromJson(Map<String, dynamic> json) =>
      _$LauncherDefFromJson(json);
}

/// How a mover repeats its path.
enum MovementMode { loop, pingpong }

/// A tick-driven path shared by anchors, hazards and platforms (§3.10).
@freezed
abstract class MovementDef with _$MovementDef {
  /// Creates a movement.
  const factory MovementDef({
    required List<Vec2> path,
    required double period,
    @Default(MovementMode.pingpong) MovementMode mode,
    @Default(0) double phase,
  }) = _MovementDef;

  /// Reads a movement from JSON.
  factory MovementDef.fromJson(Map<String, dynamic> json) =>
      _$MovementDefFromJson(json);
}

/// A payload (§3.2).
@freezed
abstract class PayloadDef with _$PayloadDef {
  /// Creates a payload definition.
  const factory PayloadDef({
    required String id,
    required PayloadKind kind,
    required Vec2 position,
    @Default(0) double angle,
    @Default(<String>[]) List<String> tags,
    // Losing a required payload fails the level.
    @JsonKey(name: 'required') @Default(true) bool isRequired,
    Vec2? initialVelocity,
  }) = _PayloadDef;

  /// Reads a payload definition from JSON.
  factory PayloadDef.fromJson(Map<String, dynamic> json) =>
      _$PayloadDefFromJson(json);
}

/// A fixed (or moving) hook point (§3.3).
@freezed
abstract class AnchorDef with _$AnchorDef {
  /// Creates an anchor definition.
  const factory AnchorDef({
    required String id,
    required Vec2 position,
    MovementDef? movement,
  }) = _AnchorDef;

  /// Reads an anchor definition from JSON.
  factory AnchorDef.fromJson(Map<String, dynamic> json) =>
      _$AnchorDefFromJson(json);
}

/// The look and sensor shape of a target.
enum TargetKind { basket, pad, pipe }

/// A receiver payloads are delivered to (§3.4).
@freezed
abstract class TargetDef with _$TargetDef {
  /// Creates a target definition.
  const factory TargetDef({
    required String id,
    required TargetKind kind,
    required Vec2 position,
    required Vec2 size,
    required List<String> accepts,
    @Default(0) double angle,
  }) = _TargetDef;

  /// Reads a target definition from JSON.
  factory TargetDef.fromJson(Map<String, dynamic> json) =>
      _$TargetDefFromJson(json);
}

/// Surface material of a solid; sets friction, restitution and sound.
enum SolidMaterial { wood, metal, stone, rubber, ice }

/// Static level geometry (§3.5), keyed by `type`.
@Freezed(unionKey: 'type')
sealed class SolidDef with _$SolidDef {
  /// A box centred on [position].
  const factory SolidDef.box({
    required String id,
    required Vec2 position,
    required Vec2 size,
    @Default(0) double angle,
    @Default(SolidMaterial.wood) SolidMaterial material,
  }) = BoxSolidDef;

  /// A circle.
  const factory SolidDef.circle({
    required String id,
    required Vec2 position,
    required double radius,
    @Default(SolidMaterial.wood) SolidMaterial material,
  }) = CircleSolidDef;

  /// A convex polygon, ≤ 8 vertices, clockwise (validator L006).
  const factory SolidDef.poly({
    required String id,
    required List<Vec2> points,
    @Default(SolidMaterial.wood) SolidMaterial material,
  }) = PolySolidDef;

  /// An open polyline for ground and terrain.
  const factory SolidDef.chain({
    required String id,
    required List<Vec2> points,
    @Default(SolidMaterial.wood) SolidMaterial material,
  }) = ChainSolidDef;

  /// Reads a solid from JSON.
  factory SolidDef.fromJson(Map<String, dynamic> json) =>
      _$SolidDefFromJson(json);
}

/// What a link does to its target mechanism.
enum LinkAction { open, close, toggle, start, stop }

/// A mechanism-to-mechanism trigger (§3.6 `links[]`).
@freezed
abstract class LinkDef with _$LinkDef {
  /// Creates a link.
  const factory LinkDef({
    required String targetId,
    required LinkAction action,
  }) = _LinkDef;

  /// Reads a link from JSON.
  factory LinkDef.fromJson(Map<String, dynamic> json) =>
      _$LinkDefFromJson(json);
}

/// One side of a pulley.
@freezed
abstract class PulleyPlatformDef with _$PulleyPlatformDef {
  /// Creates a pulley platform.
  const factory PulleyPlatformDef({
    required Vec2 position,
    required Vec2 size,
  }) = _PulleyPlatformDef;

  /// Reads a pulley platform from JSON.
  factory PulleyPlatformDef.fromJson(Map<String, dynamic> json) =>
      _$PulleyPlatformDefFromJson(json);
}

/// Interactive level machinery (§3.6), keyed by `kind`.
@Freezed(unionKey: 'kind')
sealed class MechanismDef with _$MechanismDef {
  /// A lever; hook its handle and reel to flip it.
  const factory MechanismDef.lever({
    required String id,
    required Vec2 position,
    required double handleLength,
    required double restAngle,
    required double triggerAngle,
    @Default(<LinkDef>[]) List<LinkDef> links,
  }) = LeverDef;

  /// A kinematic sliding gate.
  const factory MechanismDef.gate({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required Vec2 openOffset,
    required double speed,
    @Default(false) bool startsOpen,
  }) = GateDef;

  /// A kinematic platform moving along [movement]; [triggered] platforms
  /// wait for a `start` link.
  const factory MechanismDef.platform({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required MovementDef movement,
    @Default(false) bool triggered,
  }) = PlatformDef;

  /// Two platforms joined by a pulley (World 3). They only move vertically:
  /// B moves by −[ratio] times A's displacement, and A moves at most
  /// [travel] metres either way from its start.
  const factory MechanismDef.pulley({
    required String id,
    required PulleyPlatformDef platformA,
    required PulleyPlatformDef platformB,
    @Default(1) double ratio,
    @Default(2.0) double travel,
  }) = PulleyDef;

  /// A plank on a pivot.
  const factory MechanismDef.seesaw({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required Vec2 pivot,
  }) = SeesawDef;

  /// An impulse pad.
  const factory MechanismDef.spring({
    required String id,
    required Vec2 position,
    required double power,
    @Default(0) double angle,
  }) = SpringDef;

  /// A pressure plate.
  const factory MechanismDef.button({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required double massThreshold,
    @Default(<LinkDef>[]) List<LinkDef> links,
  }) = ButtonDef;

  /// A belt that sets the tangent speed of contacts. `start`, `stop` and
  /// `toggle` links change whether it runs; [running] is how it starts.
  const factory MechanismDef.conveyor({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required double speed,
    @Default(true) bool running,
  }) = ConveyorDef;

  /// A kinematic toothed wheel turning at [speed] degrees per second
  /// (positive = clockwise) that pushes payloads. [radius] reaches to the
  /// tooth tips. `start`, `stop` and `toggle` links change whether it turns;
  /// [running] is how it starts (World 3).
  const factory MechanismDef.cog({
    required String id,
    required Vec2 position,
    required double radius,
    required double speed,
    @Default(8) int teeth,
    @Default(true) bool running,
  }) = CogDef;

  /// A static platform that turns dynamic [fallDelay] seconds after a
  /// payload first touches it, then falls out of the level (World 2).
  const factory MechanismDef.fallingPlatform({
    required String id,
    required Vec2 position,
    required Vec2 size,
    @Default(0) double angle,
    @Default(1.0) double fallDelay,
  }) = FallingPlatformDef;

  /// A springy limb hinged at its root [position], pointing along [angle]
  /// at rest, with a hookable tip the rope hangs from like an anchor. It
  /// snaps when the hinge force exceeds [breakForce] (never when `null`)
  /// (World 2).
  const factory MechanismDef.branch({
    required String id,
    required Vec2 position,
    required double length,
    required double angle,
    @Default(2.0) double stiffness,
    @Default(0.5) double damping,
    double? breakForce,
  }) = BranchDef;

  /// Reads a mechanism from JSON.
  factory MechanismDef.fromJson(Map<String, dynamic> json) =>
      _$MechanismDefFromJson(json);
}

/// Dangers (§3.7), keyed by `kind`.
@Freezed(unionKey: 'kind')
sealed class HazardDef with _$HazardDef {
  /// Spikes; destroy payloads, pop balloons.
  const factory HazardDef.spikes({
    required String id,
    required Vec2 position,
    required Vec2 size,
    @Default(0) double angle,
  }) = SpikesDef;

  /// A saw; destroys payloads and cuts the rope.
  const factory HazardDef.saw({
    required String id,
    required Vec2 position,
    required double radius,
    MovementDef? movement,
  }) = SawDef;

  /// A fire zone; destroys flammables, ignites barrels.
  const factory HazardDef.fire({
    required String id,
    required Vec2 position,
    required Vec2 size,
  }) = FireDef;

  /// An electric barrier from [from] to [to]; cuts the rope. When [period]
  /// is set it is live for [onTicks] of every period.
  const factory HazardDef.electric({
    required String id,
    required Vec2 from,
    required Vec2 to,
    double? period,
    int? onTicks,
  }) = ElectricDef;

  /// Reads a hazard from JSON.
  factory HazardDef.fromJson(Map<String, dynamic> json) =>
      _$HazardDefFromJson(json);
}

/// Force regions (§3.8), keyed by `kind`.
@Freezed(unionKey: 'kind')
sealed class ZoneDef with _$ZoneDef {
  /// Water; wood floats, iron sinks.
  const factory ZoneDef.water({
    required String id,
    required Vec2 position,
    required Vec2 size,
    @Default(2) double drag,
  }) = WaterZoneDef;

  /// Wind pushing at [strength] N/kg towards [direction] degrees.
  const factory ZoneDef.wind({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required double direction,
    required double strength,
  }) = WindZoneDef;

  /// Reduced gravity (post-MVP).
  const factory ZoneDef.lowGravity({
    required String id,
    required Vec2 position,
    required Vec2 size,
    required double gravityScale,
  }) = LowGravityZoneDef;

  /// Reads a zone from JSON.
  factory ZoneDef.fromJson(Map<String, dynamic> json) =>
      _$ZoneDefFromJson(json);
}

/// An optional collectible (§3.9).
@freezed
abstract class GearDef with _$GearDef {
  /// Creates a gear definition.
  const factory GearDef({required String id, required Vec2 position}) =
      _GearDef;

  /// Reads a gear definition from JSON.
  factory GearDef.fromJson(Map<String, dynamic> json) =>
      _$GearDefFromJson(json);
}

/// One required delivery (§3.11): a payload by id or by tag, in a target.
@freezed
abstract class DeliveryDef with _$DeliveryDef {
  /// Creates a delivery definition.
  const factory DeliveryDef({
    required String targetId,
    String? payloadId,
    String? tag,
  }) = _DeliveryDef;

  /// Reads a delivery definition from JSON.
  factory DeliveryDef.fromJson(Map<String, dynamic> json) =>
      _$DeliveryDefFromJson(json);
}

/// Star rules (§3.12); the gear star is implicit.
@freezed
abstract class StarRules with _$StarRules {
  /// Creates star rules.
  const factory StarRules({required int maxMoves}) = _StarRules;

  /// Reads star rules from JSON.
  factory StarRules.fromJson(Map<String, dynamic> json) =>
      _$StarRulesFromJson(json);
}

/// One tutorial prompt (§3.13); [text] is a localisation key.
@freezed
abstract class TutorialStepDef with _$TutorialStepDef {
  /// Creates a tutorial step.
  const factory TutorialStepDef({
    required String id,
    required String text,
    required String until,
    String? highlight,
    Map<String, dynamic>? showWhen,
  }) = _TutorialStepDef;

  /// Reads a tutorial step from JSON.
  factory TutorialStepDef.fromJson(Map<String, dynamic> json) =>
      _$TutorialStepDefFromJson(json);
}

/// The tutorial of a level (§3.13).
@freezed
abstract class TutorialDef with _$TutorialDef {
  /// Creates a tutorial.
  const factory TutorialDef({required List<TutorialStepDef> steps}) =
      _TutorialDef;

  /// Reads a tutorial from JSON.
  factory TutorialDef.fromJson(Map<String, dynamic> json) =>
      _$TutorialDefFromJson(json);
}
