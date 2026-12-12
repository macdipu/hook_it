# ADR-0008: Physics rope via RopeJoint; visual Verlet rope

- **Status:** Accepted with amendment — the M1 spike found no `RopeJoint` in the pinned Box2D v3 backend; the physics rope is a limited `DistanceJoint` (see [ADR-0017](0017-box2d-v3-rope-distance-joint.md)). The visual Verlet rope stands.
- **Date:** 2026-12-12

## Context
The concept suggested distance joints for the rope. A plain distance joint holds a **fixed** distance, which behaves like a solid rod: the payload can't move closer to the launcher, and the rope never goes slack. A real rope only limits the **maximum** distance. Building the rope as a chain of small bodies looks good but jitters, is expensive, and stretches under heavy loads.

## Decision
- **Physics:** a single `RopeJoint` (maximum-length constraint) between the two rope-end bodies. Reeling lowers `maxLength` a little each tick.
- **Visual:** a separate 12–16 point Verlet chain pinned to the two ends, with its length tied to `maxLength`. It sags when slack and is straight when taut. It has no physical effect.
- **Fallback** if the pinned Forge2D version has no `RopeJoint`: use a `DistanceJoint` that is created when the rope is taut and destroyed when the distance drops below `maxLength − ε`, checked every tick. Wrap both in a `RopeController` interface so gameplay code doesn't care which one is used.

## Consequences
- ✅ Stable, cheap, feels like a real rope; heavy payloads don't stretch it.
- ✅ The visual rope can get fancy skins without risking physics.
- ⚠️ The rope doesn't wrap around corners. Accepted for MVP, and level design avoids rope-through-wall situations (the rope is cut if it crosses a cutter; solids don't interact with the rope).
- Follow-up: a "rope wraps around pegs" mechanic would need a new ADR.

## Verification (M1)
- [ ] `RopeJoint` available and stable with mass ratios up to 1:150 (balloon vs iron ball)
- [ ] Swing energy loss feels natural (tune angular/linear damping)
- [ ] Reeling at 4 m/s doesn't cause explosive velocity
- [ ] Release keeps tangential velocity (the throw feels right)
