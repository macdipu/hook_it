import 'dart:async';
import 'dart:math' as math;

import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';

/// The [HookItGameController] that runs a real [HookItGame]
/// (docs/03-low-level-design.md §4.1, ADR-0014).
///
/// UI intents become commands stamped for the next tick; the game's events
/// are forwarded on [events] in tick order.
///
/// **Hints** use the MVP fallback of docs/03 §5.2: [showHint] loads the
/// level's recorded solution through [levels] and shows the aim line at the
/// angle of the solution's next fire command (the one after the moves made
/// in this attempt, or the last one). No ghost simulation runs, and the
/// player's game is not touched. Without a repository or a solution file,
/// [showHint] does nothing.
///
/// **Presentation**: the game gets the player's visual choices
/// ([GamePresentation]) when it is created and again through
/// [applyPresentation]. They never reach physics.
class GameController implements HookItGameController, GamePresentationTarget {
  /// Creates a controller and its game for [level], drawn with
  /// [presentation].
  GameController(
    this.level, {
    this.levels,
    GamePresentation presentation = const GamePresentation(),
    bool guided = false,
  }) {
    _game = HookItGame(
      level: level,
      onEvent: _forward,
      presentation: presentation,
      guided: guided,
    );
  }

  /// Returns a [HookItGameControllerFactory] whose controllers read hints
  /// from [levels].
  ///
  /// [presentation] is read once per controller, when it is created, so
  /// every level starts with the player's current settings and cosmetics.
  /// [guided] turns on the start gate, tutorial prompts and nudges.
  static HookItGameControllerFactory factory({
    LevelRepository? levels,
    GamePresentation Function()? presentation,
    bool guided = false,
  }) =>
      (level) => GameController(
        level,
        levels: levels,
        presentation: presentation?.call() ?? const GamePresentation(),
        guided: guided,
      );

  @override
  final LevelDefinition level;

  /// Where hint solutions come from; `null` disables hints.
  final LevelRepository? levels;

  late final HookItGame _game;
  final StreamController<GameEvent> _events = StreamController.broadcast();
  Future<Solution?>? _solution;

  @override
  HookItGame get game => _game;

  @override
  Stream<GameEvent> get events => _events.stream;

  void _forward(GameEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  void reel({required bool on}) {
    final tick = _game.tick + 1;
    _game.enqueue(on ? ReelStartCommand(tick) : ReelStopCommand(tick));
  }

  @override
  Future<void> reset() => _game.resetLevel();

  @override
  void pause() => _game.pauseEngine();

  @override
  void resume() => _game.resumeEngine();

  @override
  Future<void> showHint() async {
    final solution = await (_solution ??= _loadSolution());
    if (solution == null || _game.isDestroyed) return;
    final fires = solution.commands.whereType<FireCommand>().toList();
    if (fires.isEmpty) return;
    final next = math.min(
      _game.isBuilt ? _game.rules.moves : 0,
      fires.length - 1,
    );
    _game.showAimHint(fires[next].angleRad);
  }

  @override
  Future<void> autoplay() async {
    final solution = await (_solution ??= _loadSolution());
    if (solution == null || _game.isDestroyed) return;
    await _game.resetLevel();
    _game.dismissCoach();
    solution.commands.forEach(_game.enqueue);
  }

  Future<Solution?> _loadSolution() async {
    final json = await levels?.loadSolution(level.id);
    if (json == null) return null;
    try {
      return Solution.fromJson(json);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    await _game.destroy();
    await _events.close();
  }

  /// Replaces the game's [GamePresentation]; visual components see it from
  /// the next frame. A different art tier applies from the next level (the
  /// loaded atlas is kept).
  @override
  void applyPresentation(GamePresentation presentation) {
    if (_game.isDestroyed) return;
    _game.presentation = presentation;
  }
}
