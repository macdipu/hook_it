# ADR-0013: Hook projectile resolved by raycast, not a physics body

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
A hook that is a real physics body can tunnel through thin objects at high speed, bounce off things in odd ways, push payloads before it attaches, and adds contact noise.

## Decision
- The hook is a logical projectile. Each tick, it sweeps a raycast over the distance it travels that tick (`kHookSpeed × kFixedDt`) against `PAYLOAD | ANCHOR | HANDLE | SOLID`.
- On the first hit: payload, anchor or handle → attach; solid → miss.
- **Aim assist:** if the ray passes within `kAnchorAssistRadius` of an anchor (or `kPayloadAssistRadius` of a payload), it snaps. This is computed the same way in the aim preview and in the simulation.
- On a payload, the rope attaches at the centre of mass.

## Consequences
- ✅ No tunnelling or unwanted pushes; the aim preview matches the real result exactly.
- ✅ Cheap.
- ⚠️ The hook doesn't fall under gravity (it flies straight). This is intended: it's more readable.

## Alternatives considered
| Option | Why not |
|---|---|
| Bullet physics body | Pushes and bounces; non-obvious results |
| Instant hit (no travel) | Loses the satisfying "thwip" and the small timing element |
