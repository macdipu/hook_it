import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/common/widgets/star_row.dart';
import 'package:hook_it/features/level_complete/models/level_complete_data.dart';
import 'package:hook_it/features/level_complete/widgets/celebration.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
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
    final manifest = context.select<ProgressCubit, LevelManifest?>(
      (c) => c.state.manifest,
    );
    final theme = levelId == null
        ? WorldTheme.workshop
        : resolveWorldTheme(levelId: levelId!, manifest: manifest);
    final reduceMotion = context.select<SettingsCubit, bool>(
      (c) => c.state.settings.reduceMotion,
    );
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.room(theme),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (data != null) CelebrationRays(animate: !reduceMotion),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: HookItSizes.maxContentWidth,
                    ),
                    child: data == null
                        ? GamePanel(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 16,
                              children: [
                                Text(l10n.completeUnavailable),
                                GameButton(
                                  label: l10n.levels,
                                  onPressed: () =>
                                      context.goToLevelSelect(levelId),
                                ),
                              ],
                            ),
                          )
                        : _Result(data: data),
                  ),
                ),
              ),
            ),
            if (data != null && !reduceMotion)
              const IgnorePointer(child: Confetti()),
          ],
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
    final outfit = cosmeticItem(
      CosmeticSlot.outfit,
      context.select<CosmeticsCubit, String>((c) => c.state.loadout.outfit),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.completeTitle,
          textAlign: TextAlign.center,
          style: outlinedText(40, color: HookItColors.gold),
        ),
        Align(
          heightFactor: 0.86,
          child: Image.asset(
            UiArt.icon(outfit.isFree ? 'hookie' : outfit.id),
            width: 132,
            height: 132,
          ),
        ),
        GamePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Center(
                child: FittedBox(
                  child: StarRow(
                    key: const Key('complete_stars'),
                    stars: data.result.stars,
                    size: 76,
                    animate: !reduceMotion,
                    sounds: true,
                  ),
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
              const Divider(color: HookItColors.panelEdge),
              if (reward.completion > 0)
                _CoinLine(
                  label: l10n.coinsCompletion,
                  coins: reward.completion,
                ),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (data.nextLevelId != null) ...[
          GameButton(
            key: const Key('complete_next'),
            label: l10n.completeNext,
            icon: Icons.play_arrow_rounded,
            color: HookItColors.green,
            height: 68,
            fontSize: 28,
            onPressed: () => context.pop(LevelCompleteAction.next),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: GameButton(
                key: const Key('complete_retry'),
                label: l10n.completeRetry,
                fontSize: 18,
                onPressed: () => context.pop(LevelCompleteAction.retry),
              ),
            ),
            Expanded(
              child: GameButton(
                key: const Key('complete_levels'),
                label: l10n.levels,
                color: HookItColors.slate,
                fontSize: 18,
                onPressed: () => context.pop(LevelCompleteAction.levels),
              ),
            ),
          ],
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
        ? const TextStyle(fontFamily: HookItFonts.display, fontSize: 22)
        : const TextStyle(fontSize: 16);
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
