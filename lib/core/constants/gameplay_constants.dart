/// Gameplay tuning constants (docs/04-physics-spec.md §6–8,
/// docs/06-controls-and-ux.md §1).
///
/// All lengths are metres, speeds m/s, impulses N·s. Changing any value here
/// needs a replay-test run (`flutter test test/replay`).
library;

import 'package:hook_it/core/constants/physics_constants.dart';

// Hook and rope.
const double kHookSpeed = 30;
const double kMaxRopeLength = 12;
const double kMinRopeLength = 0.8;
const double kReelSpeed = 4;
const double kMaxReelableMass = 3;

/// The largest force (N) the reel motor pulls a payload heavier than
/// [kMaxReelableMass] with: the weight of a [kMaxReelableMass] payload, so
/// heavy payloads are dragged but never lifted.
const double kMaxReelForce = kMaxReelableMass * kGravity;

/// How fast (1/s) a fully reeled-in rope brakes the payload's motion round
/// its launcher or anchor: the tangential velocity relative to that end
/// decays as `exp(-kReeledInDamping × t)`. Without it, reeling a swinging
/// payload in keeps its angular momentum, and it orbits the launcher.
const double kReeledInDamping = 8;

/// A rope at [kMinRopeLength] brakes the payload only while taut: the ends
/// are at least `kMinRopeLength - kReeledInTautSlack` metres apart.
const double kReeledInTautSlack = 0.05;
const double kAnchorAssistRadius = 0.45;
const double kPayloadAssistRadius = 0.25;
const int kRopeVisualSegments = 14;

/// Aim angles are quantised to this step (radians) before recording.
const double kAngleQuantum = 0.001;

// Win and fail.
const int kSettleTicks = 30;
const double kSettleSpeed = 0.5;
const double kOutOfBoundsMargin = 2;
const double kAutoResetDelay = 1;
const double kStuckHintSeconds = 8;

// Interactions.
const double kBarrelTriggerImpulse = 6;
const double kBlastRadius = 3;
const double kBlastImpulse = 18;
const int kSpringCooldownTicks = 10;

// Input (UI only, logical pixels and milliseconds; never used by physics).
const double kTapMaxMovePx = 12;
const int kTapMaxDurationMs = 250;
const double kAimCancelRadius = 1;

// Rope visuals (cosmetic only; never touch bodies).

/// Constraint passes per frame of the visual Verlet rope.
const int kRopeVisualIterations = 3;

/// Velocity kept per frame by the visual rope points (1 = no damping).
const double kRopeVisualDamping = 0.98;

/// The visual rope is drawn straight when the ends are within this many
/// metres of the maximum length.
const double kRopeVisualTautSlack = 0.02;

// Integration and replay (WP F).

/// Ticks a headless replay runs before giving up (60 s of play).
const int kReplayMaxTicks = 3600;

/// Seconds the hint aim line stays on screen.
const double kHintDisplaySeconds = 3;

/// Solution fuzzing (docs/07-level-design-guide.md §3): the largest angle
/// jitter in units of [kAngleQuantum] (±0.03 rad).
const int kFuzzAngleSteps = 30;

/// Solution fuzzing: the largest tick jitter of each command (±6 ticks).
const int kFuzzTickJitter = 6;

/// Solution fuzzing: the success rate a level should reach.
const double kFuzzTargetRate = 0.8;
