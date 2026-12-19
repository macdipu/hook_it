# 07 — Level Design Guide

## 1. Principles

1. **One idea per level.** Every level has a single "aha" moment. Write it down before you build it.
2. **Show the solution space.** The player should be able to read every important element without scrolling or guessing.
3. **Robust solutions.** The intended solution should work across a range of input timings (at least ±6 ticks on every command) and angles (at least ±0.03 rad). If it only works on an exact frame, redesign the level.
4. **Fail fast and cheaply.** A failed attempt should be obvious within 3 seconds.
5. **Stars teach mastery.** ★★★ (moves) should reward the elegant solution, not the lucky one.
6. **No hidden information.** No off-screen elements and no invisible triggers.

## 2. Level brief template

Fill this in, in `levels/briefs/<levelId>.md`, before building.

```markdown
# w1_007 — Gatekeeper
- World / slot: Workshop / 7 (Challenge)
- Aha: The lever must be pulled before the delivery, or the gate blocks the ball.
- New element: none (combines lever + swing)
- Intended solution (moves): 1) hook lever, reel → gate opens 2) hook ball 3) retarget to a1 4) release
- Alternative solutions accepted? Yes — bounce off ledge also works (costs 1 extra move)
- Gears: g1 on swing arc (rewards a full swing), g2 near ledge
- maxMoves: 4
- Risks: ball can fall into spikes if released early — acceptable; teaches timing
```

## 3. Building workflow

1. Write the brief.
2. Block out the level in the debug editor on the 0.25 m grid.
3. Play it 10 times. If the intended solution fails more than 1 time in 10 when done correctly, tune the layout.
4. Record the solution (Debug → Record solution; not built yet: until then, write the commands by hand and check them with `replay()` and the fuzz). Save it as `assets/solutions/<worldId>/<levelId>.solution.json` (05-level-format-spec.md §6).
5. Robustness check: run `dart run tool/fuzz_solution.dart <levelId> [--runs=200] [--seed=1]`. It replays the solution with **every command's tick** jittered by up to ±6 (`kFuzzTickJitter`; ticks never go below 0 or before the previous command) and every fire angle by up to ±0.03 rad (`kFuzzAngleSteps` × 0.001), and reports the success rate. The target is **≥ 80%** (`kFuzzTargetRate`). Aim for a band, not a maximum: early Teach levels may sit near 100 %, but later levels should land at **80–95 %** so the timing still matters (W1 6–10 land at 85–94 %, §9). Near 100 % on a level meant to be hard suggests it is too easy. The jitter uses a seeded `Random`, so the same seed gives the same report. The tool runs `test/replay/fuzz_test.dart` under `flutter test` (native Box2D); a plain `flutter test` also fuzzes every level with 20 runs.
6. Commit the level JSON, the solution and the brief together, and add the level to `assets/levels/manifest.json`. CI replays every solution and runs `tool/validate_levels.dart --require-solutions`.
7. Playtest with someone who hasn't seen the level. Note their time to solve and the number of resets (see 12-analytics.md).

## 4. Difficulty knobs

| Knob | Easier | Harder |
|---|---|---|
| Anchor count | One obvious anchor | Several, with decoys |
| Target size | Wide basket | Small pad |
| Hazard proximity | Far from the arc | Close to the arc |
| Timing window | Long swing, big target | Moving target, short window |
| Steps | 1–2 moves | 4–6 moves |
| Payload | Wooden box (stable) | Rubber ball (bouncy), balloon (floats) |

## 5. Pacing targets (median first-time solve)

| Slot | Time | Resets |
|---|---|---|
| Teach | < 30 s | 0–1 |
| Practice | 30–60 s | 1–2 |
| Combine | 45–90 s | 2–4 |
| Challenge | 60–120 s | 3–6 |
| Expert | 90–180 s | 4–8 |
| Boss | 120–240 s | 4–10 |

If live data shows a level more than 2× over target, or a drop-off above 8%, rework it.

## 6. Anti-patterns

- Solutions that only work on one exact tick.
- Hazards that are reachable only by mistakes the player can't see coming.
- "Gotcha" layouts where the obvious route is a trap with no hint that it is.
- Gears that need a different solution from the main delivery *and* are invisible from the start.
- Levels that are mostly waiting (a long fall or a slow platform). Keep idle time under 3 s.

## 7. Naming

- Level ids: `w<world>_<nnn>`, e.g. `w2_014`.
- Entity ids: short prefixes: `p` payload, `a` anchor, `t` target, `h` hazard, `g` gear, plus descriptive names for mechanisms (`lever1`, `gate1`).

