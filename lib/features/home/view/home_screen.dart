import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Home screen: Play, Shop, Settings and the coin balance over the key art.
class HomeScreen extends StatelessWidget {
  /// Creates the screen.
  const HomeScreen({this.debugTools = false, super.key});

  /// Shows the debug entry points (DEBUG_TOOLS builds only).
  final bool debugTools;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.home,
        veil: const [
          Color(0x99100804),
          Color(0x00100804),
          Color(0x00100804),
          Color(0xE6100804),
        ],
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: HookItSizes.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: _Coins(),
                    ),
                    const SizedBox(height: 8),
                    const Flexible(child: FittedBox(child: _Logo())),
                    const Spacer(flex: 6),
                    Text(
                      l10n.homeTagline,
                      textAlign: TextAlign.center,
                      style: outlinedText(18, color: HookItColors.panel),
                    ),
                    const SizedBox(height: 12),
                    GameButton(
                      key: const Key('home_play'),
                      label: l10n.homePlay,
                      icon: Icons.play_arrow_rounded,
                      height: 76,
                      fontSize: 34,
                      onPressed: () => context.push(Routes.worlds),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: GameButton(
                            key: const Key('home_shop'),
                            label: l10n.homeShop,
                            color: HookItColors.teal,
                            fontSize: 18,
                            onPressed: () => ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(l10n.shopComingSoon)),
                              ),
                          ),
                        ),
                        Expanded(
                          child: GameButton(
                            key: const Key('home_settings'),
                            label: l10n.homeSettings,
                            color: HookItColors.slate,
                            fontSize: 18,
                            onPressed: () => context.push(Routes.settings),
                          ),
                        ),
                      ],
                    ),
                    if (debugTools)
                      TextButton(
                        key: const Key('home_sandbox'),
                        onPressed: () => context.push(Routes.sandbox),
                        child: Text(l10n.homeSandbox),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The title in thick painted letters.
class _Logo extends StatelessWidget {
  const _Logo();

  static const _size = 92.0;

  @override
  Widget build(BuildContext context) {
    final title = AppLocalizations.of(context).appTitle;
    TextStyle style(Paint paint) => TextStyle(
      fontFamily: HookItFonts.display,
      fontSize: _size,
      height: 1.1,
      foreground: paint,
    );
    return Transform.rotate(
      angle: -0.05,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Text(
              title,
              style: style(
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeJoin = StrokeJoin.round
                  ..strokeWidth = 16
                  ..color = const Color(0xFF3A1D0A),
              ),
            ),
          ),
          Text(
            title,
            key: const Key('home_title'),
            style: style(
              Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFE27A), Color(0xFFFF8A1F)],
                ).createShader(const Rect.fromLTWH(0, 16, 1, _size * 0.8)),
            ),
          ),
        ],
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
      child: GameChip(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            const Icon(Icons.monetization_on, color: HookItColors.gold),
            Text(
              '$coins',
              key: const Key('home_coins'),
              style: outlinedText(18),
            ),
          ],
        ),
      ),
    );
  }
}
