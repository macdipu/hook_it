/// Level-object tuning constants for the level factory and world rules
/// (docs/04-physics-spec.md §2–8, docs/05-level-format-spec.md §3).
///
/// All lengths are metres, masses kg, forces N, impulses N·s, angles
/// radians. Starting values, tuned in the sandbox. Changing any value needs
/// a replay-test run (`flutter test test/replay`).
library;

// Solid materials (docs/05 §3.5): friction and restitution.

/// Friction of `wood` solids.
const double kWoodFriction = 0.6;

/// Restitution of `wood` solids.
const double kWoodRestitution = 0.1;

/// Friction of `metal` solids.
const double kMetalFriction = 0.4;

/// Restitution of `metal` solids.
const double kMetalRestitution = 0.05;

/// Friction of `stone` solids.
const double kStoneFriction = 0.7;

/// Restitution of `stone` solids.
const double kStoneRestitution = 0;

/// Friction of `rubber` solids.
const double kRubberFriction = 0.9;

/// Restitution of `rubber` solids.
///
/// Box2D v3 mixes restitution by max, so every payload bounces at least this
/// much on rubber: rubber solids are the bouncy surfaces (docs/04 §5.1).
const double kRubberRestitution = 0.7;

/// Friction of `ice` solids.
const double kIceFriction = 0.03;

/// Restitution of `ice` solids.
const double kIceRestitution = 0.02;

// Mechanisms.

/// Density of moving mechanism parts (lever arms, seesaw planks, pulley
/// platforms).
const double kMechanismDensity = 1;

/// Friction of mechanism surfaces (gates, platforms, planks, springs).
const double kMechanismFriction = 0.6;

/// Thickness of a lever arm.
const double kLeverArmThickness = 0.14;

/// Radius of the hookable handle at the tip of a lever arm.
const double kLeverHandleRadius = 0.2;

/// Friction torque that keeps an untouched lever where it is (N·m).
const double kLeverHoldTorque = 2;

/// A lever fires its links once it is this close to its trigger angle.
const double kLeverTriggerTolerance = 0.05;

/// A gate counts as arrived when it is closer than this to its goal.
const double kGateArrivalEpsilon = 1e-4;

/// Width of a spring pad.
const double kSpringPadWidth = 1;

/// Height of a spring pad.
const double kSpringPadHeight = 0.25;

// Collectibles.

/// Radius of a gear's sensor.
const double kGearRadius = 0.3;

// Water (docs/04 §8, docs/03 §2.7).

/// Buoyancy, as a multiple of weight, of payloads that float (wood).
const double kBuoyancyFloating = 1.6;

/// Buoyancy, as a multiple of weight, of metallic payloads (iron).
const double kBuoyancyMetallic = 0.3;

/// Buoyancy, as a multiple of weight, of every other payload.
const double kBuoyancyDefault = 0.8;

// World 2 mechanisms (docs/04 §8.2, ADR-0020).

/// Density of a branch limb (kg/m²). With [kBranchThickness] a 2 m limb
/// weighs 3.2 kg, so a 1 kg payload bends a 2 Hz branch by about 7°.
const double kBranchDensity = 10;

/// Thickness of a branch limb.
const double kBranchThickness = 0.16;

/// Radius of the hookable (ray-cast-only) tip of a branch.
const double kBranchTipRadius = 0.2;

/// Friction of a branch limb.
const double kBranchFriction = 0.7;

// World 3 mechanisms (docs/04 §8.3, ADR-0021).

/// Density of a pulley platform (kg/m²): a 1.6 × 0.25 m platform weighs
/// 0.6 kg. Platforms ignore gravity, so this is inertia, not load.
const double kPulleyPlatformDensity = 1.5;

/// Friction force on a pulley's rails (N, measured at platform A). It keeps
/// an unloaded or balanced pulley still; any larger difference between the
/// two sides moves it.
const double kPulleyHoldForce = 0.5;

/// Speed limit of the faster pulley platform (m/s).
const double kPulleyMaxSpeed = 1.5;

/// Force of the brake that holds a pulley at [kPulleyMaxSpeed] (N).
const double kPulleyBrakeForce = 500;

/// Length of the hidden rocker arm of platform A, as a multiple of the
/// pulley's travel. 2 keeps the rocker within ±30° over the whole travel.
const double kPulleyArmPerTravel = 2;

/// Inertia of the hidden rocker, as the mass (kg) it adds at platform A.
const double kPulleyRockerMass = 2;

/// Depth of a cog's teeth, as a fraction of its radius.
const double kCogToothDepth = 0.25;

/// Half the angle a cog tooth spans at its tip, as a fraction of the pitch.
const double kCogToothTipHalfAngle = 0.15;

/// Half the angle a cog tooth spans at its root, as a fraction of the pitch.
const double kCogToothRootHalfAngle = 0.28;

/// How far above its highest platform position a pulley's placeholder rope
/// turns over (m); drawing only.
const double kPulleyPlaceholderRopeGap = 0.6;
