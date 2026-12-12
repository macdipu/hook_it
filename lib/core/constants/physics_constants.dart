/// Physics tuning constants (docs/04-physics-spec.md §1–2).
///
/// All lengths are metres. Changing any value here needs a replay-test run
/// (`flutter test test/replay`).
library;

/// Fixed simulation ticks per second (ADR-0004).
const int kTicksPerSecond = 60;

/// Fixed physics step in seconds. Physics never steps with frame `dt`.
const double kFixedDt = 1 / kTicksPerSecond;

/// Spiral-of-death guard: most fixed steps run in one frame.
const int kMaxStepsPerFrame = 5;

/// Largest frame `dt` (seconds) fed into the tick accumulator.
const double kMaxFrameDt = 0.25;

/// Box2D v3 solver sub-steps per tick (replaces velocity/position iterations;
/// ADR-0017).
const int kSubStepCount = 4;

/// Gravity in m/s², +y is down.
const double kGravity = 10;

/// Payloads with a radius below this (m) use continuous collision.
const double kBulletRadiusThreshold = 0.4;

/// Design viewport in metres (9:16 portrait, ADR-0005).
const double kDesignWorldWidth = 10;
const double kDesignWorldHeight = 17.78;

/// Bodies smaller than this (m) are unstable in Box2D (validator L011).
const double kMinBodySize = 0.1;
