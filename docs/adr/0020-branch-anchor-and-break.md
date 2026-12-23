# ADR-0020: Branch tip is an anchor; branches and falling platforms change in postStep

- **Status:** Accepted
- **Date:** 2026-12-23
- **Deciders:** WP AG

## Context
World 2 (Forest) adds two mechanisms (progress/TASKS.md, "World 2 (Forest),
phase 1" contract):

- `branch`: a springy limb hinged at its root with a hookable tip. "Swing
  from a springy branch" is the point of it. It may snap when the hinge
  force exceeds `breakForce`.
- `fallingPlatform`: static until a payload first touches it, then falls
  `fallDelay` seconds later and leaves the level.

The contract left one choice open: does the rope attach to a branch tip in
rope state **Anchored** (end A = the tip, end B = the held payload: the
payload swings from the branch) or **Mechanism** (end A = the launcher,
end B = the tip: reeling pulls the branch, like a lever handle)? Both also
change the physics world at run time (a joint removed, a body type and
filters changed), which the hard rules allow only in fixed ticks and never
inside contact callbacks. The rope-state types are a frozen C0 contract.

## Decision
1. **The tip is an anchor.** The tip is a ray-only circle in
   `kCategoryAnchor` whose ref is `EntityRef(anchor, <branchId>)`. The hook
   sweep and the rope state machine treat it exactly like an anchor, with no
   change to either: retargeting a held payload to it gives `anchored`
   (end A = the tip); a fire from idle that reaches it clinks;
   `LevelEntities.bodyOf(anchor:<id>)` falls back to the branch limb when no
   anchor has that id. The limb is dynamic with its **body origin at the
   tip** (like the lever arm), so the rope joint, which attaches at body
   origins, hangs from the tip and the anchor magnet aims at it. The load
   bends the limb through the joint's spring; the swing feels springy.
2. **The limb is its own category.** `kCategoryBranch` (0x0400) collides
   with payloads only and is in no ray mask, so a payload can land on a
   branch and bend it, solids never fight the limb, and the hook passes
   through the limb to the tip. `kMaskPayload` gains the bit; no existing
   shape carries it, so no replay changes. The limb ignores gravity until it
   breaks, so it rests exactly at its `angle`. The root body is turned to
   the rest angle too, so the joint's relative angle starts at 0 (a Box2D
   reference angle of π unwinds and makes the spring pull the wrong way).
3. **All run-time changes happen in `WorldRules.postStep`.** Falling
   platform touches come from the contact log (`ContactBegan`, recorded by
   reading Box2D's events after the step). After the contact steps, each
   falling platform whose delay has passed turns dynamic (mask PAYLOAD only,
   so it drops through the level), and each branch whose joint constraint
   force exceeds `breakForce` loses its joint (`Joint.destroy`), gets
   `gravityScale` 1 and an empty tip mask (no longer hookable). Falling
   platforms and broken limbs whose centre leaves the world are destroyed;
   they are not payloads, so that is not a fail. `WorldTickReport` lists
   `fallingPlatforms` and `brokenBranches` for the tick, in file order.
4. **A snapped branch cuts the rope.** `SimulationRules` (and the sandbox
   rules) check `brokenBranches` right after `WorldRules.postStep` and call
   `onRopeCut` when either rope end is `anchor:<brokenId>`: the same
   transition, sound (`snap`) and visual event (`RopeCut`) as any cut. The
   frozen `CutReason` has no branch value, so it passes `payloadDestroyed`
   ("an end body gave way"); the rope rules treat every reason alike.

## Consequences
- Positive: no change to the rope state machine, hook sweep or rope
  controller; branches work wherever anchors do (aim preview, solutions,
  replays). Everything is deterministic: changes run in file order inside
  fixed ticks, and a reset builds a fresh world. No existing level changes.
- Negative / costs: the branch "anchor" is not in `LevelEntities.anchors`,
  so code that lists anchors does not see branch tips (only `bodyOf` knows
  them). Box2D's joint spring stiffness is relative to the limb's own
  inertia, so how far a payload bends a branch depends on the limb mass
  (`kBranchDensity`) as well as `stiffness`. The hinge force overshoots on
  sudden loads (about 1.6× at damping 0.5) and grows with swing speed, so
  level designers must leave margin on `breakForce`.
- Follow-ups: a `CutReason.branchBroken` value (C0 contract change, via
  Requests) if analytics or audio need to tell a snap from a cut; visual
  events for "platform starts falling" and "branch snaps" if the art pass
  wants one-shot effects (today it can poll the component getters).

## Alternatives considered
| Option | Why not |
|---|---|
| Rope state Mechanism (launcher → tip, reel pulls the branch) | No swinging: the payload stays tethered to the launcher and the branch is just a springy lever. Defeats the mechanic |
| A new rope phase or hit kind for branches | Changes frozen C0 contracts (`RopePhase`, `HitKind`) and the rope state machine for behaviour an anchor already has |
| Limb in `kCategoryMechanism` | Collides with solids (a root inside a trunk fights it) and blocks the hook, hiding the tip behind the limb |
| Break by a joint force limit in Box2D | Box2D v3 joints have no breaking force; reading `constraintForce` after the step and destroying the joint in `postStep` keeps the rule "never change the world in callbacks" |
| Falling platform keeps colliding with solids | It would land on the next floor and stay, not leave the level as the contract says |
