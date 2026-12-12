/// Pure helpers for drawing bodies from the fixed-tick simulation.
/// Visual only: nothing here is read by physics.
library;

import 'dart:math' as math;

/// The index of the pre-rendered rotation frame closest to [angleRad].
///
/// Frame `i` of [frameCount] shows the body turned `i × 2π / frameCount`
/// clockwise on screen, which is the physics angle convention (y down), so
/// `i = round(angle / step) mod frameCount`. Negative and multi-turn
/// angles wrap. Returns 0 when [frameCount] is not positive or the angle
/// is not finite.
int rotationFrameIndex(double angleRad, int frameCount) {
  if (frameCount <= 0 || !angleRad.isFinite) return 0;
  final step = 2 * math.pi / frameCount;
  return (angleRad / step).round() % frameCount;
}

/// The angle (radians) shown by rotation frame [index] of [frameCount].
double rotationFrameAngle(int index, int frameCount) =>
    frameCount <= 0 ? 0 : index * 2 * math.pi / frameCount;

/// The signed shortest turn from [from] to [to], in (-π, π].
double shortestAngleDelta(double from, double to) {
  const turn = 2 * math.pi;
  var d = (to - from) % turn;
  if (d > math.pi) d -= turn;
  return d;
}

/// How far between two snapshots to draw, from 0 (at [prevTick]) to 1
/// (at [currTick]).
///
/// The renderer shows the state one tick behind the simulation, blended by
/// the tick clock's [alpha]: the time drawn is `clockTick - 1 + alpha`
/// ticks, where `clockTick` is the next tick to run (the state after
/// `clockTick` steps). The result is clamped to 0..1; equal snapshot ticks
/// give 1.
double snapshotBlend({
  required int prevTick,
  required int currTick,
  required int clockTick,
  required double alpha,
}) {
  if (currTick <= prevTick) return 1;
  final t = (clockTick - 1 + alpha - prevTick) / (currTick - prevTick);
  return t.clamp(0.0, 1.0);
}
