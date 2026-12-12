# ADR-0016: Content scale — 60 levels at launch, 200+ planned

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The game needs many levels. A 30-level MVP is too thin for a commercial puzzle game: players finish it in an evening and churn. Handmade levels are expensive, though, so production must scale.

## Decision
- **Launch: 60 levels** in 3 worlds × 20 (two 10-level cycles per world, each ending in a boss).
- **Year-one target: 200+ levels** across 8 worlds, plus a Daily Challenge.
- **Production tools** to reach about 4–6 finished levels per working day:
  1. In-game level editor (ADR-0006), with **prefabs** (saved groups such as "lever + gate", "swing arc + spikes").
  2. **Variants:** a level can declare `"basedOn": "w1_007"` plus overrides (mirrored, moved hazards, extra gears, different payload), so one tested design becomes 2–3 levels at different difficulties.
  3. **Solver-assisted validation:** a headless brute-force solver tries angle/timing grids to find unintended shortcuts and confirm solvability. It's a dev tool only, run nightly.
  4. Replay + fuzz CI (ADR-0007) for every level.
- **Live content:** new worlds ship as Play Asset Delivery packs, and level JSON for events can be downloaded (post-launch).

## Consequences
- ✅ Enough content for retention; a pipeline that scales past launch.
- ⚠️ Launch slips by about 4–5 weeks versus the 30-level plan (see 11-roadmap.md).
- ⚠️ Variants must still feel fresh. At most 25% of levels in a world may be variants.

## Alternatives considered
| Option | Why not |
|---|---|
| 30 handmade levels | Too little content |
| Procedurally generated levels | Physics puzzles generated this way are often unsolvable or dull; only usable for daily-challenge *candidates* that a designer then approves |
