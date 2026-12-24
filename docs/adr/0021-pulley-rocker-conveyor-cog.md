# ADR-0021: Pulley as a hidden rocker; conveyor by shape rebuild; cog as a kinematic wheel

- **Status:** Accepted
- **Date:** 2026-12-24
- **Deciders:** WP AN (conveyor sign: coordinator)

## Context
World 3 (Factory) needs three mechanisms (progress/TASKS.md, "World 3
(Factory), phase 1" contract):

- `pulley`: two platforms that only move vertically, B's displacement =
  −`ratio` × A's, A limited to ±`travel`, the heavier side sinks, still when
  unloaded or balanced. Box2D v3 has **no pulley joint**, and the binding
  does not report contact forces, so the load on a platform cannot be read.
- `conveyor`: `start` / `stop` / `toggle` links. forge2d 0.15.3 has **no
  setter** for a shape's tangent speed (only `ShapeDef.material`).
- `cog`: a kinematic toothed wheel whose angle is a pure function of its
  running ticks. A Box2D polygon has at most 8 vertices and must be convex.

The world may change only in fixed ticks and never in contact callbacks.

## Decision
1. **The pulley is a hidden rocker built from ordinary joints.** A shapeless
   body turns on a static pivot with one arm per platform, lengths `a` and
   `ratio × a`. Each platform slides on a vertical prismatic joint and is
   held by the pin at its arm's end through a horizontal slot (a wheel joint
   with its spring off). At rocker angle θ the pins are at `a·sin θ` and
   `−ratio·a·sin θ`, so the coupling is exact at every angle, not a
   small-angle approximation. `a = 2 × travel` keeps θ within ±30°.
   - Limits on the rocker and both rails stop everything at ±`travel`.
   - Platforms have `gravityScale` 0 and fixed rotation, so only payloads
     are load and the platforms never tilt.
   - The rail motor of A is a weak friction (`kPulleyHoldForce` 0.5 N).
     Above `kPulleyMaxSpeed` (1.5 m/s for the faster platform) it becomes a
     brake at that speed; `preStep` switches it back once the brake would
     have to drive the pulley. Without it an iron ball drops almost freely
     and throws the other payload off.
   - Platforms collide with payloads only (`kMaskPulleyPlatform`), so a wall
     beside a rail never jams them.
2. **The conveyor rebuilds its shape in `preStep`** of the tick after its
   state changed (`Shape.destroy`, then `createShape` with the new tangent
   speed). Box2D creates the new contacts before it solves that tick, so a
   payload on it does not drop, and destroying the old contact wakes it. A
   belt whose state never changes is never rebuilt.
3. **Positive conveyor `speed` now carries toward +x.** Box2D measures the
   tangent speed along the right-hand perpendicular of the normal, which
   with y down is −x on the top face, so the old code ran the wrong way. The
   component passes `-speed`. A never-linked belt at `speed` s is
   bit-identical to the old belt at −s (tested). No shipped level had one.
4. **The cog is one kinematic body**: a hub circle (75 % of the radius) and
   one convex 4-vertex trapezoid per tooth (3–24 teeth). `preStep` counts
   the running ticks and sets the angular velocity that lands on
   `speed × ticks / 60` after the step, so errors never add up.
5. **Validation:** L013 covers pulley and cog ranges; new warning L014 for
   tooth tips above 6 m/s (0.1 m per tick).

## Consequences
- Positive: the solver handles loads, impacts, stacks and sleeping with no
  special code and no estimate of the load. All of it is deterministic and
  runs in fixed ticks. Existing replays do not change.
- Negative / costs: joints are soft, so the coupling is not bit-exact within
  a tick: measured error < 1.1 cm in normal use, about 2.5 cm for a few
  ticks when an iron ball lands from 3.5 m, and < 1 mm at rest. A pulley is
  3 dynamic bodies and 5 joints (L012 counts 3). Platforms pass through
  solids, so levels must leave the travel clear. Load differences below
  0.5 N do not move a pulley (a rubber ball balances a wooden box; a balloon
  alone cannot lift a platform).
- A cog has unlimited force: a payload pinned between a tooth and a solid is
  squeezed and jitters. It did not tunnel in tests up to 360°/s at 1 m.
- Follow-ups: replace the shape rebuild if forge2d exposes
  `b2Shape_SetSurfaceMaterial`.

## Alternatives considered
| Option | Why not |
|---|---|
| Two free prismatic platforms, velocities projected onto the coupling each tick | The contacts push each platform separately within the tick, so a loaded pulley sags and is corrected every tick: it jitters, never sleeps and feels the wrong inertia |
| Kinematic platforms driven by the summed mass of the payloads touching them | Exact coupling, but wrong for payloads on a rope, stacks, impacts and payloads leaning on a wall; needs a hand-written dynamics model |
| Distance joints over a pulley point | One joint cannot couple two moving ends; Box2D v3 has no joint that sums two lengths |
| Moving the prismatic limits every tick to cap the speed | The limit lets the platform cover the whole tick's distance in the first sub-step, so speed spikes to 4× the cap |
| Two belt shapes swapped by filter | Changing a filter also rebuilds the contacts, and leaves a second shape for rays and queries to skip |
| Keep positive conveyor speed = −x | Contradicts the contract and docs; confusing for level design |
| Cog as one concave outline or a chain | Box2D polygons are convex with ≤ 8 vertices; chains are one-sided and have no inside |
