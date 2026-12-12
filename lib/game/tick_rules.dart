/// The gameplay rules that `LevelWorld` runs inside each fixed tick
/// (docs/03-low-level-design.md §2.2). Implementations must be deterministic:
/// no frame `dt`, no randomness, no wall-clock time.
abstract interface class TickRules {
  /// Applies the commands queued for [tick] (fire, release, reel).
  void applyCommands(int tick);

  /// Before the physics step: hook travel, reeling, scripted movers.
  void preStep(int tick);

  /// After the physics step: read contact events into the contact log, then
  /// hazards, gears, barrels, target overlaps and win evaluation.
  void postStep(int tick);
}

/// Rules that do nothing; used by the physics sandbox.
class NoTickRules implements TickRules {
  const NoTickRules();

  @override
  void applyCommands(int tick) {}

  @override
  void preStep(int tick) {}

  @override
  void postStep(int tick) {}
}
