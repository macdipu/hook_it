import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/feedback_host.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/mocks.dart';
import 'helpers/pump_app.dart';

const _manifest = LevelManifest(
  schemaVersion: 1,
  worlds: [
    WorldEntry(
      id: 'w9',
      name: 'Harbour',
      theme: 'forest',
      unlockStars: 0,
      levels: ['w9_001'],
    ),
  ],
);

void main() {
  const progress = ProgressState(manifest: _manifest);

  test('a level plays the music of its world, new worlds included', () {
    expect(musicFor('/', progress), 'menu');
    expect(musicFor('/worlds/w9', progress), 'menu');
    expect(musicFor('/play/w9_001', progress), 'forest');
    expect(musicFor('/play/w3_001', const ProgressState()), 'factory');
  });

  testWidgets('follows the settings, the screen and the background', (
    tester,
  ) async {
    final feedback = RecordingFeedback();
    final settings = MockSettingsCubit();
    whenListen(
      settings,
      Stream.value(
        const SettingsState(settings: Settings(sfxVolume: 0.2, haptics: false)),
      ),
      initialState: const SettingsState(settings: Settings(sfxVolume: 0.7)),
    );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(path: '/play/:id', builder: (_, _) => const Text('play')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider<FeedbackDevice>.value(
        value: feedback,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settings),
            BlocProvider<ProgressCubit>.value(value: mockProgress(progress)),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            builder: (_, child) => FeedbackHost(router: router, child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(feedback.settings.first.$1, 0.7);
    expect(feedback.settings.last.$1, 0.2);
    expect(feedback.settings.last.$3, isFalse);
    expect(feedback.music.last, 'menu');

    router.go('/play/w9_001');
    await tester.pumpAndSettle();
    expect(feedback.music.last, 'forest');

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(feedback.active, isFalse);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(feedback.active, isTrue);
  });
}
