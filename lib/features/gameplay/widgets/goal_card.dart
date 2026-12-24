import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/gameplay/bloc/gameplay_bloc.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:material_ui/material_ui.dart';

/// What to do in this level, shown until the first touch starts the clock
/// (docs/06-controls-and-ux.md §5).
///
/// It ignores touches: the one that dismisses it already aims or starts.
class GoalCard extends StatelessWidget {
  /// Creates the card.
  const GoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final level = context.read<GameplayBloc>().controller?.level;
    if (level == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final goals = goalsOf(level);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => CustomSingleChildLayout(
          delegate: _CentreAt(
            // The field is fitted and centred, like the game's camera.
            box.maxHeight / 2 +
                (centreFor(level) - level.world.height / 2) *
                    math.min(
                      box.maxWidth / level.world.width,
                      box.maxHeight / level.world.height,
                    ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              key: const Key('goal_card'),
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: GamePanel(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(
                          l10n.goalTitle,
                          style: const TextStyle(
                            fontFamily: HookItFonts.display,
                            fontSize: 18,
                            color: Color(0xFFC96A12),
                          ),
                        ),
                        for (final (payload, target) in goals)
                          _Goal(payload: payload, target: target),
                        _StarGoals(
                          moves: level.stars.maxMoves,
                          gears: level.gears.length,
                        ),
                      ],
                    ),
                  ),
                ),
                Text(l10n.goalStart, style: outlinedText(26)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Half the height of the card with its prompt, in level metres on a phone.
  static const _halfHeight = 3.4;

  /// The height (m) to centre the card at so it hides as little as possible
  /// of what it talks about: payloads count most, then targets, then the
  /// launcher and anchors. Prefers the middle.
  static double centreFor(LevelDefinition level) {
    final things = [
      for (final p in level.payloads) (p.position.y, 4),
      for (final t in level.targets) (t.position.y, 2),
      for (final a in level.anchors) (a.position.y, 1),
      (level.launcher.position.y, 1),
    ];
    final middle = level.world.height / 2;
    var best = middle;
    var least = double.infinity;
    for (final offset in const [0.0, 1.5, -1.5, 3.0, -3.0, 4.5, -4.5]) {
      final y = middle + offset;
      var hidden = offset.abs() * 0.01;
      for (final (at, weight) in things) {
        if ((at - y).abs() < _halfHeight) hidden += weight;
      }
      if (hidden < least) {
        least = hidden;
        best = y;
      }
    }
    return best;
  }

  /// The distinct payload → target pairs of [level], in file order.
  static List<(PayloadKind, TargetKind)> goalsOf(LevelDefinition level) {
    final targets = {for (final t in level.targets) t.id: t.kind};
    return {
      for (final d in level.deliveries)
        for (final p in level.payloads)
          if (p.id == d.payloadId || p.tags.contains(d.tag))
            if (targets[d.targetId] case final target?) (p.kind, target),
    }.toList();
  }
}

/// Centres its child on the line [y], kept on the screen.
class _CentreAt extends SingleChildLayoutDelegate {
  const _CentreAt(this.y);

  final double y;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (size.width - childSize.width) / 2,
    (y - childSize.height / 2).clamp(
      0,
      math.max(0, size.height - childSize.height),
    ),
  );

  @override
  bool shouldRelayout(_CentreAt old) => old.y != y;
}

/// The icon file of a payload.
String payloadIcon(PayloadKind kind) => UiArt.icon(switch (kind) {
  PayloadKind.rubberBall => 'rubber_ball',
  PayloadKind.ironBall => 'iron_ball',
  PayloadKind.woodBox => 'wood_box',
  PayloadKind.balloon => 'balloon',
  PayloadKind.boomBarrel => 'boom_barrel',
  PayloadKind.iceBlock => 'ice_block',
});

class _Goal extends StatelessWidget {
  const _Goal({required this.payload, required this.target});

  final PayloadKind payload;
  final TargetKind target;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Image.asset(payloadIcon(payload), width: 68, height: 68),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 36,
              color: Color(0xFFC96A12),
            ),
            Image.asset(
              UiArt.icon('target_${target.name}'),
              width: 76,
              height: 76,
            ),
          ],
        ),
      ),
      Text(
        AppLocalizations.of(context).goalLine(payload.name, target.name),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: HookItFonts.display,
          fontSize: 20,
          color: HookItColors.ink,
        ),
      ),
    ],
  );
}

/// One star for each of: delivering, the gears, few moves.
class _StarGoals extends StatelessWidget {
  const _StarGoals({required this.moves, required this.gears});

  final int moves;
  final int gears;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final text in [
          l10n.goalStarDeliver,
          if (gears > 0) l10n.goalStarGears(gears),
          l10n.goalStarMoves(moves),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 20,
                color: Color(0xFFF0A81E),
              ),
              Text(text, style: const TextStyle(fontSize: 14)),
            ],
          ),
      ],
    );
  }
}
