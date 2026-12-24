/// Timing and sizes of the coach: start gate, tutorial prompts and nudges
/// (docs/06-controls-and-ux.md §5). Visual only; no tick depends on them.
library;

/// Seconds without input before a stuck player is told about Reset and Hint.
const double kStuckAfterMoveSeconds = 7;

/// The same, when no shot has been fired yet.
const double kStuckBeforeMoveSeconds = 14;

/// Slower than this (m/s) counts as hanging still.
const double kCoachStillSpeed = 1.2;

/// Seconds of one loop of the demonstrating hand.
const double kCoachHandSeconds = 1.7;

/// Size of the demonstrating hand (m).
const double kCoachHandSize = 1.25;

/// Radius of the ring round a highlighted entity (m).
const double kCoachRingRadius = 0.85;

/// Size of the arrow over the goal (m).
const double kGoalArrowSize = 0.55;
