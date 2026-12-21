import 'package:hook_it/game/render/game_presentation.dart';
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
///
/// The first hint of the session is free (`kFreeHintsPerLevel`); later ones
/// cost `kHintCoinPrice` coins, or a rewarded ad when the balance is too low
/// (docs/09-economy-and-monetization.md §4).
final class HintPressed extends GameplayEvent {
  /// Creates the event.
  const HintPressed();
}

/// The tester asked the game to play the level's recorded solution
/// (`DEBUG_TOOLS` builds only).
final class AutoplayPressed extends GameplayEvent {
  /// Creates the event.
  const AutoplayPressed();
}

/// The player pressed Pause or Resume.
final class PauseToggled extends GameplayEvent {
  /// Creates the event.
  const PauseToggled();
}

/// The player chose to watch a rewarded ad for a hint they could not pay
/// for (the prompt `GameplayState.hintPrompt` offered one).
final class HintAdRequested extends GameplayEvent {
  /// Creates the event.
  const HintAdRequested();
}

/// The player closed the hint prompt (cancelled, or read the message).
final class HintPromptDismissed extends GameplayEvent {
  /// Creates the event.
  const HintPromptDismissed();
}

/// The player's visual choices changed (settings or cosmetics); the game
/// should draw with [presentation].
final class PresentationChanged extends GameplayEvent {
  /// Creates the event.
  const PresentationChanged(this.presentation);

  /// The new presentation.
  final GamePresentation presentation;
}
