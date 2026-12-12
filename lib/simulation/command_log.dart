/// The command log and the solution file format (ADR-0007,
/// docs/03-low-level-design.md §1.3, docs/05-level-format-spec.md §6).
library;

import 'package:hook_it/simulation/commands.dart';
import 'package:meta/meta.dart';

/// The solution file schema version this code reads and writes.
const int kSolutionSchemaVersion = 1;

/// The state-changing commands of one attempt, in tick order.
///
/// [AimCommand]s are cosmetic and never recorded. Commands must be recorded
/// in non-decreasing tick order, which is how the game produces them.
final class CommandLog {
  /// Creates a log holding [commands] (aim commands are skipped).
  ///
  /// Throws an [ArgumentError] if [commands] are not in tick order.
  CommandLog([Iterable<GameCommand> commands = const []]) {
    commands.forEach(record);
  }

  /// Creates a log from the `commands` array of a solution file.
  ///
  /// Each entry is `{"t": int, "type": "fire"|"release"|"reelStart"|
  /// "reelStop", "angle": num}`; `angle` is required for `fire` only and is
  /// re-quantised with [quantiseAngle], so a hand-edited `-1.134` replays
  /// exactly like the angle the game recorded.
  ///
  /// Throws a [FormatException] if [json] is malformed or out of tick order.
  factory CommandLog.fromJson(Object? json) {
    if (json is! List<Object?>) {
      throw FormatException('Expected a list of commands', json);
    }
    final log = CommandLog();
    for (final entry in json) {
      final command = _commandFromJson(entry);
      if (command.tick < log._lastTick) {
        throw FormatException('Commands are not in tick order', entry);
      }
      log.record(command);
    }
    return log;
  }

  final List<GameCommand> _commands = [];

  int get _lastTick => _commands.isEmpty ? 0 : _commands.last.tick;

  /// The recorded commands, in tick order.
  List<GameCommand> get commands => List.unmodifiable(_commands);

  /// The number of moves: one per [FireCommand] (ADR-0011).
  int get moveCount => _commands.whereType<FireCommand>().length;

  /// Appends [command]; aim commands are ignored.
  ///
  /// Throws an [ArgumentError] if [command] is stamped before the last
  /// recorded command.
  void record(GameCommand command) {
    if (command is AimCommand) return;
    if (command.tick < _lastTick) {
      throw ArgumentError.value(
        command,
        'command',
        'Recorded after tick $_lastTick',
      );
    }
    _commands.add(command);
  }

  /// The commands stamped with [tick], in recording order.
  List<GameCommand> forTick(int tick) =>
      List.unmodifiable(_commands.where((command) => command.tick == tick));

  /// Removes every recorded command.
  void clear() => _commands.clear();

  /// The `commands` array of a solution file.
  List<Map<String, Object?>> toJson() => [
    for (final command in _commands) _commandToJson(command),
  ];

  static Map<String, Object?> _commandToJson(GameCommand command) =>
      switch (command) {
        FireCommand(:final tick, :final angleRad) => {
          't': tick,
          'type': 'fire',
          'angle': angleRad,
        },
        ReleaseCommand(:final tick) => {'t': tick, 'type': 'release'},
        ReelStartCommand(:final tick) => {'t': tick, 'type': 'reelStart'},
        ReelStopCommand(:final tick) => {'t': tick, 'type': 'reelStop'},
        AimCommand() => throw StateError('Aim commands are never recorded'),
      };

  static GameCommand _commandFromJson(Object? json) => switch (json) {
    {'t': final int t, 'type': 'fire', 'angle': final num angle} when t >= 0 =>
      FireCommand(t, quantiseAngle(angle.toDouble())),
    {'t': final int t, 'type': 'release'} when t >= 0 => ReleaseCommand(t),
    {'t': final int t, 'type': 'reelStart'} when t >= 0 => ReelStartCommand(t),
    {'t': final int t, 'type': 'reelStop'} when t >= 0 => ReelStopCommand(t),
    _ => throw FormatException('Malformed command', json),
  };
}

