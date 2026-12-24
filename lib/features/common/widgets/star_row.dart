import 'package:hook_it/app/theme.dart';
import 'package:hook_it/core/constants/economy_constants.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// [stars] out of three, filled in gold.
///
/// With [animate], earned stars pop in one at a time; reduce motion turns
/// that off by passing `false`.
class StarRow extends StatelessWidget {
  /// Creates the row.
  const StarRow({
    required this.stars,
    this.size = 20,
    this.animate = false,
    super.key,
  });

  /// Stars earned, 0–3.
  final int stars;

  /// Icon size.
  final double size;

  /// Whether the stars animate in.
  final bool animate;

  static const _starDelay = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).starsLabel(stars),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < kMaxStars; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: animate && i < stars ? 0 : 1, end: 1),
              duration: animate ? _starDelay * (i + 1) : Duration.zero,
              curve: Curves.elasticOut,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                key: Key('star_$i'),
                size: size,
                color: i < stars ? HookItColors.gold : HookItColors.spent,
                shadows: [
                  if (i < stars)
                    const Shadow(
                      color: Color(0xFF7A4300),
                      offset: Offset(0, 1.5),
                      blurRadius: 2,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
