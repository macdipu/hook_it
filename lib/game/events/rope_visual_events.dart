import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';

/// The visual events of one rope [transition] in [tick], in order.
///
/// A pure reading of the transition's effects (ADR-0018):
///
/// * [SpawnHook] gives [HookFired].
/// * [CreateJoint] gives [HookAttached] from `firing`, otherwise
///   [RopeRetargeted].
/// * [DestroyJoint] with no new joint gives [RopeCut] when the snap sound
///   plays ([kSfxSnap]), otherwise [RopeReleased].
/// * [DespawnHook] with no joint change gives [ShotMissed].
List<VisualEvent> ropeVisualEvents(RopeTransition transition, int tick) {
  final from = transition.from;
  final effects = transition.effects;
  final creates = effects.whereType<CreateJoint>().firstOrNull;
  final destroys = effects.any((e) => e is DestroyJoint);
  final despawns = effects.any((e) => e is DespawnHook);
  final snaps = effects.any((e) => e is PlaySfx && e.key == kSfxSnap);
  final rope = switch ((creates, destroys, despawns)) {
    (CreateJoint(:final endA, :final endB), _, _)
        when from.phase == RopePhase.firing =>
      HookAttached(tick, endA, endB),
    (CreateJoint(:final endA, :final endB), _, _) => RopeRetargeted(
      tick,
      endA,
      endB,
      previousEndA: from.endA,
      previousEndB: from.endB,
    ),
    (null, true, _) when snaps => RopeCut(tick, from.endA, from.endB),
    (null, true, _) => RopeReleased(tick, from.endA, from.endB),
    (null, false, true) => ShotMissed(tick),
    (null, false, false) => null,
  };
  return [
    for (final effect in effects)
      if (effect case SpawnHook(:final angleRad)) HookFired(tick, angleRad),
    ?rope,
  ];
}
