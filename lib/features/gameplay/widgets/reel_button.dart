import 'package:hook_it/app/theme.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The hold-to-reel button; dimmed and inert when [enabled] is `false`.
class ReelButton extends StatelessWidget {
  /// Creates the button.
  const ReelButton({
    required this.enabled,
    required this.onPressed,
    required this.onReleased,
    super.key,
  });

  /// Whether there is a rope to reel.
  final bool enabled;

  /// Called when a finger goes down on the button.
  final VoidCallback onPressed;

  /// Called when the finger lifts or the touch is cancelled.
  final VoidCallback onReleased;

  static const _disabledOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : _disabledOpacity,
        child: Listener(
          onPointerDown: enabled ? (_) => onPressed() : null,
          onPointerUp: enabled ? (_) => onReleased() : null,
          onPointerCancel: enabled ? (_) => onReleased() : null,
          child: Container(
            width: HookItSizes.reelButton,
            height: HookItSizes.reelButton,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  AppLocalizations.of(context).hudReel,
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.bold,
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
