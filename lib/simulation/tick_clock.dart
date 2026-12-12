import 'package:hook_it/core/constants/physics_constants.dart';

/// Turns variable frame times into a whole number of fixed ticks (ADR-0004).
class TickClock {
  /// The next tick to run. Starts at 0 for every attempt.
  int tick = 0;

  double _accumulator = 0;

  /// Adds [frameDt] seconds and returns how many fixed steps to run now.
  ///
  /// A frame longer than [kMaxFrameDt] is capped, and at most
  /// [kMaxStepsPerFrame] steps run; any backlog past that is dropped.
  int advance(double frameDt) {
    _accumulator += frameDt.clamp(0, kMaxFrameDt);
    var steps = 0;
    while (_accumulator >= kFixedDt && steps < kMaxStepsPerFrame) {
      _accumulator -= kFixedDt;
      steps++;
    }
    if (steps == kMaxStepsPerFrame) _accumulator = 0;
    return steps;
  }

  /// Fraction of a tick left over, for render interpolation (0 to < 1).
  double get alpha => _accumulator / kFixedDt;

  /// Restarts at tick 0 with an empty accumulator.
  void reset() {
    tick = 0;
    _accumulator = 0;
  }
}
