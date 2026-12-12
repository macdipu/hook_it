import 'package:hook_it/features/common/widgets/star_row.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One level in the level grid: its number and best stars, or a lock.
class LevelTile extends StatelessWidget {
  /// Creates the tile.
  const LevelTile({
    required this.number,
    required this.stars,
    required this.unlocked,
    required this.onTap,
    super.key,
  });

  /// The 1-based level number in its world.
  final int number;

  /// Best stars so far.
  final int stars;

  /// Whether the level can be played.
  final bool unlocked;

  /// Opens the level.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      enabled: unlocked,
      label: unlocked
          ? l10n.levelTileLabel(number)
          : l10n.levelTileLocked(number),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: unlocked ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (unlocked)
                    Text(
                      '$number',
                      style: Theme.of(context).textTheme.headlineSmall,
                    )
                  else
                    const Icon(Icons.lock, key: Key('level_locked')),
                  StarRow(stars: unlocked ? stars : 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
