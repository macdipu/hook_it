import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/models/game_presentation_mapping.dart';
import 'package:hook_it/features/gameplay/widgets/gameplay_hud.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/theme_atlas.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The play field (`GameWidget`) with the Flutter HUD on top
/// (docs/15-project-setup.md §7). Needs a `GameplayBloc` above it, and the
/// app cubits (`SettingsCubit`, `CosmeticsCubit`, `WalletCubit`,
/// `ProgressCubit`) and the [DeviceRam] from `AppScope`.
///
/// Before the game is mounted the screen preloads the common atlas at the
/// tier for this screen and device RAM (or the graphics-quality setting),
/// so payload art never pops in. Settings and cosmetics changes are sent
/// to the game as `PresentationChanged`; the hint prompt of the paid-hint
/// flow is shown as a dialog.
class GameplayScreen extends StatelessWidget {
  /// Creates the screen.
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<GameplayBloc, GameplayState>(
          listenWhen: (a, b) =>
              a.status != GameplayStatus.won && b.status == GameplayStatus.won,
          listener: _showComplete,
        ),
        BlocListener<GameplayBloc, GameplayState>(
          listenWhen: (a, b) => a.hintPrompt != b.hintPrompt,
          listener: _showHintPrompt,
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (a, b) => a.settings != b.settings,
          listener: (context, _) => _presentationChanged(context),
        ),
        BlocListener<CosmeticsCubit, CosmeticsState>(
          listenWhen: (a, b) => a.loadout != b.loadout,
          listener: (context, _) => _presentationChanged(context),
        ),
      ],
      // System back leaves to the level's level select (docs/06 §4), even
      // when the gameplay was deep-linked or reached through "Next".
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          context.goToLevelSelect(context.read<GameplayBloc>().state.levelId);
        },
        child: Scaffold(
          body: BlocBuilder<GameplayBloc, GameplayState>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, state) => switch (state.status) {
              GameplayStatus.loading => const _Loading(),
              GameplayStatus.error => const _ErrorView(),
              GameplayStatus.playing ||
              GameplayStatus.paused ||
              GameplayStatus.won ||
              GameplayStatus.failed => Stack(
                fit: StackFit.expand,
                children: [
                  const _GameView(),
                  const GameplayHud(),
                  if (state.status == GameplayStatus.failed)
                    const _FailedBanner(),
                  if (state.status == GameplayStatus.paused) const _PauseMenu(),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }

  void _presentationChanged(BuildContext context) {
    context.read<GameplayBloc>().add(
      PresentationChanged(
        gamePresentationFrom(
          settings: context.read<SettingsCubit>().state.settings,
          loadout: context.read<CosmeticsCubit>().state.loadout,
          deviceRamMb: context.read<DeviceRam>().mb,
        ),
      ),
    );
  }

  Future<void> _showHintPrompt(
    BuildContext context,
    GameplayState state,
  ) async {
    final bloc = context.read<GameplayBloc>();
    switch (state.hintPrompt) {
      case HintPrompt.none:
        return;
      case HintPrompt.needCoinsOrAd:
        final watchAd = await showDialog<bool>(
          context: context,
          builder: (_) =>
              _HintPromptDialog(coins: context.read<WalletCubit>().state.coins),
        );
        bloc.add(
          watchAd ?? false
              ? const HintAdRequested()
              : const HintPromptDismissed(),
        );
      case HintPrompt.adUnavailable:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('hint_ad_unavailable'),
            content: Text(AppLocalizations.of(context).hintAdUnavailable),
          ),
        );
        bloc.add(const HintPromptDismissed());
    }
  }

  Future<void> _showComplete(BuildContext context, GameplayState state) async {
    final result = state.result;
    if (result == null) return;
    final bloc = context.read<GameplayBloc>();
    final progress = context.read<ProgressCubit>().state;
    final nextLevelId = progress.nextLevelId(state.levelId);
    final action = await context.push<LevelCompleteAction>(
      Routes.complete(state.levelId),
      extra: LevelCompleteData(
        result: result,
        reward: state.reward,
        maxMoves: state.maxMoves,
        gearsTotal: state.gearsTotal,
        previousStars: state.previousStars,
        nextLevelId: nextLevelId,
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case LevelCompleteAction.next when nextLevelId != null:
        context.go(Routes.play(nextLevelId));
      case LevelCompleteAction.retry:
        bloc.add(const ResetPressed());
      case LevelCompleteAction.next || LevelCompleteAction.levels || null:
        context.goToLevelSelect(state.levelId);
    }
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Mounts the game once its common atlas is preloaded.
class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  Future<void>? _preload;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<GameplayBloc>().controller;
    if (controller == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        _preload ??= _preloadAtlas(controller, constraints.biggest);
        return FutureBuilder<void>(
          future: _preload,
          builder: (context, snapshot) =>
              snapshot.connectionState == ConnectionState.done
              ? GameWidget(game: controller.game)
              : const _Loading(),
        );
      },
    );
  }

  /// Loads the common atlas for a canvas of [canvas] logical pixels and
  /// hands it to the game; games without a common atlas mount at once.
  Future<void> _preloadAtlas(
    HookItGameController controller,
    Size canvas,
  ) async {
    final game = controller.game;
    if (game is! HasCommonAtlas || game.atlasLoaded != null) return;
    final world = controller.level.world;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final tier = artTierFor(
      context.read<SettingsCubit>().state.settings.graphicsQuality,
    );
    // Normally answered long before a level opens; waits at most
    // kRamQueryTimeout, behind the loading indicator.
    final ramMb = await context.read<DeviceRam>().ready;
    final atlas = await loadCommonAtlas(
      images: game.images,
      canvasSize: Vector2(canvas.width, canvas.height),
      worldSize: Vector2(world.width, world.height),
      devicePixelRatio: devicePixelRatio,
      ramMb: ramMb,
      tier: tier,
      // The world atlas (forest, …) loads behind the same indicator.
      themeAtlas: game is HasThemeAtlas ? game.themeAtlasName : null,
    );
    game.useAtlas(atlas);
  }
}

