import 'package:hook_it/app/theme.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The hold-to-reel button; dimmed and inert when [enabled] is `false`.
class ReelButton extends StatefulWidget {
  /// Creates the button.
  const ReelButton({
    required this.enabled,
    required this.onPressed,
    required this.onReleased,
    this.beckons = false,
    super.key,
  });

  /// Whether there is a rope to reel.
  final bool enabled;

  /// Whether to pulse, because the tutorial asks for it.
  final bool beckons;

  /// Called when a finger goes down on the button.
  final VoidCallback onPressed;

  /// Called when the finger lifts or the touch is cancelled.
  final VoidCallback onReleased;

  @override
  State<ReelButton> createState() => _ReelButtonState();
}

class _ReelButtonState extends State<ReelButton>
    with SingleTickerProviderStateMixin {
  static const _disabledOpacity = 0.45;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  bool _down = false;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(ReelButton old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  void _syncPulse() {
    final on = widget.beckons && widget.enabled;
    if (on && !_pulse.isAnimating) _pulse.repeat(reverse: true).ignore();
    if (!on && _pulse.isAnimating) _pulse.reset();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _press() {
    setState(() => _down = true);
    widget.onPressed();
  }

  void _release() {
    setState(() => _down = false);
    widget.onReleased();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : _disabledOpacity,
        child: Listener(
          onPointerDown: enabled ? (_) => _press() : null,
          onPointerUp: enabled ? (_) => _release() : null,
          onPointerCancel: enabled ? (_) => _release() : null,
          child: ScaleTransition(
            scale: Tween<double>(begin: 1, end: 1.18).animate(_pulse),
            child: AnimatedScale(
              scale: _down && enabled ? 0.92 : 1,
              duration: const Duration(milliseconds: 80),
              child: Container(
                width: HookItSizes.reelButton,
                height: HookItSizes.reelButton,
                alignment: Alignment.center,
                decoration: paintedFace(
                  enabled ? HookItColors.green : HookItColors.slate,
                  null,
                  shape: BoxShape.circle,
                ),
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.keyboard_double_arrow_up_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                        Text(
                          AppLocalizations.of(context).hudReel,
                          style: outlinedText(22),
                        ),
                      ],
                    ),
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
