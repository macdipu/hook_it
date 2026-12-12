import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/commands.dart';

final _commands = <GameCommand>[
  FireCommand(30, quantiseAngle(-1.13449)),
  const ReelStartCommand(110),
  const ReelStopCommand(150),
  FireCommand(170, quantiseAngle(-0.785398)),
  const ReleaseCommand(260),
];

const _docExample = '''
{
  "schemaVersion": 1,
  "levelId": "w1_007",
  "recordedWith": "0.3.0+12",
  "expect": { "result": "won", "maxTick": 900, "moves": 3 },
  "commands": [
    { "t": 30,  "type": "fire",      "angle": -1.134 },
    { "t": 110, "type": "reelStart" },
    { "t": 150, "type": "reelStop" },
    { "t": 170, "type": "fire",      "angle": -0.785 },
    { "t": 260, "type": "release" }
  ]
}''';

Map<String, Object?> _validJson() =>
    jsonDecode(_docExample) as Map<String, Object?>;

void main() {
  group('CommandLog', () {
    test('records commands and skips aim', () {
      final log = CommandLog()
        ..record(const FireCommand(1, 0.5))
        ..record(const AimCommand(1, 0.7))
        ..record(const ReleaseCommand(1))
        ..record(const ReelStartCommand(3));
      expect(log.commands, const [
        FireCommand(1, 0.5),
        ReleaseCommand(1),
        ReelStartCommand(3),
      ]);
    });

    test('forTick returns that tick in recording order', () {
      final log = CommandLog(_commands)..record(const ReleaseCommand(260));
      expect(log.forTick(260), const [
        ReleaseCommand(260),
        ReleaseCommand(260),
      ]);
      expect(log.forTick(110), const [ReelStartCommand(110)]);
      expect(log.forTick(5), isEmpty);
    });

    test('moveCount counts fire commands', () {
      expect(CommandLog().moveCount, 0);
      expect(CommandLog(_commands).moveCount, 2);
    });

    test('commands are unmodifiable', () {
      final log = CommandLog(_commands);
      expect(
        () => log.commands.add(const ReleaseCommand(1)),
        throwsUnsupportedError,
      );
    });

    test('rejects commands out of tick order', () {
      final log = CommandLog()..record(const ReleaseCommand(5));
      expect(() => log.record(const ReleaseCommand(4)), throwsArgumentError);
    });

    test('clear removes everything', () {
      final log = CommandLog(_commands)..clear();
      expect(log.commands, isEmpty);
      log.record(const ReleaseCommand(0));
      expect(log.commands, hasLength(1));
    });

    test('toJson writes the solution commands array', () {
      expect(CommandLog(_commands).toJson(), [
        {'t': 30, 'type': 'fire', 'angle': quantiseAngle(-1.134)},
        {'t': 110, 'type': 'reelStart'},
        {'t': 150, 'type': 'reelStop'},
        {'t': 170, 'type': 'fire', 'angle': quantiseAngle(-0.785)},
        {'t': 260, 'type': 'release'},
      ]);
    });

    test('JSON round trip is exact, angles included', () {
      final log = CommandLog(_commands);
      final decoded = CommandLog.fromJson(jsonDecode(jsonEncode(log.toJson())));
      expect(decoded.commands, log.commands);
      final angle = (decoded.commands.first as FireCommand).angleRad;
      expect(angle, quantiseAngle(-1.13449));
      expect(quantiseAngle(angle), angle);
    });

    test('fromJson re-quantises angles and accepts int angles', () {
      final log = CommandLog.fromJson([
        {'t': 1, 'type': 'fire', 'angle': -1.13449},
        {'t': 2, 'type': 'fire', 'angle': 1},
      ]);
      expect(log.commands, [
        FireCommand(1, quantiseAngle(-1.134)),
        FireCommand(2, quantiseAngle(1)),
      ]);
    });

    group('fromJson rejects malformed input', () {
      for (final (name, json) in <(String, Object?)>[
        ('not a list', {'t': 1}),
        ('null', null),
        ('entry not a map', [1]),
        (
          'unknown type',
          [
            {'t': 1, 'type': 'aim', 'angle': 0.1},
          ],
        ),
        (
          'fire without angle',
          [
            {'t': 1, 'type': 'fire'},
          ],
        ),
        (
          'string angle',
          [
            {'t': 1, 'type': 'fire', 'angle': '0.1'},
          ],
        ),
        (
          'missing t',
          [
            {'type': 'release'},
          ],
        ),
        (
          'double t',
          [
            {'t': 1.5, 'type': 'release'},
          ],
        ),
        (
          'negative t',
          [
            {'t': -1, 'type': 'release'},
          ],
        ),
        (
          'out of order',
          [
            {'t': 5, 'type': 'release'},
            {'t': 4, 'type': 'release'},
          ],
        ),
      ]) {
        test(name, () {
          expect(() => CommandLog.fromJson(json), throwsFormatException);
        });
      }
    });
  });

  group('Solution', () {
    test('reads the docs/05 §6 example', () {
      final s = Solution.fromJson(_validJson());
      expect(s.levelId, 'w1_007');
      expect(s.recordedWith, '0.3.0+12');
      expect(
        s.expectation,
        const SolutionExpectation(
          result: SolutionResult.won,
          maxTick: 900,
          moves: 3,
        ),
      );
      expect(s.commands, CommandLog(_commands).commands);
      expect(s.toLog().moveCount, 2);
    });

    test('JSON round trip through a string is exact', () {
      final s = Solution.fromLog(
        CommandLog(_commands),
        levelId: 'w1_001',
        recordedWith: '1.0.0+1',
        expectation: const SolutionExpectation(
          result: SolutionResult.failed,
          maxTick: 1200,
          moves: 2,
        ),
      );
      final text = jsonEncode(s.toJson());
      final back = Solution.fromJson(jsonDecode(text));
      expect(back.levelId, s.levelId);
      expect(back.recordedWith, s.recordedWith);
      expect(back.expectation, s.expectation);
      expect(back.commands, s.commands);
      expect(jsonEncode(back.toJson()), text);
    });

    test('toJson has the solution file keys', () {
      final json = Solution.fromJson(_validJson()).toJson();
      expect(json.keys, [
        'schemaVersion',
        'levelId',
        'recordedWith',
        'expect',
        'commands',
      ]);
      expect(json['schemaVersion'], kSolutionSchemaVersion);
      expect(json['expect'], {'result': 'won', 'maxTick': 900, 'moves': 3});
    });

    test('commands are unmodifiable and skip aim', () {
      final s = Solution(
        levelId: 'l',
        recordedWith: 'v',
        expectation: const SolutionExpectation(
          result: SolutionResult.won,
          maxTick: 1,
          moves: 0,
        ),
        commands: const [AimCommand(0, 1), ReleaseCommand(0)],
      );
      expect(s.commands, const [ReleaseCommand(0)]);
      expect(
        () => s.commands.add(const ReleaseCommand(1)),
        throwsUnsupportedError,
      );
    });

    test('expectation equality', () {
      const a = SolutionExpectation(
        result: SolutionResult.won,
        maxTick: 1,
        moves: 1,
      );
      const b = SolutionExpectation(
        result: SolutionResult.won,
        maxTick: 1,
        moves: 1,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    group('fromJson rejects malformed input', () {
      Map<String, Object?> without(String key) => _validJson()..remove(key);
      Map<String, Object?> withValue(String key, Object? value) =>
          _validJson()..[key] = value;

      for (final (name, json) in <(String, Object?)>[
        ('not a map', <Object?>[]),
        ('wrong schemaVersion', withValue('schemaVersion', 2)),
        ('missing schemaVersion', without('schemaVersion')),
        ('missing levelId', without('levelId')),
        ('int levelId', withValue('levelId', 7)),
        ('missing recordedWith', without('recordedWith')),
        ('missing expect', without('expect')),
        ('expect not a map', withValue('expect', 'won')),
        (
          'unknown result',
          withValue('expect', {'result': 'draw', 'maxTick': 1, 'moves': 1}),
        ),
        (
          'negative moves',
          withValue('expect', {'result': 'won', 'maxTick': 1, 'moves': -1}),
        ),
        ('missing maxTick', withValue('expect', {'result': 'won', 'moves': 1})),
        ('missing commands', without('commands')),
        (
          'bad command',
          withValue('commands', [
            {'t': 1, 'type': 'jump'},
          ]),
        ),
      ]) {
        test(name, () {
          expect(() => Solution.fromJson(json), throwsFormatException);
        });
      }
    });
  });
}
