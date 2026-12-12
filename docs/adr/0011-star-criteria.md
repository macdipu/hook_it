# ADR-0011: Star criteria — completion, gears, moves (no time)

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The concept suggested a time or move limit as the three-star condition. A time limit works against careful thinking, punishes slower players, and leads to frantic retries, which goes against the "clever, not lucky" pillar.

## Decision
★ = complete · ★★ = all gears (automatic if the level has none) · ★★★ = moves ≤ `maxMoves`.
A move is one fire command. Releasing and reeling are free.
Time is only used in the Time Attack mode.

## Consequences
- ✅ Rewards efficient, elegant solutions.
- ✅ Easy to explain on the Level Complete screen.
- ⚠️ `maxMoves` must allow robust solutions; the solution fuzzer (ADR-0007) checks this.

## Alternatives considered
| Option | Why not |
|---|---|
| Time-based star | Conflicts with puzzle thinking |
| Precision-based star (land in the centre) | Depends on luck |
