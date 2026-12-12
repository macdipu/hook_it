import 'package:hook_it/game/tick_rules.dart';

/// Runs several [TickRules] in a fixed order inside each tick.
///
/// [applyCommands] and [preStep] run in list order; [postStep] runs in
/// list order too, so put the rules that destroy bodies (the world rules)
/// before the rules that react to it (the rope rules). A debug stand-in for
/// WP F's `SimulationRules`.
class CompositeRules implements TickRules {
  /// Creates rules that run [rules] in order.
  const CompositeRules(this.rules);

  /// The rules, in run order.
  final List<TickRules> rules;

  @override
  void applyCommands(int tick) {
    for (final r in rules) {
      r.applyCommands(tick);
    }
  }

  @override
  void preStep(int tick) {
    for (final r in rules) {
      r.preStep(tick);
    }
  }

  @override
  void postStep(int tick) {
    for (final r in rules) {
      r.postStep(tick);
    }
  }
}
