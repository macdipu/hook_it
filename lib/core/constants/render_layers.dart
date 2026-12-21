/// Draw order of level entities, lowest first (Flame `priority`).
///
/// Visual only: the simulation never reads it, and bodies are created in
/// the level factory's own order, so replays are unaffected.
library;

/// Water and wind zones: drawn first, behind everything.
const int kLayerZone = 0;

/// Targets (baskets, pads, pipes) and their accept markers.
const int kLayerTarget = 10;

/// Static solids.
const int kLayerSolid = 20;

/// Mechanisms (levers, gates, platforms …).
const int kLayerMechanism = 30;

/// Hazards (spikes, saws …): behind solids, so a spike strip never covers
/// the wall or pillar it is mounted on.
const int kLayerHazard = 15;

/// Anchors.
const int kLayerAnchor = 40;

/// Gear collectibles.
const int kLayerGear = 50;

/// The launcher.
const int kLayerLauncher = 60;

/// Payloads: drawn last, so a payload is never hidden by a target or a solid.
const int kLayerPayload = 70;

/// Short effects left in the world (steam puff, gear pop).
const int kLayerEffect = 75;

/// The rope, the hook projectile and the aim line: always on top.
const int kLayerRope = 80;
