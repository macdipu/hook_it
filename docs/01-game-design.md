# 01 — Game Design Document

**Status:** Draft v1.0 · **Owner:** Dipu · **Last updated:** 2026-12-12

## 1. Vision

Hook It is a short-session physics puzzle game. Each level is a small machine, and the player's only tool is a grappling hook fired from a fixed launcher. The fun comes from planning a delivery, carrying it out with good timing, and watching physics finish the job.

**Design pillars**

1. **Clever, not lucky.** Every level has a solution that works reliably. Success comes from understanding, not from retrying until the physics happens to go your way.
2. **One finger.** Everything can be played one-handed in portrait.
3. **Looks like a real game.** 3D-rendered objects, a fully animated character, lively worlds and lots of juice (ADR-0015).
4. **Readable physics.** Objects behave as they look: heavy things look heavy, bouncy things look bouncy.
5. **Satisfying feedback.** Snaps, swings, bounces and deliveries feel crunchy and get a reaction from the character.

**Target audience:** casual-to-midcore mobile puzzle players aged 10+. Reference points: Cut the Rope, Amazing Alex, IQ Ball. The game must not copy their assets, characters or specific level layouts.

## 2. Core concept

The player controls **Hookie**, a small character (working name) operating a launcher that sits at a fixed position in each level. Hookie can rotate the launcher and fire one hook.

Each level contains:

- one or more **payloads** (the objects to deliver)
- one or more **targets** (baskets or receivers that accept specific payloads)
- **anchors** (fixed hook points)
- **mechanisms** (levers, gates, pulleys, platforms, fans, springs)
- **hazards** (spikes, saws, fire, electricity, water, falling platforms)
- optional **gears** to collect for stars

## 3. Core loop

```
Read level → Aim → Fire → Hook attaches → (Reel / Re-anchor / Swing) → Release → Physics resolves
     ↑                                                                               │
     └───────────── retry (instant reset) ◄── fail / not delivered ◄─────────────────┤
                                                                                     ▼
                                                               Delivered → Stars → Coins → Next level
```

A typical level takes 20–90 seconds. A reset is instant (under 200 ms) and free.

## 4. The rope model (the core rule)

There is **exactly one rope** at a time. The rope always has two ends.

| State | End A | End B | What it feels like |
|---|---|---|---|
| Idle | — | — | Nothing attached |
| Tethered | Launcher | Payload | Holding the payload on a leash; can reel it in |
| Anchored | Anchor | Payload | The payload swings from the anchor like a pendulum |
| Mechanism | Launcher | Lever/handle | Pulling a lever, dragging a platform |

**Transitions**

- Fire at a **payload** while Idle → **Tethered**.
- Fire at an **anchor** while Tethered → the rope moves over: **Anchored** (anchor ↔ payload), with rope length equal to the current distance.
- Fire at an **anchor** while Idle → the hook clinks off the anchor and returns: nothing attaches, but the move still counts (useful for teaching).
- Fire at a **mechanism handle** while Idle → **Mechanism**; reel to pull it.
- **Tap** while the rope is attached → **Release**: the rope disappears and the payload keeps its velocity.
- Fire at a new payload while already holding one → when the hook hits it, the old one is released and the new one is tethered (one rope only).

This single rule covers grab-and-release, swinging, pulling mechanisms and chaining. See ADR-0003.

## 5. Mechanics

### 5.1 Grab & release (World 1)
Hook a payload, reel it toward the launcher, release it so it flies at the target.

### 5.2 Swinging (World 1 end → World 2)
Hook a payload, re-anchor to a ceiling anchor, let it swing, then release at the top of the arc.

### 5.3 Pulling mechanisms (World 1 late)
Hook a lever handle and reel it to flip the lever, open a gate or move a platform.

### 5.4 Counterweights & pulleys (World 3)
Drop a heavy payload onto a pulley platform to lift another platform.

### 5.5 Chain reactions (all worlds, late levels)
Boom barrels, dominoes, see-saws and springs let one delivery trigger another.

### 5.6 Future hook types (post-MVP)
| Hook | Behaviour | Unlocks in |
|---|---|---|
| Normal | Rope with fixed maximum length | World 1 |
| Magnetic | Attracts metal payloads from range; no contact needed | World 6 |
| Elastic | Spring rope; stretch and fling | World 4 |
| Double | Connect two arbitrary bodies (payload ↔ payload) | World 5 |

## 6. Objects

| Object | Mass | Restitution | Friction | Special |
|---|---|---|---|---|
| Rubber ball | light | high | medium | Bounces strongly |
| Iron ball | heavy | low | medium | Metal (magnetic later); too heavy to reel fully |
| Wooden box | medium | low | high | Floats on water; slides poorly |
| Balloon | very light | low | low | Negative gravity; pops on spikes/fire |
| Boom barrel | medium | low | medium | Explodes on hard impact or fire; radial impulse |
| Ice block (post-MVP) | medium | low | very low | Slides; melts in fire zones (shrinks) |

