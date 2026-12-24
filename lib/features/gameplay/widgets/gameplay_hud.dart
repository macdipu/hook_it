import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/widgets/reel_button.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:material_ui/material_ui.dart';

/// The Flutter HUD over the play field (docs/06-controls-and-ux.md §2).
///
/// Every field uses a `BlocSelector` so frequent changes rebuild only
/// their own widget. Buttons only add `GameplayBloc` events.
class GameplayHud extends StatelessWidget {
  /// Creates the HUD.
  const GameplayHud({super.key});

  static const _toolSize = 54.0;

  @override
  Widget build(BuildContext context) {
    final leftHanded = context.select<SettingsCubit, bool>(
      (c) => c.state.settings.leftHanded,
    );
    final tools = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        BlocSelector<GameplayBloc, GameplayState, bool>(
          selector: (s) => s.nextHintFree,
          builder: (context, free) => GameButton.icon(
            key: const Key('hud_hint'),
            icon: Icons.lightbulb_rounded,
            color: HookItColors.teal,
            height: _toolSize,
            tooltip: free
                ? AppLocalizations.of(context).hudHint
                : AppLocalizations.of(context).hudHintPrice(kHintCoinPrice),
            onPressed: () =>
                context.read<GameplayBloc>().add(const HintPressed()),
          ),
        ),
        if (kDebugTools)
          GameButton.icon(
            key: const Key('hud_autoplay'),
            icon: Icons.smart_toy_outlined,
            height: _toolSize,
            tooltip: 'Auto-play (debug)',
            onPressed: () =>
                context.read<GameplayBloc>().add(const AutoplayPressed()),
          ),
        GameButton.icon(
          key: const Key('hud_reset'),
          icon: Icons.replay_rounded,
          color: HookItColors.orange,
          height: _toolSize,
          tooltip: AppLocalizations.of(context).hudReset,
          onPressed: () =>
              context.read<GameplayBloc>().add(const ResetPressed()),
        ),
      ],
    );
    const reel = _Reel();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            const _TopBar(),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: leftHanded
                  ? [reel, const Spacer(), tools]
                  : [tools, const Spacer(), reel],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: Row(
        spacing: 8,
        children: [
          GameButton.icon(
            key: const Key('hud_pause'),
            icon: Icons.pause_rounded,
            tooltip: l10n.hudPause,
            onPressed: () =>
                context.read<GameplayBloc>().add(const PauseToggled()),
          ),
          Expanded(
            child: BlocSelector<GameplayBloc, GameplayState, String>(
              selector: (s) => s.levelName,
              builder: (context, name) => Text(
                name,
                key: const Key('hud_title'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: outlinedText(20),
              ),
            ),
          ),
          const GameChip(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [_Gears(), _Moves()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Gears extends StatelessWidget {
  const _Gears();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GameplayBloc, GameplayState, (int, int)>(
      selector: (s) => (s.gears, s.gearsTotal),
      builder: (context, gears) {
        final (collected, total) = gears;
        if (total == 0) return const SizedBox.shrink();
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            const Icon(Icons.settings, size: 20, color: HookItColors.gold),
            Text(
              AppLocalizations.of(context).hudGears(collected, total),
              key: const Key('hud_gears'),
              style: outlinedText(16),
            ),
          ],
        );
      },
    );
  }
}

class _Moves extends StatelessWidget {
  const _Moves();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GameplayBloc, GameplayState, (int, bool)>(
      selector: (s) => (s.moves, s.withinMoveLimit),
      builder: (context, moves) {
        final (count, withinLimit) = moves;
        return Text(
          AppLocalizations.of(context).hudMoves(count),
          key: const Key('hud_moves'),
          style: outlinedText(
            16,
            color: withinLimit ? HookItColors.gold : HookItColors.spent,
          ),
        );
      },
    );
  }
}

class _Reel extends StatelessWidget {
  const _Reel();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GameplayBloc, GameplayState, (bool, bool)>(
      selector: (s) => (s.canReel, s.coach?.gesture == CoachGesture.reel),
      builder: (context, reel) => ReelButton(
        key: const Key('hud_reel'),
        enabled: reel.$1,
        beckons: reel.$2,
        onPressed: () => context.read<GameplayBloc>().add(const ReelPressed()),
        onReleased: () =>
            context.read<GameplayBloc>().add(const ReelReleased()),
      ),
    );
  }
}
