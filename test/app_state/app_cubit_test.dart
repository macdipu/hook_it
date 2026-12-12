import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app_state/app_cubit.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:mocktail/mocktail.dart';

import '../app/helpers/fixtures.dart';
import '../app/helpers/mocks.dart';

void main() {
  late MockProgressRepository repo;
  final now = DateTime.utc(2026, 12, 12);

  setUp(() => repo = MockProgressRepository());

  group('AppCubit', () {
    test('starts booting', () {
      expect(AppCubit(repo).state.status, AppStatus.booting);
    });

    blocTest<AppCubit, AppState>(
      'boot marks a first run when nothing was completed',
      setUp: () =>
          when(repo.load).thenAnswer((_) async => const PlayerProgress()),
      build: () => AppCubit(repo, now: () => now),
      act: (c) => c.boot(),
      expect: () => [
        AppState(
          status: AppStatus.ready,
          firstRun: true,
          sessionStartedAt: now,
        ),
      ],
    );

    blocTest<AppCubit, AppState>(
      'boot is not a first run with results',
      setUp: () => when(repo.load).thenAnswer(
        (_) async => PlayerProgress(results: {'a': testResult('a')}),
      ),
      build: () => AppCubit(repo, now: () => now),
      act: (c) => c.boot(),
      expect: () => [AppState(status: AppStatus.ready, sessionStartedAt: now)],
    );
  });
}
