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
