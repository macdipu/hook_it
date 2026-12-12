# ADR-0006: Data-driven JSON levels with a debug editor

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
Launch needs 60 levels and the full game 200+ (ADR-0016). Hand-coding levels in Dart is slow and needs a rebuild for every tweak. Writing JSON by hand without visual feedback is error-prone.

## Decision
- Levels are **versioned JSON assets** (schema in 05-level-format-spec.md), validated at load time and in CI.
- A **debug-only in-game editor** (`DEBUG_TOOLS=true`) lets you place and edit entities on a grid and export JSON.
- Each level is committed together with a brief and a recorded solution.

## Consequences
- ✅ Fast iteration; the editor and the game use the same factory code, so what you see is what ships.
- ✅ Levels can later be loaded remotely (daily challenge, live updates).
- ⚠️ The editor costs about 3–4 days of work in M4. That pays off before level 10.
- ⚠️ The schema needs migrations when it changes.

## Alternatives considered
| Option | Why not |
|---|---|
| Tiled (.tmx) | Tile-oriented; weak support for joints, paths and links; needs a converter anyway |
| Levels in Dart code | Slow iteration; can't validate or replay as data |
| External web editor | More work than an in-game editor for a solo dev |
