import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app/app_scope.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/data/repositories/prefs_progress_repository.dart';
import 'package:hook_it/data/repositories/prefs_settings_repository.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/asset_level_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fixtures.dart';
import 'helpers/mocks.dart';

void main() {
  testWidgets('the controller factory reads the current presentation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final seen = <GamePresentation>[];
    late BuildContext context;

    await tester.pumpWidget(
      AppScope(
        progressRepository: PrefsProgressRepository(prefs),
        settingsRepository: PrefsSettingsRepository(prefs),
        levelRepository: AssetLevelRepository(),
        controllerFactory: (presentation) => (level) {
          seen.add(presentation());
          return MockGameController();
        },
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Cubits are lazy: create the settings cubit and let it load first.
    final settings = context.read<SettingsCubit>();
    await tester.pumpAndSettle();
    final factory = context.read<HookItGameControllerFactory>();
    factory(testLevel());
    await settings.update(
      (s) =>
          s.copyWith(graphicsQuality: GraphicsQuality.high, leftHanded: true),
    );
    factory(testLevel());

    expect(seen, [
      const GamePresentation(),
      const GamePresentation(artTier: ArtTier.high, leftHanded: true),
    ]);
  });

  testWidgets('reads the device RAM once and hands it to the game', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final memory = MockDeviceMemoryService();
    when(memory.totalRamMb).thenAnswer((_) async => 2800);
    final seen = <GamePresentation>[];
    late BuildContext context;

    await tester.pumpWidget(
      AppScope(
        progressRepository: PrefsProgressRepository(prefs),
        settingsRepository: PrefsSettingsRepository(prefs),
        levelRepository: AssetLevelRepository(),
        deviceMemory: memory,
        controllerFactory: (presentation) => (level) {
          seen.add(presentation());
          return MockGameController();
        },
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ram = context.read<DeviceRam>();
    expect(await ram.ready, 2800);
    final factory = context.read<HookItGameControllerFactory>();
    factory(testLevel());
    factory(testLevel());

    expect(seen.map((p) => p.deviceRamMb), [2800, 2800]);
    verify(memory.totalRamMb).called(1);
  });
}
