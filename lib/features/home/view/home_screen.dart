import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Home screen: Play, Shop, Settings and the coin balance.
class HomeScreen extends StatelessWidget {
  /// Creates the screen.
  const HomeScreen({this.debugTools = false, super.key});

  /// Shows the debug entry points (DEBUG_TOOLS builds only).
  final bool debugTools;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(padding: EdgeInsets.all(16), child: _Coins()),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: HookItSizes.maxContentWidth,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Text(
                        l10n.appTitle,
                        key: const Key('home_title'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        key: const Key('home_play'),
                        onPressed: () => context.push(Routes.worlds),
                        child: Text(l10n.homePlay),
                      ),
                      OutlinedButton(
                        key: const Key('home_shop'),
                        onPressed: () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(l10n.shopComingSoon)),
                          ),
                        child: Text(l10n.homeShop),
                      ),
                      OutlinedButton(
                        key: const Key('home_settings'),
                        onPressed: () => context.push(Routes.settings),
                        child: Text(l10n.homeSettings),
                      ),
                      if (debugTools)
                        OutlinedButton(
                          key: const Key('home_sandbox'),
                          onPressed: () => context.push(Routes.sandbox),
                          child: Text(l10n.homeSandbox),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Coins extends StatelessWidget {
  const _Coins();

  @override
  Widget build(BuildContext context) {
    final coins = context.select<WalletCubit, int>((c) => c.state.coins);
    return Semantics(
      label: AppLocalizations.of(context).coinsLabel(coins),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const Icon(Icons.monetization_on, color: HookItColors.gold),
          Text('$coins', key: const Key('home_coins')),
        ],
      ),
    );
  }
}
