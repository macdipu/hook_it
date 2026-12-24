import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/core/constants/feedback_constants.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/models/game_presentation_mapping.dart';
import 'package:hook_it/features/gameplay/widgets/coach_bubble.dart';
import 'package:hook_it/features/gameplay/widgets/gameplay_hud.dart';
import 'package:hook_it/features/gameplay/widgets/goal_card.dart';
import 'package:hook_it/features/gameplay/widgets/mechanic_card.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/theme_atlas.dart';
import 'package:hook_it/game3d/level_scene_game.dart';
import 'package:hook_it/game3d/scene_support.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/levels/mechanic.dart';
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
                  const CoachBubble(),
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
    // The delivery is worth a moment before the result covers it.
    await Future<void>.delayed(kWinCelebration);
    if (!context.mounted || bloc.state.status != GameplayStatus.won) return;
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
  LevelSceneGame? _scene;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<GameplayBloc>().controller;
    if (controller == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        _preload ??= _preloadArt(controller, constraints.biggest);
        return FutureBuilder<void>(
          future: _preload,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _Loading();
            }
            final scene = _scene;
            final game = controller.game;
            final views = Stack(
              fit: StackFit.expand,
              children: [
                if (scene != null)
                  IgnorePointer(child: GameWidget(game: scene)),
                GameWidget(game: game),
              ],
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                if (game is HookItGame)
                  _Shaken(game: game, child: views)
                else
                  views,
                const _GoalGate(),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _preloadArt(HookItGameController controller, Size canvas) async {
    final quality = context
        .read<SettingsCubit>()
        .state
        .settings
        .graphicsQuality;
    await _preloadAtlas(controller, canvas);
    final game = controller.game;
    if (!SceneSupport.isAvailable ||
        quality == GraphicsQuality.low ||
        game is! HookItGame) {
      return;
    }
    try {
      _scene = await LevelSceneGame.open(game);
      game.scene3d = true;
    } on Object catch (error, stackTrace) {
      // The sprites are a complete game; carry on with them.
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
    }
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

/// Moves both views of [game] together when it shakes, so the picture, the
/// overlays and the touches stay aligned. The picture grows a little
/// meanwhile, which hides its edges.
class _Shaken extends StatelessWidget {
  const _Shaken({required this.game, required this.child});

  final HookItGame game;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final world = game.level.world;
      final scale = math.min(
        box.maxWidth / world.width,
        box.maxHeight / world.height,
      );
      return ValueListenableBuilder<Offset>(
        valueListenable: game.shakeOffset,
        builder: (context, offset, child) {
          final shift = offset * scale;
          final grow =
              1 + 2 * game.shake.size * scale / box.biggest.shortestSide;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(shift.dx, shift.dy, 0)
              ..scaleByDouble(grow, grow, 1, 1),
            child: child,
          );
        },
        child: child,
      );
    },
  );
}

/// What to know before the start: a card for each mechanic the player has
/// not met yet, then the goal card, until the first touch.
class _GoalGate extends StatefulWidget {
  const _GoalGate();

  @override
  State<_GoalGate> createState() => _GoalGateState();
}

class _GoalGateState extends State<_GoalGate> {
  List<MechanicSpot>? _news;

  void _next(ProgressCubit progress, MechanicSpot spot) {
    unawaited(progress.markMechanicsSeen({spot.mechanic.name}));
    setState(() => _news = _news!.sublist(1));
  }

  @override
  Widget build(BuildContext context) {
    final waiting = context.select<GameplayBloc, bool>(
      (b) =>
          b.state.status == GameplayStatus.playing &&
          !b.state.started &&
          b.state.attempt == 1 &&
          b.state.moves == 0,
    );
    final level = context.read<GameplayBloc>().controller?.level;
    if (!waiting || level == null) return const SizedBox.shrink();
    final progress = context.read<ProgressCubit>();
    final news = _news ??= newMechanics(level, progress.state.seenMechanics);
    if (news.isEmpty) return const GoalCard();
    return MechanicCard(
      key: ValueKey(news.first.mechanic),
      spot: news.first,
      world: level.world,
      onDone: () => _next(progress, news.first),
    );
  }
}

class _FailedBanner extends StatelessWidget {
  const _FailedBanner();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: GamePanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Image.asset(
                  UiArt.icon('hookie'),
                  width: 88,
                  height: 88,
                  excludeFromSemantics: true,
                ),
                Text(
                  AppLocalizations.of(context).failedMessage,
                  key: const Key('gameplay_failed'),
                  style: const TextStyle(
                    fontFamily: HookItFonts.display,
                    fontSize: 26,
                    color: HookItColors.ink,
                  ),
                ),
              ],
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
      color: const Color(0xA6100804),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: SizedBox(
              width: 300,
              child: GamePanel(
                child: Column(
                  key: const Key('pause_menu'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      l10n.pauseTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: HookItFonts.display,
                        fontSize: 30,
                        color: HookItColors.ink,
                      ),
                    ),
                    GameButton(
                      key: const Key('pause_resume'),
                      label: l10n.pauseResume,
                      icon: Icons.play_arrow_rounded,
                      color: HookItColors.green,
                      onPressed: () => bloc.add(const PauseToggled()),
                    ),
                    GameButton(
                      key: const Key('pause_restart'),
                      label: l10n.pauseRestart,
                      icon: Icons.replay_rounded,
                      onPressed: () => bloc.add(const ResetPressed()),
                    ),
                    GameButton(
                      key: const Key('pause_levels'),
                      label: l10n.levels,
                      icon: Icons.grid_view_rounded,
                      color: HookItColors.teal,
                      onPressed: () =>
                          context.goToLevelSelect(bloc.state.levelId),
                    ),
                    GameButton(
                      key: const Key('pause_settings'),
                      label: l10n.settingsTitle,
                      icon: Icons.settings,
                      color: HookItColors.slate,
                      onPressed: () => context.push(Routes.settings),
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
