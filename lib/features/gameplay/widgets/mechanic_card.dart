import 'dart:math' as math;

import 'package:hook_it/app/theme.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/levels/mechanic.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a mechanic the first time the player meets it: a ring round it in
/// the level, its name and what it does (docs/06-controls-and-ux.md §5).
///
/// Lies over a play field of [world] metres, fitted and centred like the
/// game's camera, and takes every touch until it is dismissed.
class MechanicCard extends StatelessWidget {
  /// Creates the card for [spot].
  const MechanicCard({
    required this.spot,
    required this.world,
    required this.onDone,
    super.key,
  });

  /// The mechanic and where it is.
  final MechanicSpot spot;

  /// The size of the level.
  final WorldBounds world;

  /// Called when the player has read it.
  final VoidCallback onDone;

  static const _ring = 1.25;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = spot.mechanic.name;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = math.min(
          box.maxWidth / world.width,
          box.maxHeight / world.height,
        );
        final at = Offset(
          box.maxWidth / 2 + (spot.at.x - world.width / 2) * scale,
          box.maxHeight / 2 + (spot.at.y - world.height / 2) * scale,
        );
        // The card goes to the half the mechanic is not in.
        final below = at.dy < box.maxHeight / 2;
        return GestureDetector(
          key: Key('mechanic_$name'),
          behavior: HitTestBehavior.opaque,
          onTap: onDone,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => CustomPaint(
              painter: _Spotlight(at, _ring * scale * (2.6 - 1.6 * t), t),
              child: Opacity(opacity: t, child: child),
            ),
            child: SafeArea(
              child: Align(
                alignment: Alignment(0, below ? 0.62 : -0.62),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: GamePanel(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.mechanicNew,
                            style: const TextStyle(
                              fontFamily: HookItFonts.display,
                              fontSize: 18,
                              color: Color(0xFFC96A12),
                            ),
                          ),
                          Row(
                            spacing: 12,
                            children: [
                              Image.asset(
                                UiArt.icon('hookie'),
                                width: 72,
                                height: 72,
                                excludeFromSemantics: true,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 2,
                                  children: [
                                    Text(
                                      l10n.mechanicName(name),
                                      style: const TextStyle(
                                        fontFamily: HookItFonts.display,
                                        fontSize: 24,
                                      ),
                                    ),
                                    Text(
                                      l10n.mechanicHint(name),
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          GameButton(
                            key: const Key('mechanic_ok'),
                            label: l10n.mechanicOk,
                            color: HookItColors.green,
                            fontSize: 20,
                            onPressed: onDone,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Dims the level except for a round window.
class _Spotlight extends CustomPainter {
  const _Spotlight(this.centre, this.radius, this.strength);

  final Offset centre;
  final double radius;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Rect.fromCircle(center: centre, radius: radius);
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(hole),
        Paint()..color = Color.fromRGBO(16, 8, 4, 0.66 * strength),
      )
      ..drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = HookItColors.gold.withValues(alpha: strength),
      );
  }

  @override
  bool shouldRepaint(_Spotlight old) =>
      old.centre != centre || old.radius != radius || old.strength != strength;
}
