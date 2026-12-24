import 'package:hook_it/app/theme.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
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
    this.isNext = false,
    super.key,
  });

  /// The 1-based level number in its world.
  final int number;

  /// Best stars so far.
  final int stars;

  /// Whether the level can be played.
  final bool unlocked;

  /// Whether this is the level to play next.
  final bool isNext;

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
      child: GestureDetector(
        onTap: unlocked ? onTap : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF3A2212),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              if (isNext)
                const BoxShadow(
                  color: HookItColors.gold,
                  blurRadius: 16,
                  spreadRadius: 2,
                )
              else
                const BoxShadow(
                  color: Color(0x80000000),
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: DecoratedBox(
              decoration: paintedFace(switch ((unlocked, isNext, stars)) {
                (false, _, _) => const Color(0xFF5B4A3E),
                (_, true, _) => HookItColors.orange,
                (_, _, 0) => HookItColors.slate,
                _ => HookItColors.teal,
              }, BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unlocked)
                        Text('$number', style: outlinedText(38))
                      else
                        const Icon(
                          Icons.lock,
                          key: Key('level_locked'),
                          size: 38,
                          color: Color(0xFFBFAE9E),
                        ),
                      StarRow(stars: unlocked ? stars : 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
