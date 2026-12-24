/// Sizes and speeds of the 3D level scene (ADR-0022). Metres and seconds;
/// visual only, physics never reads them.
library;

/// Depth of the front face of level geometry. The play plane is z = 0, so
/// the face sits close to it and edges line up with the colliders.
const double kSceneSolidFront = 0.22;

/// Depth of the back of level geometry.
const double kSceneSolidBack = -1.15;

/// Depth of the backdrop picture.
const double kSceneBackdropDepth = -1.6;

/// Depth of the plane shadows fall on, just in front of the backdrop.
const double kSceneShadowPlane = -1.55;

/// Size of the backdrop picture; it covers a 9:20 screen with the eye at
/// its farthest sideways.
const double kSceneBackdropWidth = 15;

/// See [kSceneBackdropWidth].
const double kSceneBackdropHeight = 30;

/// Width of the bevel round level geometry.
const double kSceneBevel = 0.05;

/// The resting eye, relative to the middle of the level.
const double kSceneEyeHeight = 3.2;

/// Distance of the eye from the play plane.
const double kSceneEyeDistance = 17;

/// How far the eye leans sideways towards the aim.
const double kSceneEyeLean = 1.6;

/// How far the eye drifts by itself.
const double kSceneEyeDrift = 0.45;

/// How fast the eye follows, per second.
const double kSceneEyeFollow = 2.2;

/// Rope thickness (radius).
const double kSceneRopeRadius = 0.05;

/// Turns of a collectible gear, radians per second.
const double kSceneGearSpin = 2.4;

/// How much brighter a hook or launcher skin is than its paint, because the
/// paint multiplies grey steel.
const double kSceneSkinLift = 1.7;
