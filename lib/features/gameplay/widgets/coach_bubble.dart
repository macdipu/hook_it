import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:material_ui/material_ui.dart';

/// Hookie saying what to do next; see `Coach`.
class CoachBubble extends StatelessWidget {
  /// Creates the bubble.
  const CoachBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, 0.5),
        child: BlocSelector<GameplayBloc, GameplayState, CoachTip?>(
          selector: (s) => s.started ? s.coach : null,
          builder: (context, tip) {
            final text = tip == null
                ? null
                : coachText(AppLocalizations.of(context), tip.text);
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: text == null
                  ? const SizedBox.shrink()
                  : _Bubble(key: ValueKey(text), text: text),
            );
          },
        ),
      ),
    );
  }
}

/// The text of a tutorial localisation [key]; unknown keys show nothing.
String? coachText(AppLocalizations l10n, String key) => switch (key) {
  'tutAimBall' => l10n.tutAimBall,
  'tutAimBox' => l10n.tutAimBox,
  'tutLetGo' => l10n.tutLetGo,
  'tutReel' => l10n.tutReel,
  'tutAimRing' => l10n.tutAimRing,
  'tutDrop' => l10n.tutDrop,
  'tutSwing' => l10n.tutSwing,
  'stuck' => l10n.coachStuck,
  _ => null,
};

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DecoratedBox(
        key: const Key('coach_bubble'),
        decoration: BoxDecoration(
          color: HookItColors.panel,
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: HookItColors.orange, width: 4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 20, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Image.asset(
                UiArt.icon('hookie'),
                width: 56,
                height: 56,
                excludeFromSemantics: true,
              ),
              Flexible(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontFamily: HookItFonts.display,
                    fontSize: 22,
                    color: HookItColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
