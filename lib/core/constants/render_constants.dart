/// Rendering constants (docs/14-art-pipeline.md, ADR-0005 amendment,
/// ADR-0015). Visual only: nothing here affects the simulation.
library;

import 'dart:ui';

/// Pixels per metre of the `high` art tier (the 128 px/m master renders).
const double kTierHighPxPerMetre = 128;

/// Pixels per metre of the `standard` art tier.
const double kTierStandardPxPerMetre = 96;

/// Pixels per metre of the `low` art tier.
const double kTierLowPxPerMetre = 64;

/// Devices with less physical RAM than this, in megabytes, load at most
/// the `low` tier on auto (docs/14-art-pipeline.md §5: "≤ 3 GB → low").
///
/// The OS reports total RAM a little under the marketed size (a 3 GB phone
/// reports about 2.7–2.9 GB, a 4 GB phone about 3.6–3.8 GB), so 3072 MB
/// catches 3 GB devices and below but not 4 GB ones.
const int kRamLowTierBelowMb = 3072;

/// Devices with less physical RAM than this, in megabytes, load at most
/// the `standard` tier on auto (docs/14-art-pipeline.md §5: `high` needs
/// about 6 GB). A 6 GB phone reports about 5.5–5.8 GB, so 5120 MB keeps
/// 4–5 GB devices on `standard` and lets 6 GB ones reach `high`.
const int kRamStandardTierBelowMb = 5120;

/// How long the app waits for the device RAM query before it treats RAM
/// as unknown (the screen-density rule alone).
const Duration kRamQueryTimeout = Duration(seconds: 2);

/// The atlas format tag the runtime understands (`meta.format`).
const String kAtlasFormat = 'hook_it_atlas/1';

/// The atlas that holds payloads and other shared sprites.
const String kCommonAtlas = 'common';

/// How far below a payload the shadow ray looks for a surface, in metres.
/// Past this the shadow is not drawn.
const double kShadowMaxDrop = 6;

/// Shadow opacity when the payload rests on the surface (drop 0 m); it
/// fades linearly to 0 at [kShadowMaxDrop].
const double kShadowMaxOpacity = 1;

/// Aim line colour when the hook would hit the payload the rope already
/// holds (docs/06-controls-and-ux.md §1).
const Color kAimHeldPayloadColor = Color(0xDDFF4A3D);

/// Transparent border the packer keeps around every trimmed frame, in atlas
/// pixels (`TRIM_BORDER` in `tool/art/pack_atlases.py`). 9-slice drawing
/// insets the source by this much so the silhouette fills the target rect.
const double kAtlasTrimBorderPx = 1;

/// The fixed edges of a 9-slice sprite, in metres of the sprite (they keep
/// their size; the middle repeats or stretches).
typedef SliceInsetsMetres = ({
  double left,
  double top,
  double right,
  double bottom,
});

/// 9-slice border of the 1 m solid material tiles: the bevel, the visible
/// top face and the metal rivets all sit inside it. Thinner solids shrink
/// it to half their size.
const SliceInsetsMetres kSolidTileInsets = (
  left: 0.1,
  top: 0.1,
  right: 0.1,
  bottom: 0.1,
);

/// 9-slice border of the basket target sprite (rim, back wall, corners).
const SliceInsetsMetres kTargetBasketInsets = (
  left: 0.14,
  top: 0.32,
  right: 0.14,
  bottom: 0.14,
);

/// 9-slice border of the landing-pad target sprite.
const SliceInsetsMetres kTargetPadInsets = (
  left: 0.16,
  top: 0.14,
  right: 0.16,
  bottom: 0.1,
);

/// 9-slice border of the pipe target sprite (the elliptical lip on top).
const SliceInsetsMetres kTargetPipeInsets = (
  left: 0.22,
  top: 0.4,
  right: 0.22,
  bottom: 0.16,
);

/// How fast the gear collectible sprite spins, in radians per second.
/// Cosmetic only.
const double kGearSpinRadPerSecond = 1.2;

/// Outline colour drawn round tiled polygon and circle solids, so their
/// edge reads against the background.
const Color kSolidOutlineColor = Color(0x66000000);

/// Width of [kSolidOutlineColor], in metres.
const double kSolidOutlineWidth = 0.04;

/// Drawn thickness of a chain solid's material strip, in metres. The
/// physics segments have no thickness; the strip is centred on them.
const double kChainSolidWidth = 0.14;

