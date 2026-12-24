import 'package:hook_it/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A cream sign in a wooden frame; text inside is ink-coloured.
class GamePanel extends StatelessWidget {
  /// Creates a panel round [child].
  const GamePanel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  /// The content.
  final Widget child;

  /// Space inside the frame.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: HookItColors.panel,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: HookItColors.panelEdge, width: 5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            color: HookItColors.ink,
            fontWeight: FontWeight.w600,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A dark rounded chip: counters over pictures and the play field.
class GameChip extends StatelessWidget {
  /// Creates a chip round [child].
  const GameChip({required this.child, super.key});

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xB3201208),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x40FFFFFF)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: child,
    ),
  );
}
