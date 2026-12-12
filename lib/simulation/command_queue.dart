/// The queue that delivers tick-stamped commands to the simulation
/// (ADR-0007).
library;

import 'dart:collection';

import 'package:hook_it/simulation/commands.dart';

/// Holds player and replay commands until the tick they are stamped with.
///
/// Live play and replays both feed this queue; `LevelWorld` calls [drain]
/// once at the start of every fixed tick. Commands for the same tick come
/// out in the order they were enqueued.
///
/// Commands for a tick that has already been drained are rejected:
/// [enqueue] returns `false` and the command is dropped. If [drain] skips
/// ticks, commands left over for the skipped ticks are dropped too. Both
/// cases add to [droppedCount], so callers and tests can notice them.
final class CommandQueue {
  final SplayTreeMap<int, List<GameCommand>> _byTick = SplayTreeMap();

  int _lastDrainedTick = -1;
  int _droppedCount = 0;

  /// The last tick passed to [drain], or -1 before the first drain.
  int get lastDrainedTick => _lastDrainedTick;

  /// The number of commands dropped because their tick had already passed.
  int get droppedCount => _droppedCount;

  /// The number of commands waiting.
  int get length =>
      _byTick.values.fold(0, (sum, commands) => sum + commands.length);

  /// Whether no commands are waiting.
  bool get isEmpty => _byTick.isEmpty;

  /// Queues [command] for its tick.
  ///
  /// Returns `false`, and drops the command, if its tick is not after
  /// [lastDrainedTick].
  bool enqueue(GameCommand command) {
    if (command.tick <= _lastDrainedTick) {
      _droppedCount++;
      return false;
    }
    _byTick.putIfAbsent(command.tick, () => []).add(command);
    return true;
  }

  /// Removes and returns the commands stamped with [tick], in insertion
  /// order.
  ///
  /// Commands for earlier ticks that are still waiting are dropped.
  List<GameCommand> drain(int tick) {
    while (_byTick.isNotEmpty && _byTick.firstKey()! < tick) {
      _droppedCount += _byTick.remove(_byTick.firstKey())!.length;
    }
    if (tick > _lastDrainedTick) _lastDrainedTick = tick;
    return List.unmodifiable(_byTick.remove(tick) ?? const <GameCommand>[]);
  }

  /// Removes every waiting command and forgets the last drained tick, for a
  /// new attempt.
  void clear() {
    _byTick.clear();
    _lastDrainedTick = -1;
    _droppedCount = 0;
  }
}
