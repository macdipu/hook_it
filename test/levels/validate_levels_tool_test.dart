import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/validate_levels.dart';
import 'level_test_helpers.dart';

void main() {
  late Directory dir;
  late StringBuffer out;
  late StringBuffer err;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('levels_');
    out = StringBuffer();
    err = StringBuffer();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  void write(String path, Object json) {
    File('${dir.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(json is String ? json : jsonEncode(json));
  }

  Map<String, dynamic> manifest(List<String> levels) => {
    'schemaVersion': 1,
    'worlds': [
      {
        'id': 'w1',
        'name': 'Workshop',
        'theme': 'workshop',
        'unlockStars': 0,
        'levels': levels,
      },
    ],
  };

  int run([List<String> extra = const []]) => runValidateLevels(
    ['--levels-dir=${dir.path}', '--no-sandbox', ...extra],
    out: out,
    err: err,
  );

  test('the repository assets validate', () {
    expect(
      runValidateLevels(const [], out: out, err: err),
      0,
      reason: '$out',
    );
  });

  test('--help prints usage and exits 0', () {
    expect(runValidateLevels(['--help'], out: out, err: err), 0);
    expect(out.toString(), contains('Usage:'));
  });

  test('unknown arguments exit 64 with usage on stderr', () {
    expect(runValidateLevels(['--bogus'], out: out, err: err), 64);
    expect(err.toString(), contains('Unknown argument: --bogus'));
  });

  test('an empty manifest passes', () {
    write('manifest.json', manifest([]));
    expect(run(), 0);
    expect(out.toString(), contains('0 errors, 0 warnings.'));
  });

  test('errors exit 1 and print path, code and severity', () {
    final broken = validLevelJson();
    (broken['stars'] as Map)['maxMoves'] = 0;
    write('manifest.json', manifest(['w1_001']));
    write('w1/w1_001.json', broken);
    expect(run(), 1);
    expect(out.toString(), contains('w1_001.json: L007 error'));
  });

  test('warnings alone exit 0', () {
    final small = validLevelJson();
    entity(small, 'solids', 'rock')['radius'] = 0.01;
    write('manifest.json', manifest(['w1_001']));
    write('w1/w1_001.json', small);
    expect(run(), 0);
    expect(out.toString(), contains('L011 warning [rock]'));
  });

  test('missing files, id mismatch and bad manifest entries are errors', () {
    write('manifest.json', manifest(['w1_001', 'w1_002', 'w1_002', 'x']));
    write('w1/w1_001.json', validLevelJson()..['id'] = 'w1_009');
    expect(run(), 1);
    final text = out.toString();
    expect(text, contains('differs from manifest id "w1_001"'));
    expect(text, contains('L002 error [w1_002]'));
    expect(text, contains('Level id "x" should be w1_<nnn>'));
    expect(text, contains('w1_002.json: L000 error Cannot read file'));
  });

  test('validates a sandbox path', () {
    write('manifest.json', manifest([]));
    write('sandbox.json', '{"schemaVersion": 1}');
    final code = runValidateLevels(
      ['--levels-dir', dir.path, '--sandbox', '${dir.path}/sandbox.json'],
      out: out,
      err: err,
    );
    expect(code, 1);
    expect(out.toString(), contains('sandbox.json: L000 error'));
  });
}