// Feedback effects (docs/08-art-and-audio.md §6). All cosmetic: they draw
// at poses read from the game and never touch a body.

/// How far the launcher turret kicks back along its barrel on fire, in
/// metres.
const double kLauncherRecoilDistance = 0.12;

/// How long the launcher recoil lasts, in seconds.
const double kLauncherRecoilSeconds = 0.22;

/// The share of [kLauncherRecoilSeconds] spent kicking back; the rest
/// eases the turret home.
const double kLauncherRecoilKickFraction = 0.2;

/// Distance from the launcher pivot to the muzzle, in metres (where the
/// steam puff starts).
const double kLauncherMuzzleDistance = 0.7;

/// How long a steam puff lasts, in seconds.
const double kSteamPuffSeconds = 0.5;

/// Radius of each steam puff blob when it appears, in metres.
const double kSteamPuffStartRadius = 0.08;

/// Radius of each steam puff blob when it fades out, in metres.
const double kSteamPuffEndRadius = 0.26;

/// How far the puff drifts out along the barrel, in metres.
const double kSteamPuffDrift = 0.3;

/// How far the puff rises while it fades, in metres.
const double kSteamPuffRise = 0.2;

/// Steam colour at full opacity.
const Color kSteamPuffColor = Color(0xB3EEF2F4);

/// Radius of the anchor glow halo, in metres.
const double kAnchorGlowRadius = 0.42;

/// Period of the anchor glow pulse, in seconds.
const double kAnchorGlowPeriodSeconds = 1.1;

/// The dimmest point of the pulse, as a share of full brightness.
const double kAnchorGlowPulseMin = 0.55;

/// How fast the glow fades in and out, per second (exponential rate).
const double kAnchorGlowFadeRate = 8;

/// Anchor glow colour at full brightness (centre of the halo).
const Color kAnchorGlowColor = Color(0xCCFFD27A);

/// How long the gear collect pop lasts, in seconds.
const double kGearPopSeconds = 0.3;

/// Peak scale of the gear sprite during the pop.
const double kGearPopPeakScale = 1.4;

/// The share of [kGearPopSeconds] spent growing to [kGearPopPeakScale].
const double kGearPopGrowFraction = 0.35;

/// Number of sparkles thrown out by a collected gear.
const int kGearSparkleCount = 6;

/// How far the sparkles fly, in metres.
const double kGearSparkleReach = 0.55;

/// Radius of a sparkle when it appears, in metres.
const double kGearSparkleRadius = 0.06;

/// Sparkle colour.
const Color kGearSparkleColor = Color(0xFFFFF1B0);

/// How long an anchor ring spins when a rope is tied to it, in seconds.
const double kAnchorSpinSeconds = 0.45;

/// How far the anchor ring turns when a rope is tied to it, in full turns
/// (clockwise; eased out).
const double kAnchorSpinTurns = 1;

/// Frame-name base of the steam puff clip in the common atlas
/// (`common_fx_steam_puff_00` …; `art/configs/fx_steam_puff.yaml`).
const String kSteamPuffFrameBase = 'common_fx_steam_puff';

/// Frame-name base of the gear sparkle frames in the common atlas
/// (`common_fx_sparkle_00`, `_01`; `art/configs/fx_sparkle.yaml`).
const String kGearSparkleFrameBase = 'common_fx_sparkle';

/// How many times each sparkle sprite changes frame (twinkles) over
/// [kGearPopSeconds].
const int kGearSparkleTwinkleSteps = 4;

// ---------------------------------------------------------------------------
// Mechanism, hazard and zone art (WP AB; tool/art/README.md, docs/08 §3-§4).
// ---------------------------------------------------------------------------

/// Atlas name of the lever's pivot bracket, drawn fixed at the pivot.
const String kLeverBaseFrame = 'common_mechanism_lever_base';

/// Atlas name of the lever arm, 9-sliced from the pivot to the handle tip.
const String kLeverArmFrame = 'common_mechanism_lever_arm';

/// Atlas name of the lever handle knob, drawn at the handle tip.
const String kLeverHandleFrame = 'common_mechanism_lever_handle';

/// 9-slice border of the lever arm sprite: the steel end bands.
const SliceInsetsMetres kLeverArmInsets = (
  left: 0.08,
  top: 0,
  right: 0.08,
  bottom: 0,
);