## 7. Hazards

| Hazard | Effect on payload | MVP |
|---|---|---|
| Spikes | Destroys (balloon pops) | ✅ |
| Moving saw | Destroys | ✅ |
| Fire zone | Destroys wood/balloon; ignites barrel; melts ice | ✅ |
| Electric barrier | Cuts the rope if the rope crosses it | World 3 |
| Water | Wood floats, iron sinks, balloon unaffected | World 2 |
| Falling platform | Falls N seconds after contact | World 2 |
| Rotating gear | Physical obstacle that pushes | World 3 |
| Moving wall | Physical obstacle on a path | World 3 |

**Rule:** hazards should take thought, not luck. Moving hazards follow deterministic, visible paths with a fixed period.

## 8. Win, fail and reset

- **Win:** every required payload rests in a matching target for **0.5 s** (the settle time).
- **Fail (soft):** a required payload is destroyed or leaves the world bounds. Show a quick "oops" from Hookie, then auto-reset after 1.0 s, which the player can skip by tapping.
- **No hard fail, no lives, no energy.** The player can always retry.

## 9. Stars

| Star | Condition |
|---|---|
| ★ | Complete the level |
| ★★ | Collect all gears (if the level has none, this is awarded on completion) |
| ★★★ | Finish in ≤ `maxMoves` fires |

There is no time-based star (see ADR-0011). A star must never depend on one pixel-perfect outcome.

## 10. Worlds and content

| World | Levels | New mechanic | Theme |
|---|---|---|---|
| 1. Workshop | 1–20 (launch) | Grab, release, anchors, swing, levers | Cozy wooden workshop |
| 2. Forest | 21–40 (launch) | Wind, water, branches, falling platforms | Sunlit treetops |
| 3. Factory | 41–60 (launch) | Pulleys, conveyors, gears, electric barriers | Brass and steam |
| 4. Ice World | 61–85 | Ice, slippery surfaces, elastic hook | Frozen caves |
| 5. Sky City | 86–110 | Air currents, moving platforms, double hook | Floating islands |
| 6. Space Station | 111–135 | Low gravity, magnetic hook | Retro sci-fi |
| 7. Volcano | 136–165 | Lava, heat-melting, eruption timing | Basalt and glow |
| 8. Deep Sea | 166–200 | Buoyancy everywhere, currents, pressure doors | Bioluminescent reef |

Each launch world has 20 levels = two 10-level cycles. Cycle A ends in a mini-boss and cycle B in the world boss. Up to 25% of levels may be variants of others (ADR-0016).

### Ten-level cycle within a world

| Slot | Role | Description |
|---|---|---|
| 1–2 | Teach | Introduce the mechanic with no hazards |
| 3–4 | Practice | Straightforward use |
| 5–6 | Combine | Mix with an earlier mechanic |
| 7–8 | Challenge | Add hazards and timing |
| 9 | Expert | Needs a multi-step solution |
| 10 | Boss | Large multi-stage machine using the world's mechanics |

## 11. Level list (World 1, levels 1–10; 11–20 are listed in `levels/briefs/`)

| # | Name | Teaches |
|---|---|---|
| 1 | First Catch | Aim, fire, release |
| 2 | Reel It In | Reel button |
| 3 | Bounce House | Rubber ball restitution |
| 4 | Hang Time | Re-anchor and swing |
| 5 | Over the Wall | Swing and release angle |
| 6 | Pull the Lever | Mechanism hook |
| 7 | Gatekeeper | Lever → gate, then deliver |
| 8 | Spiky Floor | First hazard |
| 9 | Two-Step | Two payloads, two targets |
| 10 | The Workbench (boss) | Lever + swing + bounce in sequence |

## 12. Game modes

| Mode | MVP | Notes |
|---|---|---|
| Campaign | ✅ | Handmade levels |
| Daily Challenge | Post-MVP | Picked from a pool of levels with a fixed seed; possible because the simulation is deterministic |
| Limited Moves | Post-MVP | Campaign levels with a hard move cap |
| Time Attack | Post-MVP | Speed runs; leaderboard optional |

## 13. Meta progression

- Stars unlock worlds (for example, World 2 needs 20★).
- Coins come from completions and first-time stars and are spent on cosmetics.
- Cosmetics: hook skins, rope skins, launcher skins, Hookie outfits, delivery effects. **Cosmetics never affect gameplay.**

## 14. Visual and animation goals

- Every object looks 3D (rendered from Blender) and reacts with animation: squash and stretch, wobble, sparks, dust.
- Hookie has about 12 animation clips and reacts to everything the player does.
- Worlds feel alive: parallax depth, ambient particles, animated background props (fans, birds, conveyor lights).
- Full details: 08-art-and-audio.md, 14-art-pipeline.md, ADR-0015.

## 15. Out of scope for launch

Multiplayer, level sharing, a user level editor (a debug editor exists for development), cloud save, leaderboards, iOS release.
