import 'package:flame/components.dart';

/// A short cosmetic effect drawn in world space (metres) that removes
/// itself after [duration] seconds.
///
/// Visual only: subclasses draw at [progress] and never touch a body.
/// Frame time drives it, not physics ticks, which is fine for visuals
/// (AGENTS.md rule 1 covers physics only).
abstract class TimedEffect extends PositionComponent {
  /// Creates an effect at [position] (metres) lasting [duration] seconds.
  TimedEffect({required this.duration, super.position, super.angle})
    : assert(duration > 0, 'duration must be positive');

  /// How long the effect lasts, in seconds.
  final double duration;

  double _elapsed = 0;

  /// Seconds since the effect started.
  double get elapsed => _elapsed;

  /// Normalised time: 0 at the start, 1 at the end.
  double get progress => (_elapsed / duration).clamp(0.0, 1.0);

  /// Whether the effect has run its course (it is removed then).
  bool get finished => _elapsed >= duration;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (finished && !isRemoving) removeFromParent();
  }
}
