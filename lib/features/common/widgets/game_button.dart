import 'package:hook_it/app/feedback_host.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:material_ui/material_ui.dart';

/// A chunky painted button that sinks when pressed.
///
/// With a [label] it is a pill; with only an [icon] it is a round tool
/// button whose [tooltip] names it.
class GameButton extends StatefulWidget {
  /// Creates a labelled button.
  const GameButton({
    required String this.label,
    required this.onPressed,
    this.icon,
    this.color = HookItColors.orange,
    this.height = 56,
    this.fontSize = 22,
    super.key,
  }) : tooltip = null;

  /// Creates a round icon button.
  const GameButton.icon({
    required IconData this.icon,
    required String this.tooltip,
    required this.onPressed,
    this.color = HookItColors.slate,
    this.height = HookItSizes.minTapTarget,
    super.key,
  }) : label = null,
       fontSize = 0;

  /// The text, or `null` for an icon button.
  final String? label;

  /// The icon before the text, or on its own.
  final IconData? icon;

  /// Names an icon button.
  final String? tooltip;

  /// Called on tap; `null` disables the button.
  final VoidCallback? onPressed;

  /// The paint.
  final Color color;

  /// The smallest height.
  final double height;

  /// The text size.
  final double fontSize;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  static const _lip = 5.0;

  bool _down = false;

  void _tapped() {
    context.feedback
      ..play(Sfx.tap)
      ..pulse(HapticPulse.light);
    widget.onPressed?.call();
  }

  void _press({required bool down}) {
    if (widget.onPressed == null || _down == down) return;
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final color = enabled ? widget.color : HookItColors.spent;
    final label = widget.label;
    final icon = widget.icon;
    final radius = BorderRadius.circular(label == null ? widget.height : 20);
    final face = Container(
      constraints: BoxConstraints(
        minHeight: widget.height,
        minWidth: widget.height,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: label == null ? 0 : 20,
        vertical: label == null ? 0 : 8,
      ),
      decoration: paintedFace(color, radius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          if (icon != null)
            Icon(
              icon,
              color: Colors.white,
              size: label == null
                  ? widget.height * 0.56
                  : widget.fontSize * 1.3,
            ),
          if (label != null)
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: outlinedText(widget.fontSize),
              ),
            ),
        ],
      ),
    );
    final button = Semantics(
      button: true,
      enabled: enabled,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => _press(down: true),
        onTapUp: (_) => _press(down: false),
        onTapCancel: () => _press(down: false),
        onTap: enabled ? _tapped : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _shade(color, 0.6),
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: _down ? _lip : 0,
              bottom: _down ? 0 : _lip,
            ),
            child: face,
          ),
        ),
      ),
    );
    final tooltip = widget.tooltip;
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

Color _shade(Color c, double k) =>
    Color.from(alpha: c.a, red: c.r * k, green: c.g * k, blue: c.b * k);

/// Glossy paint in [color], shared by buttons and the Reel button.
BoxDecoration paintedFace(
  Color color,
  BorderRadius? radius, {
  BoxShape shape = BoxShape.rectangle,
}) => BoxDecoration(
  borderRadius: radius,
  shape: shape,
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.lerp(color, Colors.white, 0.28)!, color],
  ),
  border: Border.all(color: Color.lerp(color, Colors.white, 0.5)!, width: 2),
);

/// White display text with a soft dark edge, readable on any paint.
TextStyle outlinedText(double size, {Color color = Colors.white}) => TextStyle(
  fontFamily: HookItFonts.display,
  fontSize: size,
  color: color,
  letterSpacing: 0.5,
  shadows: const [
    Shadow(color: Color(0x99000000), offset: Offset(0, 1.5), blurRadius: 1.5),
  ],
);
