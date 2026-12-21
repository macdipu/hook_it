import 'package:flame/game.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/game_events.dart';

/// The bridge between the Flutter app and one running level
/// (docs/03-low-level-design.md §4.1, ADR-0014).
///
/// `GameplayBloc` owns one controller for the life of the gameplay route.
/// UI intents become tick-stamped commands inside the game; the game reports
/// back only through [events]. Implemented in WP F; WP E fakes it in tests.
abstract interface class HookItGameController {
  /// The level being played.
  LevelDefinition get level;

  /// The game to mount in a `GameWidget`.
  Game get game;

  /// Events from the game, in tick order.
  Stream<GameEvent> get events;

  /// Starts ([on] `true`) or stops reeling, from the next tick.
  void reel({required bool on});

  /// Rebuilds the level from its definition and restarts at tick 0.
  Future<void> reset();

  /// Pauses the simulation; no ticks run until [resume].
  void pause();

  /// Resumes the simulation.
  void resume();

  /// Shows the next step of the recorded solution as an aim hint.
  Future<void> showHint();

  /// Restarts the level and plays its recorded solution at the solution's
  /// own ticks (debug tool, `DEBUG_TOOLS` builds only). Does nothing
  /// without a solution.
  Future<void> autoplay();

  /// Stops the game, closes [events] and frees the native physics world.
  Future<void> dispose();
}

/// Creates a controller for [level]; injected into `GameplayBloc` so tests
/// can pass a fake.
typedef HookItGameControllerFactory = HookItGameController Function(
  LevelDefinition level,
);
