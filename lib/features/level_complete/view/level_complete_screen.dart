import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/features/common/widgets/star_row.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

export 'package:hook_it/features/level_complete/models/level_complete_data.dart';

/// Stars, why any were missed, the coin breakdown, and Next / Retry /
/// Levels (docs/06-controls-and-ux.md §4).
///
/// Pops with the chosen [LevelCompleteAction]; the gameplay screen acts on
/// it. A system back pops with `null`.
class LevelCompleteScreen extends StatelessWidget {
  /// Creates the screen; [data] is `null` when opened without a result
  /// (for example from a deep link).
  const LevelCompleteScreen({required this.data, this.levelId, super.key});

  /// The result to show.
  final LevelCompleteData? data;

  /// The completed level, from the route; picks the world whose level
  /// select "Levels" opens when there is no [data].
  final String? levelId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = this.data;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: HookItSizes.maxContentWidth,
              ),
              child: data == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        Text(l10n.completeUnavailable),
                        FilledButton(
                          onPressed: () => context.goToLevelSelect(levelId),
                          child: Text(l10n.levels),
                        ),
                      ],
                    )
                  : _Result(data: data),
            ),
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.data});

  final LevelCompleteData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = context.select<SettingsCubit, bool>(
      (c) => c.state.settings.reduceMotion,
    );
    final reward = data.reward;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          l10n.completeTitle,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        Center(
          child: StarRow(
            key: const Key('complete_stars'),
            stars: data.result.stars,
            size: 56,
            animate: !reduceMotion,
          ),
        ),
        if (data.missedGears)
          Text(
            l10n.completeMissedGears,
            key: const Key('complete_missed_gears'),
            textAlign: TextAlign.center,
          ),
        if (data.missedMoves)
          Text(
            l10n.completeMissedMoves(data.maxMoves),
            key: const Key('complete_missed_moves'),
            textAlign: TextAlign.center,
          ),
        const Divider(),
        if (reward.completion > 0)
          _CoinLine(label: l10n.coinsCompletion, coins: reward.completion),
        if (reward.replay > 0)
          _CoinLine(label: l10n.coinsReplay, coins: reward.replay),
        if (reward.newStars > 0)
          _CoinLine(label: l10n.coinsNewStars, coins: reward.newStars),
        if (reward.perfectBonus > 0)
          _CoinLine(label: l10n.coinsPerfect, coins: reward.perfectBonus),
        _CoinLine(
          key: const Key('complete_coins_total'),
          label: l10n.coinsTotal,
          coins: reward.total,
          bold: true,
        ),
        const SizedBox(height: 8),
        if (data.nextLevelId != null)
          FilledButton(
            key: const Key('complete_next'),
            onPressed: () => context.pop(LevelCompleteAction.next),
            child: Text(l10n.completeNext),
          ),
        OutlinedButton(
          key: const Key('complete_retry'),
          onPressed: () => context.pop(LevelCompleteAction.retry),
          child: Text(l10n.completeRetry),
        ),
        TextButton(
          key: const Key('complete_levels'),
          onPressed: () => context.pop(LevelCompleteAction.levels),
          child: Text(l10n.levels),
        ),
      ],
    );
  }
}

class _CoinLine extends StatelessWidget {
  const _CoinLine({
    required this.label,
    required this.coins,
    this.bold = false,
    super.key,
  });

  final String label;
  final int coins;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold)
        : const TextStyle();
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        const Icon(Icons.monetization_on, color: HookItColors.gold),
        const SizedBox(width: 4),
        Text('+$coins', style: style),
      ],
    );
  }
}
