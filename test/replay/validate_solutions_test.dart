import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/validate_levels.dart';
import '../levels/level_test_helpers.dart';

/// L009 and the static L010 checks of `tool/validate_levels.dart`.
void main() {
  late Directory dir;
  late StringBuffer out;
  late StringBuffer err;

  void write(String path, Object json) {
    File('${dir.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(json));
  }

  setUp(() {
    dir = Directory.systemTemp.createTempSync('solutions_');
    out = StringBuffer();
    err = StringBuffer();
    write('levels/manifest.json', {
      'schemaVersion': 1,
      'worlds': [
        {
          'id': 'w1',
          'name': 'Workshop',
          'theme': 'workshop',
          'unlockStars': 0,
          'levels': ['w1_001'],
        },
      ],
    });
    write('levels/w1/w1_001.json', validLevelJson());
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Map<String, Object?> solution({
    String levelId = 'w1_001',
    String result = 'won',
    int moves = 1,
  }) => {
    'schemaVersion': 1,
    'levelId': levelId,
    'recordedWith': 'test',
    'expect': {'result': result, 'maxTick': 600, 'moves': moves},
    'commands': [
      {'t': 10, 'type': 'fire', 'angle': -1.0},
    ],
  };

  int run([List<String> extra = const []]) => runValidateLevels(
    ['--levels-dir=${dir.path}/levels', '--no-sandbox', ...extra],
    out: out,
    err: err,
  );

  test('a missing solution is a warning locally', () {
    expect(run(), 0);
    expect(out.toString(), contains('L009 warning'));
  });

  test('a missing solution is an error with --require-solutions', () {
    expect(run(['--require-solutions']), 1);
    expect(out.toString(), contains('L009 error'));
  });

  test('a matching solution passes', () {
    write('solutions/w1/w1_001.solution.json', solution());
    expect(run(['--require-solutions']), 0, reason: '$out');
  });

  test('--solutions-dir points elsewhere', () {
    write('other/w1/w1_001.solution.json', solution());
    expect(
      run(['--require-solutions', '--solutions-dir=${dir.path}/other']),
      0,
    );
  });

  test('wrong level, failed result, too many moves and junk are L010', () {
    write(
      'solutions/w1/w1_001.solution.json',
      solution(levelId: 'w1_002', result: 'failed', moves: 99),
    );
    expect(run(), 1);
    final text = out.toString();
    expect(text, contains('not "w1_001"'));
    expect(text, contains('must expect "won"'));
    expect(text, contains('uses 99 moves'));

    File('${dir.path}/solutions/w1/w1_001.solution.json')
        .writeAsStringSync('{"schemaVersion": 1}');
    out.clear();
    expect(run(), 1);
    expect(out.toString(), contains('L010 error Malformed solution'));
  });
}
