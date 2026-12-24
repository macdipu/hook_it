import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The player's coin balance.
class CoinChip extends StatelessWidget {
  /// Creates the chip; [textKey] finds the number.
  const CoinChip({this.textKey, super.key});

  /// The key of the number.
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final coins = context.select<WalletCubit, int>((c) => c.state.coins);
    return Semantics(
      label: AppLocalizations.of(context).coinsLabel(coins),
      excludeSemantics: true,
      child: GameChip(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            const Icon(Icons.monetization_on, color: HookItColors.gold),
            Text('$coins', key: textKey, style: outlinedText(18)),
          ],
        ),
      ),
    );
  }
}
