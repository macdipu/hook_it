/// Strength and timing of sounds, vibration, shake, hit-stop and squash
/// (docs/08-art-and-audio.md §6, ADR-0023). Metres, kilograms and seconds.
///
/// Cosmetic only: physics never reads them, so no replay depends on them.
library;

/// Impacts slower than this (m/s) are silent.
const double kImpactMinSpeed = 1.2;

/// The speed (m/s) at which an impact is as loud as it gets.
const double kImpactFullSpeed = 9;

/// The volume of the softest audible impact.
const double kImpactMinVolume = 0.12;

/// Ticks between two impact sounds of one payload (about 80 ms).
const int kImpactRestTicks = 5;

/// Impulses (kg·m/s) up to this do not shake the picture.
const double kShakeMinImpulse = 7;

/// The impulse that shakes with [kImpactShake].
const double kShakeFullImpulse = 40;

/// The largest shake of an impact (m).
const double kImpactShake = 0.12;

/// The shake of an explosion (m).
const double kBlastShake = 0.28;

/// The shake when a payload is lost (m).
const double kLostShake = 0.07;

/// How fast a shake dies down, per second.
const double kShakeDecay = 7;

/// How fast the picture swings while shaking (radians per second).
const double kShakeSpeed = 62;

/// The impulse from which an impact freezes the picture for a moment.
const double kHitStopMinImpulse = 14;

/// How long a hard impact freezes the picture (s): three frames.
const double kImpactHitStop = 0.05;

/// How long an explosion freezes the picture (s): four frames.
const double kBlastHitStop = 0.067;

/// Seconds between two freezes, so a rolling pile never stutters.
const double kHitStopRest = 0.6;

/// How fast a squashed payload settles, per second.
const double kSquashDecay = 9;

/// How fast a squashed payload wobbles (radians per second).
const double kSquashSpeed = 34;

/// How much of the squash goes sideways.
const double kSquashBulge = 0.6;

/// Impacts slower than this raise no dust (m/s).
const double kDustMinSpeed = 3.5;

/// How long the level stays on screen after a win, to see the delivery.
const Duration kWinCelebration = Duration(milliseconds: 1100);