class _HintPromptDialog extends StatelessWidget {
  const _HintPromptDialog({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const Key('hint_prompt'),
      title: Text(l10n.hintPromptTitle),
      content: Text(l10n.hintPromptBody(kHintCoinPrice, coins)),
      actions: [
        TextButton(
          key: const Key('hint_prompt_cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.hintCancel),
        ),
        FilledButton(
          key: const Key('hint_prompt_ad'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.hintWatchAd),
        ),
      ],
    );
  }
}

class _FailedBanner extends StatelessWidget {
  const _FailedBanner();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: HookItColors.hudScrim,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              AppLocalizations.of(context).failedMessage,
              key: const Key('gameplay_failed'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }
}

class _PauseMenu extends StatelessWidget {
  const _PauseMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GameplayBloc>();
    return ColoredBox(
      color: HookItColors.hudScrim,
      child: SafeArea(
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: IntrinsicWidth(
                child: Column(
                  key: const Key('pause_menu'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      l10n.pauseTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    FilledButton(
                      key: const Key('pause_resume'),
                      onPressed: () => bloc.add(const PauseToggled()),
                      child: Text(l10n.pauseResume),
                    ),
                    OutlinedButton(
                      key: const Key('pause_restart'),
                      onPressed: () => bloc.add(const ResetPressed()),
                      child: Text(l10n.pauseRestart),
                    ),
                    OutlinedButton(
                      key: const Key('pause_levels'),
                      onPressed: () =>
                          context.goToLevelSelect(bloc.state.levelId),
                      child: Text(l10n.levels),
                    ),
                    OutlinedButton(
                      key: const Key('pause_settings'),
                      onPressed: () => context.push(Routes.settings),
                      child: Text(l10n.settingsTitle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const Key('gameplay_error'),
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(
                l10n.gameplayErrorTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(l10n.gameplayErrorBody, textAlign: TextAlign.center),
              FilledButton(
                onPressed: () => context.goToLevelSelect(
                  context.read<GameplayBloc>().state.levelId,
                ),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
