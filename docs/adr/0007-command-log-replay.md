# ADR-0007: Inputs as tick-stamped commands

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
We need hints, regression tests that catch physics changes breaking levels, and (later) daily challenge verification. With a deterministic simulation (ADR-0004), recording inputs is enough to reproduce a whole attempt.

## Decision
- Gestures are turned into `GameCommand`s (fire, release, reelStart, reelStop) stamped with the **next tick** and queued.
- Live play and replay go through the same command queue.
- Each level ships with a recorded `solution.json`. CI replays every solution headlessly and asserts a win.
- A fuzz tool jitters timings and angles to measure how robust a solution is.

## Consequences
- ✅ Hints come from real solutions; any regression in level solvability is caught automatically.
- ✅ Bug reports can include a command log for exact reproduction.
- ⚠️ Intended tuning changes need solutions re-recorded (by design; the diff makes the impact visible).
- ⚠️ A one-tick input delay (about 16 ms), which players won't notice.

## Alternatives considered
| Option | Why not |
|---|---|
| Hand-written hint text per level | Doesn't scale; doesn't prove the level is solvable |
| Snapshot-based tests (positions) | Brittle across architectures; outcome checks are enough |
