import 'package:hook_it/app/theme.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The top row of a menu: a round back button, the title and [trailing].
class GameMenuBar extends StatelessWidget {
  /// Creates the bar.
  const GameMenuBar({required this.title, this.trailing, super.key});

  /// The screen's name.
  final String title;

  /// Something at the end of the row, such as a counter.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: Row(
      spacing: 12,
      children: [
        if (Navigator.of(context).canPop())
          GameButton.icon(
            icon: Icons.arrow_back_rounded,
            tooltip: AppLocalizations.of(context).back,
            color: HookItColors.orange,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: outlinedText(28),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
