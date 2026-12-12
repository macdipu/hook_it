# ADR-0004: Fixed timestep and deterministic simulation

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
Physics stepped with a variable frame `dt` gives different results on 60 Hz vs 120 Hz screens and under frame drops. In a puzzle game, a solution that works on one phone and fails on another breaks trust. Fairness of stars, hints, the daily challenge and replay tests all depend on reproducible results.

## Decision
- Step physics at a fixed **1/60 s** using an accumulator, with at most 5 steps per frame.
- Apply all gameplay rules (commands, reel, movers, hazards, win checks) inside the fixed tick.
- Scripted movers are functions of the tick number.
- No randomness in gameplay; entity creation and contact processing happen in a deterministic order.
- Rendering may interpolate with `alpha` and use variable `dt` for visuals only.

## Consequences
- ✅ Reproducible attempts, replay-based tests, solution-based hints and a fair daily challenge.
- ✅ Slow-motion and single-step debugging come almost for free.
- ⚠️ We must override the default `Forge2DWorld.update` stepping. This is a maintenance point when upgrading.
- ⚠️ Floating-point results may differ across CPU architectures. Replay checks compare outcomes (won within N ticks), not exact positions.

## Alternatives considered
| Option | Why not |
|---|---|
| Variable dt | Non-deterministic; unfair |
| Fixed 120 Hz | Twice the CPU cost; not needed for this object scale |
| Lockstep integer physics | Overkill; not supported by Forge2D |