/// The outcome a solution must reach when replayed.
enum SolutionResult {
  /// The level is won.
  won,

  /// The attempt fails (for negative tests).
  failed,
}

/// What replaying a solution must produce (the `expect` object).
@immutable
final class SolutionExpectation {
  /// Creates an expectation of [result] by [maxTick] using [moves] moves.
  const SolutionExpectation({
    required this.result,
    required this.maxTick,
    required this.moves,
  });

  /// Reads the `expect` object of a solution file.
  ///
  /// Throws a [FormatException] if [json] is malformed.
  factory SolutionExpectation.fromJson(Object? json) => switch (json) {
    {
      'result': final String result,
      'maxTick': final int maxTick,
      'moves': final int moves,
    }
        when maxTick >= 0 && moves >= 0 =>
      SolutionExpectation(
        result: SolutionResult.values.firstWhere(
          (value) => value.name == result,
          orElse: () => throw FormatException('Unknown result', result),
        ),
        maxTick: maxTick,
        moves: moves,
      ),
    _ => throw FormatException('Malformed expect', json),
  };

  /// The required outcome.
  final SolutionResult result;

  /// The last tick by which [result] must be reached.
  final int maxTick;

  /// The moves the solution uses.
  final int moves;

  /// The `expect` object of a solution file.
  Map<String, Object?> toJson() => {
    'result': result.name,
    'maxTick': maxTick,
    'moves': moves,
  };

  @override
  bool operator ==(Object other) =>
      other is SolutionExpectation &&
      other.result == result &&
      other.maxTick == maxTick &&
      other.moves == moves;

  @override
  int get hashCode => Object.hash(result, maxTick, moves);
}

/// A recorded solution file:
/// `assets/solutions/<worldId>/<levelId>.solution.json`.
@immutable
final class Solution {
  /// Creates a solution for [levelId] replaying [commands].
  Solution({
    required this.levelId,
    required this.recordedWith,
    required this.expectation,
    required Iterable<GameCommand> commands,
  }) : commands = List.unmodifiable(CommandLog(commands).commands);

  /// Creates a solution from the commands in [log].
  factory Solution.fromLog(
    CommandLog log, {
    required String levelId,
    required String recordedWith,
    required SolutionExpectation expectation,
  }) => Solution(
    levelId: levelId,
    recordedWith: recordedWith,
    expectation: expectation,
    commands: log.commands,
  );

  /// Reads a decoded solution file.
  ///
  /// Throws a [FormatException] if [json] is malformed or its
  /// `schemaVersion` is not [kSolutionSchemaVersion].
  factory Solution.fromJson(Object? json) => switch (json) {
    {
      'schemaVersion': kSolutionSchemaVersion,
      'levelId': final String levelId,
      'recordedWith': final String recordedWith,
      'expect': final Object? expect,
      'commands': final Object? commands,
    } =>
      Solution(
        levelId: levelId,
        recordedWith: recordedWith,
        expectation: SolutionExpectation.fromJson(expect),
        commands: CommandLog.fromJson(commands).commands,
      ),
    {'schemaVersion': final Object? version}
        when version != kSolutionSchemaVersion =>
      throw FormatException('Unsupported schemaVersion', version),
    _ => throw FormatException('Malformed solution', json),
  };

  /// The level this solution solves.
  final String levelId;

  /// The app version that recorded it.
  final String recordedWith;

  /// What replaying it must produce.
  final SolutionExpectation expectation;

  /// The commands to replay, in tick order.
  final List<GameCommand> commands;

  /// Returns a fresh [CommandLog] holding [commands].
  CommandLog toLog() => CommandLog(commands);

  /// The decoded solution file.
  Map<String, Object?> toJson() => {
    'schemaVersion': kSolutionSchemaVersion,
    'levelId': levelId,
    'recordedWith': recordedWith,
    'expect': expectation.toJson(),
    'commands': CommandLog(commands).toJson(),
  };
}
