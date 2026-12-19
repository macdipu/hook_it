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