/// How far the drawn arm reaches past the pivot, in metres, so its end
/// band sits under the bracket's hub.
const double kLeverArmOverhang = 0.08;

/// Atlas name of the sliding gate panel.
const String kGateFrame = 'common_mechanism_gate';

/// 9-slice border of the gate sprite (vertical): the striped end caps.
const SliceInsetsMetres kGateInsets = (
  left: 0,
  top: 0.24,
  right: 0,
  bottom: 0.2,
);

/// Atlas name of the moving platform slab.
const String kPlatformFrame = 'common_mechanism_platform';

/// 9-slice border of the platform sprite: the end caps and the top face.
const SliceInsetsMetres kPlatformInsets = (
  left: 0.12,
  top: 0.16,
  right: 0.12,
  bottom: 0.06,
);

/// Frame-name base of the pressure plate (`_00` up, `_01` pressed).
const String kButtonFrameBase = 'common_mechanism_button';

/// 9-slice border of the pressure plate frames: the housing's ends.
const SliceInsetsMetres kButtonInsets = (
  left: 0.14,
  top: 0,
  right: 0.14,
  bottom: 0,
);

/// Atlas name of the seesaw plank.
const String kSeesawPlankFrame = 'common_mechanism_seesaw_plank';

/// Atlas name of the seesaw fulcrum, its apex at the pivot.
const String kSeesawPivotFrame = 'common_mechanism_seesaw_pivot';

/// 9-slice border of the seesaw plank: the steel end bands and top face.
const SliceInsetsMetres kSeesawPlankInsets = (
  left: 0.12,
  top: 0.1,
  right: 0.12,
  bottom: 0.03,
);

/// Frame-name base of the spring pad clip (`_00` rest … last compressed).
const String kSpringFrameBase = 'common_mechanism_spring';

/// How long the spring pad's bounce plays after it fires, in seconds
/// (compressed, then back to rest).
const double kSpringBounceSeconds = 0.25;

/// Atlas name of the spike strip tile (1 m, seamless along its length).
const String kSpikesFrame = 'common_hazard_spikes';

