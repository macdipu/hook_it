import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/features/gameplay/widgets/reel_button.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The Flutter HUD over the play field (docs/06-controls-and-ux.md §2).
///
/// Every field uses a `BlocSelector` so frequent changes rebuild only
/// their own widget. Buttons only add `GameplayBloc` events.
class GameplayHud extends StatelessWidget {
  /// Creates the HUD.
  const GameplayHud({super.key});

  @override
  Widget build(BuildContext context) {
    final leftHanded = context.select<SettingsCubit, bool>(
      (c) => c.state.settings.leftHanded,
    );
    final tools = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        BlocSelector<GameplayBloc, GameplayState, bool>(
          selector: (s) => s.nextHintFree,
          builder: (context, free) => _HudIconButton(
            key: const Key('hud_hint'),
            icon: Icons.lightbulb_outline,
            tooltip: free
                ? AppLocalizations.of(context).hudHint
                : AppLocalizations.of(context).hudHintPrice(kHintCoinPrice),
            onPressed: () =>
                context.read<GameplayBloc>().add(const HintPressed()),
          ),
        ),
        if (kDebugTools)
          _HudIconButton(
            key: const Key('hud_autoplay'),
            icon: Icons.smart_toy_outlined,
            tooltip: 'Auto-play (debug)',
            onPressed: () =>
                context.read<GameplayBloc>().add(const AutoplayPressed()),
          ),
        _HudIconButton(
          key: const Key('hud_reset'),
          icon: Icons.replay,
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
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: HookItColors.hudScrim,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Row(
        spacing: 8,
        children: [
          _HudIconButton(
            key: const Key('hud_pause'),
            icon: Icons.pause,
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
              ),
            ),
          ),
          const _Gears(),
          const _Moves(),
          const SizedBox(width: 8),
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
            const Icon(Icons.settings),
            Text(
              AppLocalizations.of(context).hudGears(collected, total),
              key: const Key('hud_gears'),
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
          style: TextStyle(
            color: withinLimit ? HookItColors.gold : HookItColors.spent,
            fontWeight: FontWeight.bold,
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
    return BlocSelector<GameplayBloc, GameplayState, bool>(
      selector: (s) => s.canReel,
      builder: (context, canReel) => ReelButton(
        key: const Key('hud_reel'),
        enabled: canReel,
        onPressed: () => context.read<GameplayBloc>().add(const ReelPressed()),
        onReleased: () =>
            context.read<GameplayBloc>().add(const ReelReleased()),
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  const _HudIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      constraints: const BoxConstraints(
        minWidth: HookItSizes.minTapTarget,
        minHeight: HookItSizes.minTapTarget,
      ),
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
