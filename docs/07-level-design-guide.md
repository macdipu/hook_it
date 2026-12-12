# 07 — Level Design Guide

## 1. Principles

1. **One idea per level.** Every level has a single "aha" moment. Write it down before you build it.
2. **Show the solution space.** The player should be able to read every important element without scrolling or guessing.
3. **Robust solutions.** The intended solution should work across a range of input timings (at least ±6 ticks on the release) and angles (at least ±0.03 rad). If it only works on an exact frame, redesign the level.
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
4. Record the solution (Debug → Record solution). Save it as `<levelId>.solution.json`.
5. Robustness check: run `tool/fuzz_solution.dart <levelId>`. It replays the solution with jittered release ticks (±6) and angles (±0.03 rad) and reports the success rate. The target is **≥ 80%**.
6. Commit the level JSON, the solution and the brief together. CI replays every solution.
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