/// Recolours the steel spikes to hot orange in the factory, where plain
/// steel disappears against the blue-grey haze. Dark parts stay dark.
const ColorFilter kFactorySpikesFilter = ColorFilter.matrix([
  0.48, 0.48, 0.48, 0, 24, //
  0.23, 0.23, 0.23, 0, 0, //
  0.07, 0.07, 0.07, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// Atlas name of the saw blade.
const String kSawFrame = 'common_hazard_saw';

/// Radius of the saw blade as rendered, in metres; the sprite is scaled by
/// `SawDef.radius / kSawArtRadius`.
const double kSawArtRadius = 0.5;

/// Cosmetic spin of a saw blade, in radians per second (clockwise).
const double kSawSpinRadPerSecond = 9;

/// Atlas name of an electric barrier's emitter, drawn at both ends.
const String kElectricNodeFrame = 'common_hazard_electric_node';

/// Colour of a live electric arc's core.
const Color kElectricArcColor = Color(0xFFE6F8FF);

/// Colour of a live electric arc's glow.
const Color kElectricGlowColor = Color(0x667FD8FF);

/// Colour of an electric barrier while it is off.
const Color kElectricOffColor = Color(0x337FD8FF);

/// Core stroke width of an electric arc, in metres.
const double kElectricArcWidth = 0.035;

/// Glow stroke width of an electric arc, in metres.
const double kElectricGlowWidth = 0.14;

/// Distance between the kinks of an electric arc, in metres.
const double kElectricArcStep = 0.25;

/// Largest sideways jitter of an electric arc, in metres.
const double kElectricArcAmplitude = 0.08;

/// How many times a second the electric arc changes shape.
const double kElectricFlickerHz = 15;

/// Bottom (hottest) colour of a fire hazard's glow.
const Color kFireBaseColor = Color(0xCCFF6A1A);

/// Top colour of a fire hazard's glow (fades out).
const Color kFireTipColor = Color(0x00FFD04A);

/// Colour of a fire hazard's flame tongues.
const Color kFireTongueColor = Color(0xAAFFB43A);

/// How many flame tongues a fire hazard draws per metre of width.
const double kFireTonguesPerMetre = 3;

/// Atlas name of the water surface strip (1 m wide, 1 m periodic).
const String kWaterSurfaceFrame = 'common_zone_water_surface';

/// Width of one water surface tile, in metres (the strip's period).
const double kWaterSurfaceTileMetres = 1;

/// How fast the water surface scrolls, in metres per second.
const double kWaterSurfaceScrollSpeed = 0.35;

/// Water colour at the surface.
const Color kWaterTopColor = Color(0x664FA8F0);

/// Water colour at the bottom of the zone.
const Color kWaterDeepColor = Color(0x99205A9E);

/// Colour of the drifting caustic light lines in water.
const Color kWaterCausticColor = Color(0x30E8F6FF);

/// Colour of the code-drawn surface line when the atlas has no strip.
const Color kWaterFoamColor = Color(0xCCE8F6FF);

/// Stroke width of the caustic lines, in metres.
const double kWaterCausticWidth = 0.035;

/// Wavelength of the caustic lines and the fallback surface, in metres.
const double kWaterWaveLength = 1.3;

/// Height of the caustic lines' and fallback surface's waves, in metres.
const double kWaterWaveAmplitude = 0.04;

/// How fast the caustic lines sway, in radians per second.
const double kWaterCausticRadPerSecond = 1.2;

/// Number of caustic lines in a water zone.
const int kWaterCausticLines = 3;

/// Faint fill of a wind zone, under its streaks.
const Color kWindFillColor = Color(0x0AE6F0FF);

/// Colour of a wind streak at its brightest.
const Color kWindStreakColor = Color(0x66F2F7FF);

/// Wind streaks per square metre of zone.
const double kWindStreaksPerSquareMetre = 0.8;

/// The most streaks one wind zone draws.
const int kWindStreakMax = 64;

/// Length of a wind streak, in metres.
const double kWindStreakLength = 0.6;

/// Stroke width of a wind streak, in metres.
const double kWindStreakWidth = 0.03;

/// Streak drift speed per unit of wind strength, in metres per second.
const double kWindStreakSpeedPerStrength = 0.4;

/// Slowest streak drift, in metres per second.
const double kWindStreakMinSpeed = 0.6;

/// Fastest streak drift, in metres per second.
const double kWindStreakMaxSpeed = 4;

// ---------------------------------------------------------------------------
// WP AH: World 2 forest art kit (tool/art/README.md, docs/08 §4, docs/14 §1).
// ---------------------------------------------------------------------------

/// The atlas with the forest kit (World 2), loaded only for forest levels.
const String kForestAtlas = 'w2_forest';

/// Forest tiles that replace the common solid tiles in forest levels, by
/// level material name (`SolidMaterial.name`). Materials not listed keep
/// their `common_solid_tile_<material>` frame.
const Map<String, String> kForestSolidTiles = {
  'wood': 'w2_forest_solid_tile_log',
  'stone': 'w2_forest_solid_tile_earth',
};

/// First frame name of the falling platform clip: `_00` intact, `_01`
/// about to give way.
const String kFallingPlatformFrameBase = 'w2_forest_mechanism_falling_platform';

/// 9-slice border of the falling platform: the rope-lashed ends (one plank
/// and its lashing, 0.25 m) stay fixed, the deck repeats.
const SliceInsetsMetres kFallingPlatformInsets = (
  left: 0.25,
  top: 0,
  right: 0.25,
  bottom: 0,
);

/// The branch limb: 1 m of bark along +x, thick end at the root.
const String kBranchLimbFrame = 'w2_forest_mechanism_branch_limb';

/// The knot drawn over the branch's root (the hinge).
const String kBranchRootFrame = 'w2_forest_mechanism_branch_root';

/// The leafy cluster drawn at the branch's tip.
const String kBranchTipFrame = 'w2_forest_mechanism_branch_tip';

/// Fixed lengths at the limb's root and tip ends, in metres of the sprite;
/// the bark between them stretches to the branch length.
const double kBranchLimbEndInset = 0.1;

/// How many straight pieces a bent limb is drawn with.
const int kBranchArcSegments = 8;

/// Overlap between neighbouring limb pieces, in metres, so no hairline gap
/// shows where two pieces meet on a bend.
const double kBranchSegmentOverlap = 0.01;

/// The game background of World 1 (and of themes without art), as before
/// WP AH.
const Color kWorkshopLetterboxColor = Color(0xFF1E2A2A);

/// Letterbox colour around forest levels (the bottom of the forest sky).
const Color kForestLetterboxColor = Color(0xFF1F3A26);

/// Forest sky, top to bottom: warm haze high up, sunlit green lower down.
const List<Color> kForestSkyColors = [
  Color(0xFFF6E7B0),
  Color(0xFFCFE2A0),
  Color(0xFF6FA36A),
  Color(0xFF2E5A3A),
];

/// Where each [kForestSkyColors] stop sits, from the top (0) to the bottom
/// (1) of the level.
const List<double> kForestSkyStops = [0, 0.3, 0.7, 1];

/// The sun's glow: centre as a fraction of the level size, radius as a
/// fraction of the level width, and colour.
const Offset kForestSunCentre = Offset(0.78, 0.08);

/// Radius of the sun glow as a fraction of the level width.
const double kForestSunRadius = 0.45;

/// Colour at the centre of the sun glow (fades to transparent).
const Color kForestSunColor = Color(0x99FFE9A0);

/// Treetop silhouette layers, far to near: baseline (fraction of the level
/// height), bump height (m), bump width (m), colour and sway amplitude (m).
const List<
  ({double baseline, double height, double width, Color color, double sway})
>
kForestTreelines = [
  (
    baseline: 0.42,
    height: 1.4,
    width: 1.6,
    color: Color(0x5578A86E),
    sway: 0.04,
  ),
  (
    baseline: 0.58,
    height: 1.8,
    width: 2.2,
    color: Color(0x88497F4C),
    sway: 0.06,
  ),
  (
    baseline: 0.78,
    height: 2.2,
    width: 2.8,
    color: Color(0xCC2B5634),
    sway: 0.08,
  ),
];

/// Sway speed of the treetops, radians per second.
const double kForestSwayRadPerSecond = 0.6;

/// Golden light shafts falling from the upper right.
const int kForestLightShafts = 4;

/// Colour of a light shaft at its top (fades to transparent below).
const Color kForestShaftColor = Color(0x30FFE7A0);

/// Lean of the light shafts, metres sideways per metre down (they slope
/// down to the left, away from the sun).
const double kForestShaftLean = -0.35;

/// Width of a light shaft, in metres.
const double kForestShaftWidth = 0.9;

/// Fireflies per square metre of level (capped by [kForestFireflyMax]).
const double kForestFirefliesPerSquareMetre = 0.12;

/// The most fireflies drawn.
const int kForestFireflyMax = 24;

/// Firefly glow radius, in metres.
const double kForestFireflyRadius = 0.09;

/// Firefly colour at full glow.
const Color kForestFireflyColor = Color(0xFFFFF3A0);

/// How far a firefly drifts from its home point, in metres.
const double kForestFireflyDrift = 0.25;

/// Firefly drift and pulse speed, radians per second.
const double kForestFireflyRadPerSecond = 0.9;

/// Draw order of the theme background in the level world: behind every
/// layer of `render_layers.dart`.
const int kThemeBackgroundPriority = -1000;

// ---------------------------------------------------------------------------
// WP AO: World 3 factory art kit (tool/art/README.md, docs/08 §4, docs/14 §5).
// ---------------------------------------------------------------------------

/// The atlas with the factory kit (World 3), loaded only for factory levels.
const String kFactoryAtlas = 'w3_factory';

/// Factory tiles that replace the common solid tiles in factory levels, by
/// level material name (`SolidMaterial.name`). Materials not listed keep
/// their `common_solid_tile_<material>` frame.
const Map<String, String> kFactorySolidTiles = {
  'metal': 'w3_factory_solid_tile_plate',
  'stone': 'w3_factory_solid_tile_brick',
  'wood': 'w3_factory_solid_tile_crate',
};

/// Overlap between the pieces of a scrolled strip (belt, cable), in metres.
const double kScrollStripOverlap = 0.01;

/// Conveyor belt edge: 1 m along x, a cleat every [kConveyorCleatPitch].
const String kConveyorBeltFrame = 'w3_factory_mechanism_conveyor_belt';

/// Conveyor side panel between the two belt runs.
const String kConveyorPanelFrame = 'w3_factory_mechanism_conveyor_frame';

/// Conveyor end roller, face-on, with the belt round its rim.
const String kConveyorRollerFrame = 'w3_factory_mechanism_conveyor_roller';

/// Conveyor direction lamp pointing along +x: `_00` dark, `_01` lit.
const String kConveyorChevronFrameBase =
    'w3_factory_mechanism_conveyor_chevron';

/// Distance between belt cleats as rendered, in metres.
const double kConveyorCleatPitch = 0.25;

/// Width of a belt cleat as rendered, in metres.
const double kConveyorCleatWidth = 0.075;

/// Radius of the roller sprite, in metres.
const double kConveyorRollerArtRadius = 0.2;

/// Thickness of each belt run, as a fraction of the conveyor's height.
const double kConveyorBeltFraction = 0.2;

/// Height of a direction lamp, as a fraction of the conveyor's height.
const double kConveyorChevronFraction = 0.5;

/// Smallest distance between direction lamps, in metres.
const double kConveyorChevronSpacing = 0.4;

/// While the belt runs, one direction lamp in this many is dark; the dark
/// ones step along with the belt.
const int kConveyorChevronChase = 3;

/// Colour of the cleats drawn round the rollers (as the rendered ones).
const Color kConveyorCleatColor = Color(0xFFD9A23C);

/// Cog wheel without teeth, face-on.
const String kCogBodyFrame = 'w3_factory_mechanism_cog_body';

/// Cog hub cap, drawn over the turning body.
const String kCogHubFrame = 'w3_factory_mechanism_cog_hub';

/// One cog tooth pointing up, its pivot on the root circle.
const String kCogToothFrame = 'w3_factory_mechanism_cog_tooth';

/// Radius of the cog body sprite (the root circle), in metres.
const double kCogBodyArtRadius = 0.8;

/// Base width and height of the tooth sprite above the root, in metres.
const double kCogToothArtSize = 0.24;

/// Tip width of the tooth sprite as a fraction of its base width.
const double kCogToothTipFraction = 0.6;

/// Default tooth height as a fraction of the cog's radius.
const double kCogToothHeightFraction = 0.2;

/// Default tooth height limit as a fraction of the tooth pitch, so cogs
/// with many teeth get short ones.
const double kCogToothMaxHeightPerPitch = 0.7;

/// Default tooth base width as a fraction of the pitch on the root circle.
const double kCogToothWidthPerPitch = 0.55;

/// Pulley tray, 9-sliced over a platform.
const String kPulleyPlatformFrame = 'w3_factory_mechanism_pulley_platform';

/// Pulley sheave, face-on.
const String kPulleyWheelFrame = 'w3_factory_mechanism_pulley_wheel';

/// The fixed strap that carries a sheave; its pivot is the axle.
const String kPulleyMountFrame = 'w3_factory_mechanism_pulley_mount';

/// 1 m of steel cable along x, its twist periodic.
const String kPulleyCableFrame = 'w3_factory_mechanism_pulley_cable';

/// 9-slice border of the pulley tray: the brass end lugs.
const SliceInsetsMetres kPulleyPlatformInsets = (
  left: 0.2,
  top: 0,
  right: 0.2,
  bottom: 0,
);

/// Radius of the sheave, in metres.
const double kPulleyWheelRadius = 0.3;

/// Drawn thickness of the cable, in metres.
const double kPulleyCableWidth = 0.06;

/// Height of the sling from a tray to its cable, in metres.
const double kPulleySlingHeight = 0.5;

/// Free cable left above the sling at the top of a tray's travel, in metres.
const double kPulleyWheelClearance = 0.15;

/// Highest place (smallest y, in metres) for the sheaves' axles, so sheaves
/// and mounts stay in view under the top of the level.
const double kPulleyWheelMinY = 0.5;

/// How far in from a tray's ends its sling is tied, in metres.
const double kPulleySlingInset = 0.07;

/// Colour of the cable where it runs over a sheave.
const Color kPulleyCableColor = Color(0xFFA9B4BE);

/// Colour of the ring that joins sling and cable.
const Color kPulleyRingColor = Color(0xFFD9A23C);

/// Outline of the cable arc and the ring.
const Color kPulleyOutlineColor = Color(0xFF23292F);

/// First frame name of the factory barrier emitter facing +x: `_00` live
/// (prongs open round a bright orb), `_01` off (prongs shut, dark orb).
const String kFactoryBarrierFrameBase = 'w3_factory_hazard_barrier_node';

/// Distance from an emitter's pivot to its orb, in metres.
const double kFactoryBarrierOrbOffset = 0.06;

/// Halo round a live factory barrier's arcs, outermost first: stroke width
/// (m) and colour. Strong blues, so the arc reads on the pale haze.
const List<({double width, Color color})> kFactoryBarrierGlow = [
  (width: 0.3, color: Color(0x332B7BFF)),
  (width: 0.15, color: Color(0x882A8CFF)),
];

/// Core stroke width of the main and the second arc, in metres.
const List<double> kFactoryBarrierArcWidths = [0.05, 0.022];

/// Radius of the halo round a live emitter's orb, in metres.
const double kFactoryBarrierHaloRadius = 0.2;

/// Colour of the dots along a barrier that is off.
const Color kFactoryBarrierOffColor = Color(0x8823292F);

/// Radius of the dots along a barrier that is off, in metres.
const double kFactoryBarrierOffDotRadius = 0.025;

/// Distance between the dots along a barrier that is off, in metres.
const double kFactoryBarrierOffDotSpacing = 0.3;

/// Letterbox colour around factory levels (the bottom of the haze).
const Color kFactoryLetterboxColor = Color(0xFF1F2B33);

/// Factory haze, top to bottom: pale steam, steel blue, dark floor.
const List<Color> kFactorySkyColors = [
  Color(0xFFD5DEDF),
  Color(0xFFA9BCC3),
  Color(0xFF627C89),
  Color(0xFF2C3D48),
];

/// Where each [kFactorySkyColors] stop sits, from the top (0) to the bottom
/// (1) of the level.
const List<double> kFactorySkyStops = [0, 0.32, 0.72, 1];

/// Warm furnace glow rising from the floor.
const Color kFactoryFurnaceColor = Color(0x66FF9440);

/// Radius of the furnace glow as a fraction of the level width.
const double kFactoryFurnaceRadius = 0.7;

/// Factory building silhouettes, far to near: roof line (fraction of the
/// level height), width of one shed (m), height of its sawtooth roof (m),
/// chimney height (m) and colour.
const List<
  ({double roof, double shed, double saw, double chimney, Color color})
>
kFactorySkylines = [
  (roof: 0.46, shed: 1.7, saw: 0.7, chimney: 2.6, color: Color(0x5F7F98A4)),
  (roof: 0.66, shed: 2.4, saw: 0.9, chimney: 2.2, color: Color(0x99506B79)),
];

/// Colour of the lit windows in the near sheds.
const Color kFactoryWindowColor = Color(0x59FFC878);

/// Large cogs turning behind the level: centre (fractions of the level
/// size), radius (m), teeth and turning direction. Neighbours mesh.
const List<({Offset centre, double radius, int teeth, int direction})>
kFactoryBackCogs = [
  (centre: Offset(0.06, 0.4), radius: 1.5, teeth: 16, direction: 1),
  (centre: Offset(0.96, 0.24), radius: 1.1, teeth: 12, direction: -1),
  (centre: Offset(0.9, 0.62), radius: 1.7, teeth: 18, direction: 1),
];

/// Colour of the background cogs.
const Color kFactoryBackCogColor = Color(0x384A6372);

/// Rim speed of the background cogs, in metres per second.
const double kFactoryBackCogRimSpeed = 0.12;

/// Colour of the pipes and pistons in front of the sheds.
const Color kFactoryPipeColor = Color(0x8C3D5361);

/// Highlight along pipes and piston rods.
const Color kFactoryPipeLightColor = Color(0x40C3D4DB);

/// Pistons: centre x (fraction of the level width) and phase (radians).
const List<({double x, double phase})> kFactoryPistons = [
  (x: 0.3, phase: 0),
  (x: 0.42, phase: 3.1),
];

/// Stroke of a piston, in metres (top to bottom).
const double kFactoryPistonStroke = 0.6;

/// Piston speed, radians per second.
const double kFactoryPistonRadPerSecond = 1.4;

/// Steam puffs per chimney.
const int kFactorySteamPuffs = 7;

/// How long a steam puff rises before it is gone, in seconds.
const double kFactorySteamSeconds = 9;

/// How far a steam puff rises, in metres.
const double kFactorySteamRise = 4;

/// Radius of a steam puff at the chimney and when it is gone, in metres.
const double kFactorySteamStartRadius = 0.22;

/// See [kFactorySteamStartRadius].
const double kFactorySteamEndRadius = 1.1;

/// Steam colour at its densest.
const Color kFactorySteamColor = Color(0x80F6FAFA);
