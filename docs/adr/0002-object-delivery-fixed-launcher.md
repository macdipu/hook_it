# ADR-0002: Object delivery with a fixed launcher

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The concept doc left three questions open: what the player controls (an object, a swinging character, or both), how the hook works (fixed launcher, free shooting, or a movable launcher), and the art direction.

## Decision
- The player delivers **objects**. There is no player-controlled swinging character.
- The hook comes from a **fixed launcher** that only rotates. Its position is set per level.
- **Art:** a cute character (Hookie) on the launcher, with mechanical props in the world.

## Consequences
- ✅ Levels are fixed puzzles with clear solutions, so move-based stars make sense.
- ✅ Simpler MVP: no character physics, no platformer controls, no character fail states.
- ✅ The launcher character adds personality without being part of the physics.
- ⚠️ Less moment-to-moment action than a swinging-character game. Timing (release) and mechanisms provide the variety.
- Follow-up: a "Hookie swings" spin-off mode could be explored post-launch with the same rope code.

## Alternatives considered
| Option | Why not |
|---|---|
| Swinging character (Stickman Hook style) | Action/reflex genre; levels are harder to design as puzzles; crowded market |
| Free-shooting / movable launcher | Too many possible solutions; move limits stop meaning anything; harder to design |
