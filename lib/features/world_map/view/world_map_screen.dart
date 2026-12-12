import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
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
      appBar: AppBar(
        title: Text(l10n.worldMapTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Row(
              spacing: 4,
              children: [
                const Icon(Icons.star_rounded, color: HookItColors.gold),
                Text('${state.totalStars}', key: const Key('total_stars')),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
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
                    _WorldTile(
                      world: world,
                      unlocked: state.isWorldUnlocked(world),
                    ),
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _WorldTile extends StatelessWidget {
  const _WorldTile({required this.world, required this.unlocked});

  final WorldEntry world;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      key: Key('world_${world.id}'),
      child: ListTile(
        minTileHeight: HookItSizes.minTapTarget,
        enabled: unlocked,
        leading: Icon(unlocked ? Icons.public : Icons.lock),
        title: Text(world.name),
        subtitle: Text(
          unlocked
              ? l10n.worldLevelCount(world.levels.length)
              : l10n.worldUnlockRequirement(world.unlockStars),
        ),
        onTap: unlocked ? () => context.push(Routes.world(world.id)) : null,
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
          FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
