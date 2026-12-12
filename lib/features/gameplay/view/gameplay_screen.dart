import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/widgets/gameplay_hud.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The play field (`GameWidget`) with the Flutter HUD on top
/// (docs/15-project-setup.md §7). Needs a `GameplayBloc` above it.
class GameplayScreen extends StatelessWidget {
  /// Creates the screen.
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<GameplayBloc, GameplayState>(
      listenWhen: (a, b) =>
          a.status != GameplayStatus.won && b.status == GameplayStatus.won,
      listener: _showComplete,
      child: Scaffold(
        body: BlocBuilder<GameplayBloc, GameplayState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, state) => switch (state.status) {
            GameplayStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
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
    );
  }

  Future<void> _showComplete(BuildContext context, GameplayState state) async {
    final result = state.result;
    if (result == null) return;
    final bloc = context.read<GameplayBloc>();
    final progress = context.read<ProgressCubit>().state;
    final worldId = progress.worldOfLevel(state.levelId)?.id;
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
        context.go(worldId == null ? Routes.worlds : Routes.world(worldId));
    }
  }
}

class _GameView extends StatelessWidget {
  const _GameView();

  @override
  Widget build(BuildContext context) {
    final controller = context.read<GameplayBloc>().controller;
    if (controller == null) return const SizedBox.shrink();
    return GameWidget(game: controller.game);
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
    final worldId = context
        .read<ProgressCubit>()
        .state
        .worldOfLevel(bloc.state.levelId)
        ?.id;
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
                      onPressed: () => context.go(
                        worldId == null ? Routes.worlds : Routes.world(worldId),
                      ),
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
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.worlds),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