## 8. The held payload blocks shots

A payload on the rope is hookable like any other. A retargeting shot that meets the held payload stops there and counts as a **miss**: the move is spent and nothing changes (03-low-level-design.md §1.4). This is an **intended puzzle mechanic**, not a bug:

- A payload reeled up close to the launcher (down to `kMinRopeLength`) covers a wide arc of angles, so the player must aim around it. w1_005 uses this: the second shot has to pass above the hanging box.
- The aim line turns **red** when the shot would hit the held payload (06-controls-and-ux.md §1), so the block is never hidden information.
- When you design a retarget, check that the intended angle clears the held payload with margin; the fuzz (±0.03 rad) will catch tight gaps.

Related rule: a **successful** retarget stops reeling; a missed one keeps reeling (06-controls-and-ux.md, "Reel details"). Plan reel timing around that.

## 9. World 1, levels 1–10 (as built)

Briefs: `levels/briefs/<levelId>.md`; status board: `levels/briefs/README.md` (columns: Brief, Built, Solution, Fuzz ≥ 80%, Playtested). All ten have briefs, solutions and pass the fuzz; none has been playtested yet. Every level's `maxMoves` equals the moves in its recorded solution.

### Levels 1–5
All five fuzz at 200/200.

| Level | Name | Slot | Teaches | maxMoves | Gears |
|---|---|---|---|---|---|
| w1_001 | First Catch | Teach | Fire; the rope keeps its length (catch a rolling iron ball over the pad) | 1 | 0 |
| w1_002 | Reel It In | Teach | Reel and release (pull a box out of a pit, drop it in the basket) | 1 | 1 |
| w1_003 | Hang Time | Practice | Retarget to an anchor and swing | 2 | 1 |
| w1_004 | Over the Wall | Practice | Reel length sets the swing radius | 2 | 1 |
| w1_005 | Two-Step | Combine | Retarget to a second payload drops the first; the held payload blocks low shots | 2 | 2 |

W1 uses a crane launcher near the top left that aims down (05-level-format-spec.md §3.1). With fuzz at 100 %, these levels may be too easy; playtest before tuning.

### Levels 6–10
Fuzz: 200 runs, seed 1, ±6 ticks / ±0.03 rad. Slots are the ones written in the briefs.

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_006 | Pull the Lever | Introduce | Hook and reel a lever handle; the lever opens a gate elsewhere | 3 | 1 | 183/200 (91.5 %) |
| w1_007 | Bounce House | Introduce | Rubber ball off a rubber wall onto a rubber trampoline, over a stone wall into a V cup; a swing or a bounce off wood cannot clear the wall | 1 | 1 | 188/200 (94 %) |
| w1_008 | Spiky Floor | Twist | Spike floor; swing the box onto a high pad | 2 | 1 | 186/200 (93 %) |
| w1_009 | Sorting Day | Combine | Tag-based deliveries (iron → left bin, crate → centre basket); launcher in the middle aims both ways | 2 | 1 | 188/200 (94 %) |
| w1_010 | The Workbench | Boss | Lever opens a door under the workbench; anchor swing, rubber bank shot back under the bench over spikes | 3 | 1 | 191/200 (95.5 %) |

Launchers: (1.4, 2) or (1.6, 2) top left, except w1_009 at (5, 2), aiming −15..195°.

Engine behaviour these levels rely on or work around (WP L, 2026-12-19, fixed the lever, heavy-reel and gate issues; see 04-physics-spec.md §4, §6, §8.1):
- **Lever under a reeling rope:** the reel never drives the arm past its limit (reel floor), so holding reel after the trigger is safe.
- **Closed gates and platforms block the hook** and the aim line; open gates do not.
- **Restitution mixes by max** (WP V, docs/04 §5.1): a pair bounces like the bouncier surface. Rubber solids (0.70) are the bouncy surfaces for every payload, a wooden box included (w1_010). The rubber ball (0.45) bounces moderately off wood, stone and metal and settles in about 2 s; before WP V it bounced at 0.80 on everything. w1_007 was redesigned for this (WP W): only the rubber wall and the trampoline give the ball enough bounce to clear its stone wall.
- **Heavy payloads are dragged, never lifted** (reel motor capped at `kMaxReelForce`); w1_009 was re-recorded for this.
- **Targets and payload tags aren't drawn yet (WP M):** in w1_009 the player reads the bins only from the payload kinds.
