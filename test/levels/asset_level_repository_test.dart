import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/levels/asset_level_repository.dart';
import 'package:hook_it/levels/level_load_exception.dart';
import 'package:hook_it/levels/validation_issue.dart';

import 'level_test_helpers.dart';

/// An in-memory bundle that counts reads and fails like Flutter's bundle on
/// missing keys.
class _FakeBundle extends AssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;
  final List<String> reads = [];

  @override
  Future<ByteData> load(String key) async {
    reads.add(key);
    final text = files[key];
    if (text == null) throw FlutterError('Unable to load asset: "$key".');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) => loadString(key).then(parser);
}

const _manifest = '''
{"schemaVersion": 1, "worlds": [
  {"id": "w1", "name": "Workshop", "theme": "workshop", "unlockStars": 0,
   "levels": ["w1_001"]},
  {"id": "w2", "name": "Forest", "theme": "forest", "unlockStars": 20,
   "levels": ["bonus"]}
]}''';

void main() {
  late _FakeBundle bundle;
  late AssetLevelRepository repository;

  setUp(() {
    bundle = _FakeBundle({
      kLevelManifestAsset: _manifest,
      'assets/levels/w1/w1_001.json': jsonEncode(validLevelJson()),
    });
    repository = AssetLevelRepository(bundle: bundle);
  });

  Matcher throwsLoad(String code) => throwsA(
    isA<LevelLoadException>().having(
      (e) => e.issues.map((i) => i.code),
      'codes',
      contains(code),
    ),
  );

  test('reads and caches the manifest', () async {
    final first = await repository.manifest();
    final second = await repository.manifest();
    expect(first.worlds.map((w) => w.id), ['w1', 'w2']);
    expect(second, same(first));
    expect(bundle.reads, [kLevelManifestAsset]);
  });

  test('loads levels lazily, after the manifest', () async {
    final level = await repository.load('w1_001');
    expect(level.name, 'Everything');
    expect(bundle.reads, [kLevelManifestAsset, 'assets/levels/w1/w1_001.json']);
  });

  test('takes the world from the manifest, else from the id prefix', () async {
    bundle.files['assets/levels/w2/bonus.json'] = jsonEncode(
      validLevelJson()..['id'] = 'bonus',
    );
    expect((await repository.load('bonus')).id, 'bonus');
    bundle.files['assets/levels/w3/w3_002.json'] = jsonEncode(
      validLevelJson()..['id'] = 'w3_002',
    );
    expect((await repository.load('w3_002')).id, 'w3_002');
    await expectLater(
      repository.load('odd'),
      throwsLoad(LevelIssueCode.fileFormat),
    );
  });

  test('missing manifest or level file throws LevelLoadException', () async {
    await expectLater(
      repository.load('w1_009'),
      throwsLoad(LevelIssueCode.fileFormat),
    );
    final empty = AssetLevelRepository(bundle: _FakeBundle({}));
    await expectLater(empty.manifest(), throwsLoad(LevelIssueCode.fileFormat));
  });

  test('validation errors block loading; warnings do not', () async {
    final broken = validLevelJson();
    (broken['stars'] as Map)['maxMoves'] = 0;
    bundle.files['assets/levels/w1/w1_001.json'] = jsonEncode(broken);
    await expectLater(
      repository.load('w1_001'),
      throwsLoad(LevelIssueCode.maxMoves),
    );

    final small = validLevelJson();
    entity(small, 'solids', 'rock')['radius'] = 0.01;
    bundle.files['assets/levels/w1/w1_001.json'] = jsonEncode(small);
    expect((await repository.load('w1_001')).id, 'w1_001');
  });

  test('a file whose id differs from the requested id fails', () async {
    bundle.files['assets/levels/w1/w1_001.json'] = jsonEncode(
      validLevelJson()..['id'] = 'w1_002',
    );
    await expectLater(
      repository.load('w1_001'),
      throwsLoad(LevelIssueCode.fileFormat),
    );
  });

  group('loadSolution', () {
    const path = 'assets/solutions/w1/w1_001.solution.json';

    test('returns the raw JSON', () async {
      bundle.files[path] = '{"levelId": "w1_001", "commands": []}';
      final solution = await repository.loadSolution('w1_001');
      expect(solution, {'levelId': 'w1_001', 'commands': <dynamic>[]});
    });

    test('returns null when there is none', () async {
      expect(await repository.loadSolution('w1_001'), isNull);
    });

    test('throws on malformed JSON', () async {
      bundle.files[path] = '[1, 2]';
      await expectLater(
        repository.loadSolution('w1_001'),
        throwsLoad(LevelIssueCode.fileFormat),
      );
    });
  });
}
