import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/features/common/widgets/menu_bar.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/level_select/widgets/level_tile.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The levels of one world with their best stars; a level unlocks when the
/// one before it is completed.
class LevelSelectScreen extends StatelessWidget {
  /// Creates the screen for [worldId].
  const LevelSelectScreen({required this.worldId, super.key});

  /// The world to show.
  final String worldId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ProgressCubit>().state;
    final world = state.world(worldId);
    // The furthest level the player can open; it glows.
    final next = world?.levels.lastWhere(
      (id) => state.isLevelUnlocked(world, id),
      orElse: () => world.levels.first,
    );
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.room(
          resolveWorldTheme(
            levelId: '',
            worldId: worldId,
            manifest: state.manifest,
          ),
        ),
        veil: const [Color(0x66100804), Color(0x80100804)],
        child: SafeArea(
          child: Column(
            children: [
              GameMenuBar(title: world?.name ?? ''),
              Expanded(
                child: switch (world) {
                  null when state.manifest == null => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  null => Center(child: Text(l10n.worldNotFound)),
                  final world => GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: HookItSizes.levelTile,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                        ),
                    itemCount: world.levels.length,
                    itemBuilder: (context, i) {
                      final levelId = world.levels[i];
                      return LevelTile(
                        key: Key('level_$levelId'),
                        number: i + 1,
                        stars: state.resultFor(levelId)?.stars ?? 0,
                        unlocked: state.isLevelUnlocked(world, levelId),
                        isNext:
                            levelId == next && state.resultFor(levelId) == null,
                        onTap: () => context.push(Routes.play(levelId)),
                      );
                    },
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
