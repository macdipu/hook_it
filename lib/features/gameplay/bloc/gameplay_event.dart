import 'package:hook_it/simulation/game_events.dart';
import 'package:meta/meta.dart';

/// Something that happened in the gameplay session
/// (docs/03-low-level-design.md §4.1).
@immutable
sealed class GameplayEvent {
  const GameplayEvent();
}

/// The gameplay route opened for [levelId].
final class GameplayStarted extends GameplayEvent {
  /// Creates the event.
  const GameplayStarted(this.levelId);

  /// The level to play.
  final String levelId;
}

/// The game reported [event].
final class GameEventReceived extends GameplayEvent {
  /// Creates the event.
  const GameEventReceived(this.event);

  /// The event from the game.
  final GameEvent event;
}

/// The player pressed the Reel button.
final class ReelPressed extends GameplayEvent {
  /// Creates the event.
  const ReelPressed();
}

/// The player let go of the Reel button.
final class ReelReleased extends GameplayEvent {
  /// Creates the event.
  const ReelReleased();
}

/// The player pressed Reset (or Retry).
final class ResetPressed extends GameplayEvent {
  /// Creates the event.
  const ResetPressed();
}

/// The player asked for a hint.
final class HintPressed extends GameplayEvent {
  /// Creates the event.
  const HintPressed();
}

/// The player pressed Pause or Resume.
final class PauseToggled extends GameplayEvent {
  /// Creates the event.
  const PauseToggled();
}
