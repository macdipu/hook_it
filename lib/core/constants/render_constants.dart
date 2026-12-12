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
