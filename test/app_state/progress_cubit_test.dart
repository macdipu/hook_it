import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:mocktail/mocktail.dart';

import '../app/helpers/fixtures.dart';
import '../app/helpers/mocks.dart';

void main() {
  late MockProgressRepository repo;
  late MockLevelRepository levels;

  setUpAll(() => registerFallbackValue(testResult('x')));

  setUp(() {
    repo = MockProgressRepository();
    levels = MockLevelRepository();
  });

  ProgressCubit build() => ProgressCubit(progress: repo, levels: levels);

  group('ProgressCubit', () {
    blocTest<ProgressCubit, ProgressState>(
      'load emits results and manifest',
      setUp: () {
        when(repo.load).thenAnswer(
          (_) async =>
              PlayerProgress(results: {'w1_001': testResult('w1_001')}),
        );
        when(levels.manifest).thenAnswer((_) async => testManifest);
      },
      build: build,
      act: (c) => c.load(),
      expect: () => [
        const ProgressState(status: ProgressStatus.loading),
        ProgressState(
          status: ProgressStatus.ready,
          results: {'w1_001': testResult('w1_001')},
          manifest: testManifest,
        ),
      ],
    );

    blocTest<ProgressCubit, ProgressState>(
      'load failure emits failure',
      setUp: () {
        when(repo.load).thenAnswer((_) async => const PlayerProgress());
        when(levels.manifest).thenThrow(StateError('missing'));
      },
      build: build,
      act: (c) => c.load(),
      expect: () => [
        const ProgressState(status: ProgressStatus.loading),
        const ProgressState(status: ProgressStatus.failure),
      ],
      errors: () => [isA<StateError>()],
    );

    blocTest<ProgressCubit, ProgressState>(
      'recordResult saves and emits the merged results',
      setUp: () => when(() => repo.saveResult(any())).thenAnswer(
        (_) async => PlayerProgress(results: {'w1_001': testResult('w1_001')}),
      ),
      build: build,
      act: (c) => c.recordResult(testResult('w1_001', stars: 1)),
      expect: () => [
        ProgressState(results: {'w1_001': testResult('w1_001')}),
      ],
      verify: (_) =>
          verify(() => repo.saveResult(testResult('w1_001', stars: 1)))
              .called(1),
    );
  });

  group('ProgressState', () {
    final state = ProgressState(
      status: ProgressStatus.ready,
      manifest: testManifest,
      results: {'w1_001': testResult('w1_001', stars: 2)},
    );
    final w1 = testManifest.worlds[0];
    final w2 = testManifest.worlds[1];

    test('totalStars sums results', () => expect(state.totalStars, 2));

    test('world gating uses unlockStars', () {
      expect(state.isWorldUnlocked(w1), isTrue);
      expect(state.isWorldUnlocked(w2), isFalse);
      final more = state.copyWith(
        results: {...state.results, 'w1_002': testResult('w1_002', stars: 1)},
      );
      expect(more.isWorldUnlocked(w2), isTrue);
    });

    test('levels unlock in order', () {
      expect(state.isLevelUnlocked(w1, 'w1_001'), isTrue);
      expect(state.isLevelUnlocked(w1, 'w1_002'), isTrue);
      expect(const ProgressState().isLevelUnlocked(w1, 'w1_002'), isFalse);
      expect(state.isLevelUnlocked(w2, 'w2_001'), isFalse);
      expect(state.isLevelUnlocked(w1, 'nope'), isFalse);
    });

    test('lookups', () {
      expect(state.world('w2'), w2);
      expect(state.world('zz'), isNull);
      expect(state.worldOfLevel('w2_001'), w2);
      expect(state.worldOfLevel('zz'), isNull);
      expect(state.nextLevelId('w1_002'), 'w2_001');
      expect(state.nextLevelId('w2_001'), isNull);
      expect(state.resultFor('w1_001')?.stars, 2);
    });
  });
}
