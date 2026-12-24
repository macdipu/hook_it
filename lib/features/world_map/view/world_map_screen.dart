import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/menu_bar.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:material_ui/material_ui.dart';

/// The worlds from the manifest; locked ones show the stars they need.
///
/// Reads `ProgressCubit` directly; the catalogue's `WorldMapBloc` is not
/// needed while gating is a pure function of progress and manifest.
class WorldMapScreen extends StatelessWidget {
  /// Creates the screen.
  const WorldMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ProgressCubit>().state;
    final manifest = state.manifest;
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.home,
        child: SafeArea(
          child: Column(
            children: [
              GameMenuBar(
                title: l10n.worldMapTitle,
                trailing: GameChip(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      const Icon(Icons.star_rounded, color: HookItColors.gold),
                      Text(
                        '${state.totalStars}',
                        key: const Key('total_stars'),
                        style: outlinedText(18),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: switch (state.status) {
                  ProgressStatus.failure => _LoadFailed(
                    onRetry: () => context.read<ProgressCubit>().load(),
                  ),
                  _ when manifest == null => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  _ => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: HookItSizes.maxContentWidth,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final world in manifest.worlds)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _WorldCard(
                                key: Key('world_${world.id}'),
                                world: world,
                                unlocked: state.isWorldUnlocked(world),
                                stars: [
                                  for (final id in world.levels)
                                    state.resultFor(id)?.stars ?? 0,
                                ].fold(0, (a, b) => a + b),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              l10n.worldMore,
                              textAlign: TextAlign.center,
                              style: outlinedText(
                                18,
                                color: HookItColors.panel,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A picture of the world with its name and progress.
class _WorldCard extends StatelessWidget {
  const _WorldCard({
    required this.world,
    required this.unlocked,
    required this.stars,
    super.key,
  });

  final WorldEntry world;
  final bool unlocked;
  final int stars;

  static const double _height = 168;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = WorldTheme.byName(world.theme) ?? WorldTheme.workshop;
    final open = unlocked ? () => context.push(Routes.world(world.id)) : null;
    return Semantics(
      button: true,
      enabled: unlocked,
      child: GestureDetector(
        onTap: open,
        child: Container(
          constraints: const BoxConstraints(minHeight: _height),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: HookItColors.panelEdge, width: 5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
            image: DecorationImage(
              image: ResizeImage(AssetImage(UiArt.room(theme)), width: 720),
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.55),
              colorFilter: unlocked
                  ? null
                  : const ColorFilter.mode(
                      Color(0xB3181018),
                      BlendMode.srcATop,
                    ),
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00100804), Color(0xD9100804)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 64, 14, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(world.name, style: outlinedText(30)),
                        Text(
                          unlocked
                              ? l10n.worldLevelCount(world.levels.length)
                              : l10n.worldUnlockRequirement(world.unlockStars),
                          style: outlinedText(16, color: HookItColors.panel),
                        ),
                        if (unlocked)
                          Row(
                            spacing: 4,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: HookItColors.gold,
                                size: 20,
                              ),
                              Text(
                                l10n.worldStars(stars, world.levels.length * 3),
                                style: outlinedText(16),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  DecoratedBox(
                    decoration: paintedFace(
                      unlocked ? HookItColors.green : HookItColors.slate,
                      null,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        unlocked ? Icons.play_arrow_rounded : Icons.lock,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(l10n.levelsLoadFailed),
          GameButton(label: l10n.retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
