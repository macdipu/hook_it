# ADR-0018: Read-only visual event channel from the tick to visual components

- **Status:** Accepted
- **Date:** 2026-12-20
- **Deciders:** WP R

## Context
Visual effects (WP P) need to know what happened in a fixed tick: a fire
(launcher recoil and steam), a rope tied to or let go of an anchor (anchor
glow, spin on attach), a gear collected. They used to poll game state each
frame (`FxProbe`): the launcher compared the move count with last frame's,
anchors read the rope state. Polling misses what a frame cannot see (two
changes inside one frame cancel out), couples effects to rules internals,
and grows a new probe per effect.

The existing `GameEvent`s go to the app layer (`GameplayBloc`, ADR-0014);
they are coarse (`MoveMade`, `RopeChanged(phase)`) and must not be read by
Flame components that sit next to physics (AGENTS.md rule 5).

Hard constraints: no world changes in contact callbacks (rule 3), the
simulation must stay deterministic and replays byte-for-byte identical
(ADR-0004, ADR-0007), and the channel must cost nothing in headless replays.

## Decision
`SimulationRules` owns a `VisualEventBus` (`lib/game/events/`) and records
immutable `VisualEvent`s (sealed, each with its tick) during a tick:
`HookFired(angle)`, `HookAttached(endA, endB)`, `RopeRetargeted(endA, endB,
previous ends)`, `RopeReleased`, `RopeCut`, `ShotMissed`, `GearPickedUp(id)`.
Rope events are a pure reading of each `RopeTransition`'s effects
(`ropeVisualEvents`); gear events come from the world tick report.

The bus flushes once, at the end of `postStep`, after the world rules, the
rope-cut check and the win check. Delivery is a **synchronous listener
list**, in record order. Components opt in with the `ListensToVisualEvents`
mixin, which subscribes when mounted in a `LevelWorld` run by
`SimulationRules` and unsubscribes on removal.

The channel is one-way: nothing in `SimulationRules` or the world reads it
back. With no listeners (`Replayer`, fuzzing, headless tests) `record` keeps
nothing and the transition-to-event mapping is skipped. Listeners must be
visual only: start timers, add cosmetic components; never touch a body or
the rules.

`FxProbe` keeps only what is not an event: the aim line's snap target
(it follows the finger between ticks) and `reduceMotion`.

## Consequences
- Positive: effects react to exactly what happened, once, with its tick;
  no per-frame polling of rules state; one place to add new effects
  (audio cues can listen to the same bus). Replays are unaffected (a test
  plays every solution with and without a listener and compares state).
- Negative / costs: listeners run inside `LevelWorld.update` (end of the
  tick), so a misbehaving listener could in principle touch the world;
  this is guarded by review and the mixin's doc, not by the type system.
- Follow-ups: route `PlaySfx` effects to audio through the same bus when
  audio lands; docs/03 (§2.2, §4) and docs/08 (§6) describe the channel.

## Alternatives considered
| Option | Why not |
|---|---|
| Keep polling (`FxProbe`) | Misses changes inside one frame; one probe per effect; couples fx to rules internals. |
| Reuse `GameEvent` / `GameplayBloc` via flame_bloc | Too coarse (no ends, no angle); routes physics-adjacent components through bloc state (rule 5); async. |
| Broadcast `Stream` read in `update` | Async delivery lands a microtask later, after the frame; needs pumping in `testWithGame`; subscriptions must be cancelled; no gain over a list. |
| Emit immediately at each transition | Listeners would run mid-tick (before the physics step, before cuts and the win check); flushing at the end of `postStep` gives a settled view. |
