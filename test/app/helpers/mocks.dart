import 'package:bloc_test/bloc_test.dart';
import 'package:flame/game.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:hook_it/data/repositories/settings_repository.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';
import 'package:hook_it/data/services/device_memory_service.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockProgressRepository extends Mock implements ProgressRepository;

class MockSettingsRepository extends Mock implements SettingsRepository;

class MockLevelRepository extends Mock implements LevelRepository;

class MockAnalyticsService extends Mock implements AnalyticsService;

class MockDeviceMemoryService extends Mock implements DeviceMemoryService;

class MockGameController extends Mock implements HookItGameController;

class MockGame extends Mock implements Game;

class MockProgressCubit extends MockCubit<ProgressState>
    implements ProgressCubit;

class MockWalletCubit extends MockCubit<WalletState> implements WalletCubit;

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class MockGameplayBloc extends MockBloc<GameplayEvent, GameplayState>
    implements GameplayBloc;

class MockAdsService extends Mock implements AdsService;

class MockCosmeticsCubit extends MockCubit<CosmeticsState>
    implements CosmeticsCubit;

class MockPresentableController extends Mock
    implements HookItGameController, GamePresentationTarget;
