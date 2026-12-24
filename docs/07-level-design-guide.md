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

1. Run `dart run tool/new_level.dart <levelId>`: it writes a playable starter level and an empty brief, and adds the level to the manifest. For the first level of a **new world** add `--world-name=<name> --theme=<workshop|forest|factory>`; it then also adds the world and its asset folders. No Dart code changes: the world map, unlocking, backdrop, music and mechanic cards all follow from the manifest and the level. Fill in the brief.
2. Block out the level in the debug editor on the 0.25 m grid.
3. Play it 10 times. If the intended solution fails more than 1 time in 10 when done correctly, tune the layout.
4. Record the solution: run with `--dart-define=DEBUG_TOOLS=true` and win the level yourself. The commands are printed to the log and copied to the clipboard as a solution file. Check it with the replay tests and the fuzz. Save it as `assets/solutions/<worldId>/<levelId>.solution.json` (05-level-format-spec.md §6).
5. Robustness check: run `dart run tool/fuzz_solution.dart <levelId> [--runs=200] [--seed=1]`. It replays the solution with **every command's tick** jittered by up to ±6 (`kFuzzTickJitter`; ticks never go below 0 or before the previous command) and every fire angle by up to ±0.03 rad (`kFuzzAngleSteps` × 0.001), and reports the success rate. The target is **≥ 80%** (`kFuzzTargetRate`). Aim for a band, not a maximum: early Teach levels may sit near 100 %, but later levels should land at **80–95 %** so the timing still matters (W1 6–10 land at 85–94 %, §9). Near 100 % on a level meant to be hard suggests it is too easy. The jitter uses a seeded `Random`, so the same seed gives the same report. The tool runs `test/replay/fuzz_test.dart` under `flutter test` (native Box2D); a plain `flutter test` also fuzzes every level with 20 runs.
6. Commit the level JSON, the solution and the brief together with the manifest. CI replays every solution and runs `tool/validate_levels.dart --require-solutions`.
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

- A payload reeled up close to the launcher (down to `kMinRopeLength`) covers a wide arc of angles, so the player must aim around it. (w1_005 used to be cited here; WP AD2 found its second-shot window is set by the shelf, not the held box.)
- The aim line turns **red** when the shot would hit the held payload (06-controls-and-ux.md §1), so the block is never hidden information.
- When you design a retarget, check that the intended angle clears the held payload with margin; the fuzz (±0.03 rad) will catch tight gaps.

Related rule: a **successful** retarget stops reeling; a missed one keeps reeling (06-controls-and-ux.md, "Reel details"). Plan reel timing around that.

## 9. World 1, levels 1–20 (as built)

Briefs: `levels/briefs/<levelId>.md`; status board: `levels/briefs/README.md` (columns: Brief, Built, Solution, Fuzz ≥ 80%, Playtested). All twenty have briefs, solutions and pass the fuzz; none has been playtested yet. Every level's `maxMoves` equals the moves in its recorded solution.

### Levels 1–5
All five fuzz at 200/200, except w1_005 at 198/200 since WP AD2.

| Level | Name | Slot | Teaches | maxMoves | Gears |
|---|---|---|---|---|---|
| w1_001 | First Catch | Teach | Fire; the rope keeps its length (catch a rolling iron ball over the pad) | 1 | 0 |
| w1_002 | Reel It In | Teach | Reel and release (pull a box out of a pit, drop it in the basket) | 1 | 1 |
| w1_003 | Hang Time | Practice | Retarget to an anchor and swing | 2 | 1 |
| w1_004 | Over the Wall | Practice | Reel length sets the swing radius | 2 | 1 |
| w1_005 | Two-Step | Combine | Retarget to a second payload drops the first; both boxes are let go mid-swing into a basket right of the launcher | 2 | 2 |

W1 uses a crane launcher near the top left that aims down (05-level-format-spec.md §3.1). With fuzz at 100 %, these levels may be too easy; playtest before tuning. The tolerance analysis below measures how easy.

### Levels 6–10
Fuzz: 200 runs, seed 1, ±6 ticks / ±0.03 rad. Slots are the ones written in the briefs.

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_006 | Pull the Lever | Introduce | Hook and reel a lever handle; the lever opens a gate elsewhere | 3 | 1 | 200/200 (100 %) |
| w1_007 | Bounce House | Introduce | Rubber ball off a rubber wall onto a rubber trampoline, over a stone wall into a V cup; a swing or a bounce off wood cannot clear the wall | 1 | 1 | 195/200 (97.5 %) |
| w1_008 | Spiky Floor | Twist | Spike floor; swing the box onto a high pad | 2 | 1 | 186/200 (93 %) |
| w1_009 | Sorting Day | Combine | Tag-based deliveries (iron → left bin, crate → right basket); launcher in the middle aims both ways; the crate is thrown off its swing into the basket | 2 | 1 | 200/200 (100 %) |
| w1_010 | The Workbench | Boss | Lever opens a door under the workbench; anchor swing, rubber bank shot back under the bench over spikes | 3 | 1 | 193/200 (96.5 %) |

Launchers: (1.4, 2) or (1.6, 2) top left, except w1_009 at (5, 2), aiming −15..195°.

Engine behaviour these levels rely on or work around (WP L, 2026-12-19, fixed the lever, heavy-reel and gate issues; see 04-physics-spec.md §4, §6, §8.1):
- **Lever under a reeling rope:** the reel never drives the arm past its limit (reel floor), so holding reel after the trigger is safe.
- **Closed gates and platforms block the hook** and the aim line; open gates do not.
- **Restitution mixes by max** (WP V, docs/04 §5.1): a pair bounces like the bouncier surface. Rubber solids (0.70) are the bouncy surfaces for every payload, a wooden box included (w1_010). The rubber ball (0.45) bounces moderately off wood, stone and metal and settles in about 2 s; before WP V it bounced at 0.80 on everything. w1_007 was redesigned for this (WP W): only the rubber wall and the trampoline give the ball enough bounce to clear its stone wall.
- **Heavy payloads are dragged, never lifted** (reel motor capped at `kMaxReelForce`); w1_009 was re-recorded for this.
- **Targets and payload tags aren't drawn yet (WP M):** in w1_009 the player reads the bins only from the payload kinds.

### Tolerance analysis (WP Z, 2026-12-20)
No playtest yet, so this measures how forgiving each recorded solution is (`dart run tool/difficulty_report.dart`; about 90 s for W1). For every command, with the other commands fixed, it walks the tick (1-tick steps, ±120) and the fire angle (0.005 rad steps, ±0.5 rad) outward from the recorded value until the first loss. It also runs a seeded jitter curve: 100 runs per point, seed 1, with angle jitter alone, then tick jitter alone. Measured on `ef58041`, before WP V (rubber restitution) and the w1_007 redesign; V leaves the other W1 replays and fuzz unchanged. The w1_007 row was measured on main after both merged (2026-12-20); a re-run there reproduced the other rows.

Read the windows like this:
- **Tightest ticks:** the narrowest tick window of any command, excluding windows bound by tick 0, a neighbouring command or the ±120 limit (marked `*` in the tool's output).
- **Tightest angle:** the narrowest fire-angle window (rad). The first shot of most levels hooks the same kind of box from the crane, so it is 0.135 rad almost everywhere; timing separates the levels better, and the table is ranked by ticks.

| Rank | Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| 1 | w1_010 | Boss | 17 (anchor fire, release) | 0.060 (lever) | 66 % | 40 % | 97 % | 68 % | Right for a boss; re-recorded (WP AE) so the pair sits mid-window |
| 2 | w1_008 | Twist | 22 (anchor fire) | 0.135 (box) | 100 % | 82 % | 92 % | 52 % | OK |
| 3 | w1_005 | Combine | 28 (shelf box reel start) | 0.130 (shelf box, between the shelf corner and over the box) | 84 % | 66 % | 99 % | 88 % | OK after WP AD2 (was 71 t / 100 % at ±12 t: timing too loose) |
| 4 | w1_007 | Introduce | 29 (reel start; was 16) | 0.210 (ball; was 0.330) | 100 % | 100 % | 97 % (was 92 %) | 86 % (was 47 %) | OK for Introduce after WP AD (2026-12-23) |
| 5 | w1_009 | Combine | 30 (crate reel start) | 0.140 (iron) | 100 % | 85 % | 100 % | 73 % | OK after WP AE (was 46 t / 0.180 rad / 93 % at ±12 t: too easy) |
| 6 | w1_006 | Introduce | 38 (box reel start) | 0.135 (box; lever 0.160) | 100 % | 85 % | 100 % | 98 % | OK after WP AD3 (was 23 t / lever 0.100 rad / 55 % at ±12 t: too tight for an Introduce slot) |
| 7 | w1_001 | Teach | 54 (fire) | 0.220 (ball) | 100 % | 100 % | 100 % | 100 % | OK for Teach |
| 8 | w1_004 | Practice | 56 (box reel) | 0.135 (box) | 100 % | 84 % | 100 % | 98 % | OK |
| 9 | w1_003 | Practice | 58 (release) | 0.135 (box) | 100 % | 79 % | 100 % | 98 % | OK |
| 10 | w1_002 | Teach | 109 (reel) | 0.135 (box) | 100 % | 85 % | 100 % | 100 % | OK for Teach |

All levels win 100 % at ±0.03 rad alone and ±3 ticks alone. w1_010 was the exception (90 % at ±3 ticks) until WP AE re-recorded it (2026-12-21).

**Compared with the arc (§5):** levels 1–4 rise gently, as intended. The board's worry that "W1 1–5 fuzz 100 %" means too easy holds only for the Teach levels, where it is intended. w1_003 and w1_004 have real release and reel windows (58 and 56 ticks) and lose about 20 % at ±0.08 rad. Three levels broke the arc; WPs AD, AD3 and AE (2026-12-21/23) fixed them, and the table above is re-ranked after those changes:
- **w1_007 (Introduce, redesigned)** had the tightest timing in W1: its reel start had a 16-tick window and it lost half its runs at ±12 ticks, though its angle was very forgiving (0.330 rad). WP AD widened it (below).
- **w1_009 (Combine, slot 9)** was the second-most forgiving level in W1: 100 % at ±0.08 rad, and its release could move ±120 ticks, because the centre basket sat straight under the launcher. WP AE tightened it (below).
- **w1_006 (Introduce)** was about as tight as the Twist and Boss levels. It lost 45 % at ±12 ticks, and both its lever shot (0.100 rad) and its box reel start (23 ticks) were narrow. Loosened by WP AD3 (below).

w1_005 is in the right place for angle: the second shot has a 0.130 rad window, lopsided at −0.100..+0.030. Before WP AD2 its timing never mattered: both boxes were reeled up over a basket under the launcher, so the release could move ±120 ticks. (WP AD2 found that the shelf corner and the top of the shelf box set that window, not the held box: it is unchanged now that the held box swings well below the shot.)

**Recommendations and what was applied** (level changes need their own WP and the user's approval to re-record):
- **w1_009 (applied, WP AE, 2026-12-21):** the crate basket t2 moved from under the launcher to the right (x 5.0 → 8.2, 1.9 → 1.6 m wide), and the crate and its shelf moved to the left of the launcher (x 6.5 → 3.6). The crate is reeled up, the reel is stopped, and it is released as it swings right, so it flies into the basket. Release window 41 ticks (was ±120); the crate reel stop has 36. 73 % at ±12 ticks (was 93 %), 85 % at ±0.08 rad (was 100 %); fuzz 200/200.
- **w1_009 (applied, WP AE):** a metal hanger post (x 8.5, from the ceiling down to y 5.05) now hides the top of the iron ball, so the iron shot window is 0.140 rad (was 0.220). The ball and its ledge stay where they were: moving the ball 1.4 m lower only reached 0.20 rad and broke the iron swing and the gear.
- **w1_007 (applied, WP AD, 2026-12-23):** the ball and its shelf moved 0.3 m right and 2.1 m down (ball (3.6, 5.0) → (3.9, 7.1)), so the rope starts about 5.6 m long instead of 3.6 m and a reel of a given length changes the swing less. The stone wall moved 0.6 m left (x 6.5 → 5.9) and 0.9 m lower (top y 12.5 → 13.4); the trampoline now ends at x 5.5 and the V cup starts at x 6.1. A slow bounce no longer clips the wall's top corner, which used to split the release window. With the release fixed at tick 100, any reel stop from tick 41 to 85 (a 1–45-tick reel) still wins; the recorded reel is 24 ticks. Reel start 29 ticks (was 16), reel stop 45 (was 24), release 35 (was 28); 86 % at ±12 ticks (was 47 %), 97 % at ±6 ticks. The angle window shrank to 0.210 rad (was 0.330), still 100 % at ±0.08 rad. Fuzz 195/200 (was 188). Rubber is still required: with the bumper and the trampoline both made wood, 0 of 2,592 scanned runs win. A wall top of 13.8 would let a wooden bounce win, so 13.4 is the lowest safe top.
- **w1_006 (applied, WP AD3, 2026-12-23):** the lever pivot moved 1.4 m closer to the launcher (x 5.2 → 3.8), so the opening shot window is 0.160 rad (was 0.100). The gate gap grew 1.1 m (2.2 → 3.3 m, now y 6.75–10.05; the gate is 3.3 m tall and slides up 3.5 m): 0.5 m only reached 80 % at ±12 ticks, because the box reel start and the anchor shot together set the rope length. Re-recorded with the commands spread out and centred; box reel start 38 ticks (was 23), anchor shot 52, release 89, and the release sits mid-way in the 29-tick gear window. 98 % at ±12 ticks (was 55 %), 85 % at ±0.08 rad (was 54 %); fuzz 200/200 (was 183).
- **w1_005 (applied, WP AD2, 2026-12-23):** the basket moved right of the launcher (centre x 1.7 → 4.0, 2.8 → 2.0 m wide, a wall on each side at x 2.85 and 5.15), so a box hanging under the launcher (x 1.6) misses it and both boxes must be let go mid-swing. The first box is reeled out of the pit, the reel is stopped so it swings (it bounces off the left wall, which evens out the swing), and the shot at the shelf box drops it as it swings right. The shelf box is reeled off the shelf, the reel is stopped at about 4.4 m, and it is released as it swings right. Gear g2 moved onto the shelf box's swing (4.0, 3.0 → 3.9, 5.8). Windows: second fire 82 ticks, release 75, shelf-box reel start 28 and reel stop 37 (was ±120 for the release); 88 % at ±12 ticks (was 100 %), 66 % at ±0.08 rad (was 56 %); fuzz 198/200 (was 200/200). The angle windows are unchanged.
- **w1_010 (applied, WP AE, 2026-12-21):** layout unchanged. Only the gap between the anchor fire and the release decides the outcome: it wins for a gap of 184–219 ticks except 201, 211 and 212, and the gear needs 197 or more. The release moved from tick 350 to 344 (gap 194, the anchor fire stays at 150), so both now sit mid-window (anchor fire −6..+10, release −10..+6). ±3 ticks 100 % (was 90 %), fuzz 193/200 (was 191). The recorded solution now skips the gear: a gear-taking gap (202–210) has only a 9-tick window. The lever shot (0.060 rad) is unchanged and fine for slot 10.
- **w1_001, w1_002, w1_003, w1_004, w1_008:** no change.

### Levels 11–15 (as built, WP AJ, 2026-12-24)
Briefs: `levels/briefs/w1_011.md`–`w1_015.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear. Bands: `progress/TASKS.md`, "Cycle B".

#### Level table (docs/07 style)

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_011 | Ceiling Trolley | Teach | Moving anchor: retarget onto a ceiling trolley as it passes over the box; it carries the box over a stone wall to the basket | 2 | 1 | 198/200 (99 %) |
| w1_012 | Heavy Foot | Teach | Pressure plate: only the iron is heavy enough to hold the plate down; that slides the lid off the basket for the box | 2 | 1 | 200/200 (100 %) |
| w1_013 | Catapult | Practice | Seesaw: drop the iron on the plank's free arm and the box on the other end is thrown up onto a high ledge | 1 | 1 | 200/200 (100 %) |
| w1_014 | Springboard | Practice | Spring pad: the iron is too heavy to hoist and the ledge is out of the rope's reach; drop it from the end of a swing onto the pad and it bounces up | 1 | 1 | 200/200 (100 %) |
| w1_015 | Cellar Door | Combine | Two payloads: the light box goes onto the plate to open the cellar door, then the iron pendulum is swung in under the roof through the door | 2 | 1 | 186/200 (93 %) |

#### Tolerance table (docs/07 §10.6 columns; `tool/difficulty_report.dart`, seed 1, 100 runs per point)

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t |
|---|---|---|---|---|---|---|---|
| w1_011 | Teach | 26 (release @268, −10..+15) | 0.335 (box shot @30) | 100 % | 100 % | 99 % | 79 % |
| w1_012 | Teach | 30 (box reel @235, −17..+12) | 0.200 (box shot @204) | 100 % | 100 % | 100 % | 78 % |
| w1_013 | Practice | 37 (reel @43 and release @260, ±18) | 0.475 (iron shot @20) | 100 % | 100 % | 100 % | 88 % |
| w1_014 | Practice | 26 (reel @45 and release @160) | 0.365 (iron shot @20) | 100 % | 100 % | 100 % | 73 % |
| w1_015 | Combine | 20 (iron reel @292 and release @351) | 0.200 (iron shot @262) | 100 % | 100 % | 93 % | 75 % |

Against the cycle B bands (slots 11–14: 22–30 ticks / 60–80 %; slot 15: 18–24 / 50–70 %):
- w1_011, w1_012, w1_014: in band.
- **w1_013: out of band, too easy** (37 ticks, 88 % at ±12 t). Every attempt to tighten it broke the throw: a shorter plank (3.6–4.0 m) throws too weakly, a ledge 0.7 m higher is never reached, a ledge away from the wall turns the landing chaotic (fuzz 63 %), and a guard plate between launcher and box cut the box's flight.
- **w1_015: tightest window in band (20), ±12 t slightly high** (75 % against 50–70 %). A basket 0.3 m narrower gives 54 % at ±12 t but drops the fuzz to 176/200, below the gate.
- w1_015's box commands have very wide windows (reel @60 −36..+112, release @210 −113..+32); they are bound by the neighbouring commands, not by losing replays. The box step is the easy warm-up; the iron swing carries the difficulty.

#### Engine behaviour relied on / found

No engine bugs found; no Requests added. Everything below works as docs/04 and docs/05 describe.
- **Reel stall on the iron ball** (w1_014, w1_015, also w1_012 and w1_013): the reel's 30 N cap is below the iron's weight (37.7 N), so with the iron hanging the reel only pulls in while the rope tension drops below 30 N, i.e. when the swing is wider than about 37° from the vertical. An iron that starts within ~35° of the vertical under the launcher therefore swings as a plain pendulum after `reelStart`, with no `reelStop` needed; that makes the swing independent of the reel timing. A wider start lets the reel pump the swing (rope shortens at the turning points).
- **Hand-stopped reels on a rolling iron are fragile**: when `reelStop` comes while the iron is still rolling along its shelf, the roll speed sets the whole swing, and the windows shrink to 3–5 ticks (first w1_014 drafts).
- **Spring pad**: the impulse (Δv = power / mass) is added on top of the contact response, so the bounce comes out at roughly 45° off the pad normal for a wooden box falling onto a tilted pad, and a box falling 12 m (≈ 15 m/s, 0.25 m per tick) partly tunnels into the 0.25 m pad and bounces chaotically. A round iron ball dropped about 1 m bounces the same way every time (power 40 N·s, angle 8° gives v ≈ (2.8, −9.9) m/s).
- **Seesaw with a pivot above the plank**: `seesaw` accepts a pivot 2 m above the plank, which turns it into a hanging swing-board. With the pivot level with the plank, a box resting on the far end is thrown up and *back* (its centre of mass is above the plank line); with the high pivot it is thrown up and away from the impact (w1_013).
- **Held payload blocks shots**: a box hanging under the launcher blocks shots that leave the launcher downward (w1_015); an iron near a shot line hooks the shot through the 0.25 m payload assist radius and hides a box behind it (w1_013).
- **Plate threshold below a box's mass**: `massThreshold` 0.3 kg lets the 0.38 kg box hold a plate (w1_015).
- **Gate sliding into the floor**: a door with `openOffset` straight down slides through the static floor (kinematic body, no contact with static solids) and stays hidden there (w1_015).

#### Art notes
- w1_011: the moving anchor should read as a trolley on a ceiling rail (draw the rail along y 3.0 from x 2.0 to 8.2).
- w1_012: the lid over the basket is a horizontal gate that slides right into the wall pocket.
- w1_013: the seesaw plank hangs from a pivot 2 m above it; draw the pivot post/hanger (two straps from (4.8, 10.0) to the plank), not a fulcrum under the plank. The stone blocks under its ends are rests.
- w1_014: launcher low on the left (3.0, 12.0) — a wall-mounted crane, not the usual ceiling crane.
- w1_015: the cellar door is a tall gate (y 7.4–16.0) that sinks into the floor; the roof over the cellar is stone.

### Levels 16–20 (as built, WP AK, 2026-12-24)
Briefs: `levels/briefs/w1_016.md`–`w1_020.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear. Bands: `progress/TASKS.md`, "Cycle B".

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_016 | Counterweight | 16 Combine | Moving crane anchor drags an iron ball (too heavy to lift) over a lip; the drop onto the seesaw flings the box | 2 | 1 | 189/200 (94.5 %) |
| w1_017 | Saw Mill | 17 Challenge | Moving saw cuts the rope; its phase sets when you may retarget and swing | 2 | 1 | 190/200 (95.0 %) |
| w1_018 | Powder Keg | 18 Challenge | Boom barrel as a tool: an impact blast knocks the iron ball off its shelf into the bin; fire under the low arc | 2 | 1 | 188/200 (94.0 %) |
| w1_019 | Shift Change | 19 Expert | One lever opens one lid and closes another, so the deliveries must happen in order (box, lever, iron) | 4 | 1 | 182/200 (91.0 %) |
| w1_020 | The Big Machine | 20 Boss | Saw-timed swing onto a button (opens the door), then a lever drops iron onto the seesaw to launch the box | 3 | 1 | 193/200 (96.5 %) |

#### Tolerance (tool/difficulty_report.dart, seed 1)

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t |
|---|---|---|---|---|---|---|---|
| w1_016 | 16 | 24 (release@88) | 0.130 (fire@5 iron) | 88 % | 69 % | 93 % | 77 % |
| w1_017 | 17 | 22 (reelStart@28, anchor fire@120) | 0.190 (fire@5 box) | 100 % | 100 % | 97 % | 51 % |
| w1_018 | 18 | 22 (anchor fire@160, release@271) | 0.180 (fire@5 barrel) | 100 % | 100 % | 91 % | 65 % |
| w1_019 | 19 | 20 (iron reelStart@305, release@371) | 0.070 (lever fire@200) | 76 % | 43 % | 93 % | 40 % |
| w1_020 | 20 | 15 (anchor fire@80, saw timing) | 0.070 (lever fire@300) | 81 % | 47 % | 97 % | 30 % |

Outside the slot bands:
- w1_016: ±12 t is 77 % (band 50–70 %). The tightest window (24) is in band.
- w1_018: the tightest window is 22 ticks (band 15–20) and ±12 t is 65 % (band 45–60 %). A 20-tick version fuzzed at 89 %, under the 90 % bar.
- w1_019: ±12 t is 40 % (band 45–60 %). The tightest window (20) is in band, at the loose edge.
- w1_020: ±12 t is 30 % (band 40–60 %). The tightest window (15) is in band, but it is only ±7 t, so ±12 t jitter often misses it.

#### Engine behaviour relied on / found
- Reel commands sent before the hook attaches are ignored. A reelStart close to the attach tick (about 15 ticks after the fire) makes the fire window tiny, so the reels start ≥ 15 ticks after the fire.
- Payloads over 3 kg (iron ball) cannot be lifted by the reel, but a rope joint to a moving (kinematic) anchor has unbounded force and drags the ball over a 0.5 m lip (w1_016).
- Boom barrel: impact ignition needs mass × approach speed ≥ 6 N·s. A blast from above presses a box into its shelf (it does not move), but a blast from the side rolls a ball off (w1_018).
- A seesaw plank (no limits) launches a box almost straight up off its short arm. A funnel (posts, steel slope, rubber deflector) is needed to put a falling iron ball onto the long arm reliably (w1_016, w1_020).
- A rubber ball in a bin bounces unpredictably: replaced with an iron ball in w1_019.
- When the only timing that matters is the gap between a retarget and a release, the two single-command windows equal that gap window and combined jitter costs fuzz. About 22 ticks keeps fuzz ≥ 90 %. Windows tied to the level clock (saw phase, moving anchor) fuzz better.
- No element misbehaved, so no Requests were added.

#### Art notes
- w1_016: crane trolley on an overhead rail (the moving anchor); steel funnel with a rubber bumper; the iron shelf has a small riveted lip.
- w1_017: a circular saw on a vertical piston rail; sawdust on the spikes below.
- w1_018: red powder keg on a pedestal; a fire grate under the swing; the bin wall is wood planks.
- w1_019: shift-board lever on the ceiling; two sliding steel lids (bin A on the left opens, basket B on the right closes); spikes between the bins and on the left wall.
- w1_020: the boss machine. Saw on a piston, a pressure plate on the right ledge, a tall drop door, a trapdoor cradle for the iron ball, and a seesaw catapult. Light the linked parts (button → door, lever → trapdoor) in a matching colour.

## 10. World 2: Forest

Theme: sunlit treetops. Cycle A is `w2_001`–`w2_010`; the world unlocks at 20★ (manifest). New mechanics, in teaching order: **wind** and **water** (levels 1–5, built from existing zones), then **falling platforms** and **branches** (levels 6–10; the frozen phase-1 contract in `progress/TASKS.md`, built by WP AG, ADR-0020). Briefs: `levels/briefs/w2_0NN.md` (levels 6–10 belong to WP AI).

### 10.1 Difficulty curve and target bands
W2 starts a little above late W1 and rises. Baseline (W1 6–10, §9): tightest tick window 17–38, 52–98 % at ±12 ticks, fuzz 93–100 %. Bands are for `tool/difficulty_report.dart` (tightest uncapped tick window; seeded ±12-tick jitter) and `tool/fuzz_solution.dart` (200 runs, seed 1). Every level must still reach the 90 % fuzz gate (≥ 180/200). A new mechanic (slots 6 and 7) eases back a little before the climb.

| Slot | Role | Mechanic focus | Tightest ticks | ±12 t | Fuzz |
|---|---|---|---|---|---|
| 1 | Teach | Wind pushes a payload on the rope and in flight | 22–35 | 65–85 % | 97–100 % |
| 2 | Teach | Water: wood floats | 22–35 | 65–85 % | 97–100 % |
| 3 | Practice | Water sorts payloads: iron sinks, wood floats (retarget drop) | 22–32 | 60–85 % | 95–100 % |
| 4 | Practice | Wind on a balloon (rises, drifts, pops on thorns) | 22–32 | 60–85 % | 95–100 % |
| 5 | Combine | Wind + water + lever/gate | 16–26 | 55–70 % | 93–99 % |
| 6 | Introduce | Falling platform (with a W1 swing) | 22–32 | 60–80 % | 93–99 % |
| 7 | Introduce | Branch tip as a springy anchor | 20–30 | 55–75 % | 92–98 % |
| 8 | Challenge | Falling platform + wind, a hazard under the platform | 16–24 | 50–65 % | 90–97 % |
| 9 | Expert | Branch + water (+ falling platform), 3–4 moves | 15–22 | 45–60 % | 90–95 % |
| 10 | Mini-boss | All four: wind, water, falling platform, branch | 14–20 | 45–60 % | 90–95 % |

### 10.2 The ten slots
Levels 1–5 are built (§10.3); levels 6–10 were built differently (§10.6). Levels 6–10 below are the original plan, using only the contract fields: `fallingPlatform` (`position`, `size`, `angle`, `fallDelay`, default 1.0 s after a payload first touches it) and `branch` (`position` = root, `length`, `angle`, `stiffness` 2 Hz, `damping` 0.5, optional `breakForce`). A branch tip behaves like an anchor: tether a payload first, then retarget to the tip (ADR-0020).

1. **w2_001 Tailwind** (Teach, wind): reel a box up into a wind band, it swings out on the rope; release over a tall trunk into the basket. 1 move, 1 gear.
2. **w2_002 Lily Pond** (Teach, water): throw a box from a swing into a deep pond; it floats up onto the lily pad on the surface (without water it would sit below the pad). 1 move, 1 gear.
3. **w2_003 Sink or Swim** (Practice, water): drag an iron ball off a ledge into a swing, drop it into the pond by retargeting to a box (iron sinks to the creel on the bottom), then reel the box up and drop it (it floats on the pad on top). 2 moves, 1 gear.
4. **w2_004 Drifter** (Practice, wind + balloon): pull a balloon out from under a log and let go; it rises into a wind band and drifts past ceiling thorns into a nest. The reel length is the skill. 1 move, 1 gear.
5. **w2_005 Raft** (Combine, wind + water + lever): pull a lever to raise a water gate, throw a box into a pond; a breeze over the surface sails it through the gate into a roofed pen. 2 moves, 1 gear.
6. **w2_006 Stepping Stones** (Introduce, falling platform): the box must rest on a platform for a moment and then go: drop the box on a falling platform (`fallDelay` about 1.5 s) that sits over a basket in a pit; it falls away and the box drops in. A second, decoy platform over thorns teaches that anything you land on will fall. Suggested: 1–2 moves, gear above the first platform; no wind or water. Target 22–32 ticks: the window is where the box lands, not when the platform falls.
7. **w2_007 Bendy Bough** (Introduce, branch): a long horizontal branch (`length` about 3 m, `stiffness` 2 Hz, no `breakForce`) replaces the anchor of w1_003: tether a box, retarget to the branch tip; the tip dips and springs, adding bounce to the swing; release over a basket beyond a hedge. Teach that the tip moves (a stiff branch, about 4 Hz, behaves almost like an anchor). 2 moves, 1 gear on the spring-back arc.
8. **w2_008 Crumbling Ledge** (Challenge, falling platform + wind, hazard): a box sits on a falling platform above thorns (`fallDelay` about 1.0 s, started by the box landing there). The player must hook it and swing it off before the platform drops; a wind band then carries it across to a basket. Timing comes from the platform's fall and the wind drift. 2 moves.
9. **w2_009 Willow Dip** (Expert, branch + water, 3–4 moves): a branch with `breakForce` set so a wooden box hanging from its tip holds but an iron ball snaps it. Swing the box from the branch into a pond pen, then use the iron's weight to snap a second branch that blocks a gate (or drop the iron through the water to a creel). Multi-step, order matters; a falling platform may hold the iron at the start.
10. **w2_010 Canopy Run** (Mini-boss): one machine using all four: a falling-platform staircase, a branch swing over thorns, a wind band to cross a gap, and a pond with a lever gate at the end. 3–4 moves, 1–2 gears; the tightest window near 15 ticks like w1_010, with every command still centred.

### 10.3 Levels 1–5 (as built, WP AF, 2026-12-23)
Every recorded solution collects its gear and uses exactly `maxMoves`. Fuzz: 200 runs, seed 1, ±6 ticks / ±0.03 rad. Tolerance: `tool/difficulty_report.dart`, 100 runs per jitter point, seed 1; windows marked capped (`*`) are left out of "tightest".

| Level | Name | Slot | maxMoves | Tightest ticks (command) | Other windows (ticks) | Tightest angle, rad | ±0.08 rad | ±6 t | ±12 t | Fuzz |
|---|---|---|---|---|---|---|---|---|---|---|
| w2_001 | Tailwind | Teach | 1 | 25 (reel start) | reel stop 39, release 57 | 0.135 (box) | 78 % | 100 % | 69 % | 200/200 |
| w2_002 | Lily Pond | Teach | 1 | 23 (reel start) | reel stop 35, release 47 | 0.405 (box) | 100 % | 100 % | 73 % | 200/200 |
| w2_003 | Sink or Swim | Practice | 2 | 29 (iron reel start) | box shot 33; iron reel stop, box reel, release capped | 0.215 (iron) | 100 % | 100 % | 81 % | 200/200 |
| w2_004 | Drifter | Practice | 1 | 26 (reel start) | reel stop 32, release 77 | 0.310 (balloon) | 100 % | 100 % | 80 % | 200/200 |
| w2_005 | Raft | Combine | 2 | 18 (box reel start) | box reel stop 25, release 36, lever reel 45 | 0.150 (lever) | 94 % | 95 % | 60 % | 191/200 |

All five win 100 % at ±0.05 rad alone and ±3 ticks alone. Launchers: W1's crane (1.6, 2.0) in w2_001; a launcher at the top centre-left (3.0, 1.8) aiming −10..190° in w2_002 and w2_005 and at the top middle (5.0, 1.8) in w2_003; a floor launcher (1.5, 15.8) aiming up in w2_004 (the balloon rises, so the launcher sits below it).

**Against the bands:** all five sit in their bands. w2_003 and w2_004 are a little looser at ±12 ticks than w2_001 and w2_002 (80 % vs 69–73 %), but their tightest windows are about the same; the Practice levels add a payload and a step instead of tighter timing. w2_005 is the first clear step up.

### 10.4 What building W2 1–5 taught
- **Wind acts for the whole flight.** A payload keeps accelerating (`strength` m/s² sideways) while its centre stays in the zone, so a band that also covers the fall makes nearly every release win (w2_001 first drafts: 128-tick windows), and a closed basket then turns overshoots into ragged windows. Put the band where the payload hangs on the rope and keep the fall mostly outside it.
- **A payload hanging just below a band never feels it.** In w2_001 a reel that is a few ticks too short leaves the box below y 8.0 and it never swings out; this sets the reel-stop window.
- **Reel start is usually the tightest command** when the swing starts from a reel: moving it shifts both the swing's phase and its length. W2 1–5 all have their tightest window on a reel start. A start position that needs no reel (a box on a rack straight under the launcher, as in w1_010) avoids that, but in w2_005 a short anchor swing from there gave fragmented windows.
- **Floating takes time.** A wooden box dropped from about 10 m plunges about 1 m and bobs; with `drag` 2 it takes about 6–7 s from release to win (w2_002), about 5 s with `drag` 4 (w2_003). A higher drag shortens this only a little (8: about 4 s). Keep drops into water short where you can.
- **Balloons are steady.** Linear damping 1.5 makes a balloon's position on the rope settle, so the release window is wide and the reel length is what matters (w2_004).
- **A heavy payload's reel stop rarely matters.** The reel can only drag iron off its ledge; once it hangs, more reel does nothing (w2_003 reel stop window capped at 153).
- **A wall next to a drop gap acts as a backstop** and makes nearly every release win; with thorns on that wall, the swinging box hits them. Both were rejected for w2_005 in favour of a narrow stretch of open water.

### 10.5 Notes for art (WP AH) and the format
- **Water gate (w2_005):** `gate1` hangs in the water and slides up behind a roof beam; art should read as a sluice gate. Gate and beam overlap while it is open (kinematic and static bodies don't collide).
- **Underwater creel (w2_003):** target `t1` is a `basket` on the pond bottom; a creel or sunken basket would read better than the workshop basket. `pad` targets on water surfaces (w2_002, w2_003, w2_005) should look like lily pads.
- **Thorns:** spikes under the canopy (w2_004, `angle` 180) should look like brambles.
- **Trunk, logs, banks and beams** are plain `wood` and `stone` box solids; forest solid art per material is enough.
- **Format:** nothing the levels needed was missing. Two things would help later levels: a water **current** (horizontal flow inside a water zone; w2_005 uses a separate wind zone just over the surface instead), and a way to mark a level's visual **zone layering** (the wind band over water in w2_005 overlaps the water's surface).

### 10.6 Levels 6–10 (as built, WP AI, 2026-12-23)

WP AI started before the §10.2 plan reached main, so it designed slots 6–10 from the same cycle; the built levels (below) replace the plan names and layouts of §10.2 items 6–10.

Slots 6–10 of cycle A teach the two World 2 mechanisms (04-physics-spec.md §8.2, ADR-0020) and end with the cycle's mini-boss. Briefs: `levels/briefs/w2_006.md`–`w2_010.md`. Levels 1–5 (wind, water) and the full W2 plan are WP AF's; merge these rows into its W2 table. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes all gears.

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w2_006 | Rotten Plank | Introduce | Falling platform: the box rests on a rotten plank (1.5 s) over fire; hook it in time, and the plank's drop starts the swing that throws it into the basket | 1 | 1 | 200/200 (100 %) |
| w2_007 | Short Fuse | Practice | Two planks with different delays (1.2 s, 3.5 s) set the order; the shot that saves the ball lets go of the box mid-swing | 2 | 1 | 200/200 (100 %) |
| w2_008 | Springy Bough | Introduce | Branch: retarget a reeled-up box to the bough tip, swing and throw it into a nest on a high ledge under thorns | 2 | 1 | 196/200 (98 %) |
| w2_009 | Heavy Heart | Combine | Branch `breakForce`: a crate rests on a bough under a roof; only the jerk of a swinging iron ball (started by a rotten plank) snaps it, dropping crate and iron into the basket | 2 | 1 | 200/200 (100 %) |
| w2_010 | Storm Canopy | Mini-boss | All of it: plank fuses order the payloads, a gust over the roof nest blows slow drops off, the iron snaps the bough over its bin | 3 | 1 | 200/200 (100 %) |

Puzzle requirements: the falling platform's delay matters in w2_006, w2_007, w2_009 and w2_010 (a timer from spawn); a branch snapping is the point of w2_009 and the last stage of w2_010.

Tolerance (`tool/difficulty_report.dart`, defaults, seed 1; same method as §9; measured on `93d3ff6` plus these levels). Fire ticks bound by tick 0 are left out, as in §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t |
|---|---|---|---|---|---|---|---|
| w2_006 | Introduce | 28 (release) | 0.185 (box) | 100 % | 100 % | 100 % | 100 % |
| w2_007 | Practice | 28 (release; ball shot 29) | 0.130 (ball) | 100 % | 84 % | 100 % | 100 % |
| w2_008 | Introduce | 28 (tip shot, release) | 0.230 (tip) | 100 % | 100 % | 97 % | 70 % |
| w2_009 | Combine | 26 (tip shot) | 0.145 (tip) | 100 % | 90 % | 100 % | 94 % |
| w2_010 | Mini-boss | 20 (iron shot; tip shot 23) | 0.140 (tip) | 100 % | 86 % | 100 % | 74 % |

Read against §9: by the tightest window, slots 6–8 sit at w1_009's level (28 vs 30 ticks), w2_009 between w1_008 and w1_009, and the mini-boss just looser than w1_010 (20 vs 17 ticks) with a similar ±12-tick rate (74 % vs 68 %). w2_006 and w2_007 are 100 % at ±12 ticks, more forgiving than late W1 under that measure; w2_008 drops to 70 % because it chains five timed commands. No playtest yet.

Engine behaviour these levels rely on:
- **A payload resting on a falling platform at spawn touches it at tick 0**, so the fall comes exactly `round(fallDelay × 60)` ticks after the level starts. A falling platform drops through solids and blocks the hook while it falls.
- **Retargeting a held payload to a branch tip anchors it with the current distance as the rope length**; a fast payload then jerks the rope taut. The jerk, not the static weight, is what exceeds `breakForce` in w2_009 and w2_010 (an iron ball weighs ~38 N; both use 85 N). Near the threshold the outcome flips from tick to tick, so keep the recorded shot in the middle of the snapping window.
- **Wind on a resting payload:** 6 m/s² is less than wood friction (0.8 × g), so the crate stays on the w2_010 nest once it has stopped.

### 10.7 Levels 11–15 (as built, WP AL, 2026-12-24)

Briefs: `levels/briefs/w2_011.md`–`w2_015.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes all gears.

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w2_011 | Gale Bough | Practice (wind + branch) | Hang the box from the bough tip inside a gust: the wind leans the swing downwind (and bends the bough), so it climbs high enough to throw the box into a nest it can't reach in still air | 2 | 1 | 186/200 (93 %) |
| w2_012 | Trapdoor Pond | Practice (water + falling platform) | A plank covers the whole pond: land the box on it and wait. The landing lights the plank's fuse, it drops, and the water floats the box up onto the lily pad under it | 1 | 1 | 200/200 (100 %) |
| w2_013 | Kite String | Combine (balloon + branch) | A balloon on a bough tip is a kite: it floats above the tip on a taut string and sweeps up and over into a chimney the launcher tether can't reach | 2 | 1 | 199/200 (99.5 %) |
| w2_014 | Sorting Stream | Combine (wind over water, two payloads by tag) | Drop the iron and the crate through the same hole in a log roof: the iron sinks into the creel, a breeze over the water sails the crate to a pad in the pen (deliveries by tag) | 2 | 1 | 194/200 (97 %) |
| w2_015 | Crumbling Stairs | Challenge (falling-platform staircase) | Don't hook the box where it starts: four rotten steps walk it down on their own, and only the step you catch it on (the third, 0.17 s fuse) gives a rope length that swings between the bramble bough and the thorn hedge | 1 | 1 | 200/200 (100 %) |

Tolerance (`tool/difficulty_report.dart`, defaults, seed 1; measured on `wp/al-w2-011-015` at `fac8b3e`). Fire ticks bound by tick 0 and order-bound windows are left out of "tightest", as in §9.

| Level | Slot | Tightest ticks (command) | Other windows (ticks) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|---|
| w2_011 | Practice | 22 (reel stop) | reel start 23, tip shot 30, release 32 | 0.225 (box) | 100 % | 100 % | 91 % | 56 % | 20–28 / 55–75 % ✓ (±12 t at the low edge) |
| w2_012 | Practice | 26 (reel start) | reel stop 35, release 54 | 0.410 (box) | 100 % | 100 % | 100 % | 72 % | 20–28 / 55–75 % ✓ |
| w2_013 | Combine | 22 (release) | reel start 46; reel stop and tip shot capped (25, 24) | 0.210 (tip) | 100 % | 100 % | 99 % | 69 % | 20–28 / 55–75 % ✓ |
| w2_014 | Combine | 21 (iron reel start, iron release) | crate release 35; crate shot capped (80) | 0.130 (iron) | 100 % | 78 % | 96 % | 72 % | 20–28 / 55–75 % ✓ |
| w2_015 | Challenge | 18 (box shot) | release 20 | 0.230 (box) | 100 % | 100 % | 100 % | 56 % | 16–22 / 50–65 % ✓ |

All five are inside their cycle-B bands (progress/TASKS.md, "Cycle B"). Recorded commands are centred: every uncapped window is within ±2 ticks of symmetric (w2_011 release −14..+17, w2_013 release −10..+11, w2_015 fire −9..+8 / release −10..+9).

**Against the arc:** slots 11–14 sit at 21–26 ticks, between w2_005 (18) and w2_006–008 (28); w2_015 steps down to 18, under w2_010's 20. w2_012 is the loosest (its release window is 54 ticks: any drop into the well wins, so the skill is the reel, as in w2_002). w2_015 fuzzes at 200/200 because it has only two commands; its windows, not the fuzz, carry the difficulty.

#### Shortcuts checked
- **w2_011:** with the gust off, no reel up to 60 ticks wins; a very long reel (≥ 64 ticks, box almost at the crane) swings high enough on its own with a release window of about 8 ticks (accepted, much harder).
- **w2_012:** with the plank never falling (`fallDelay` 60 s) nothing wins; fire + release without a reel never wins.
- **w2_013:** the launcher tether alone never wins (0/3631 runs over first-shot angles, reels and releases: the balloon pops in the brambles); a tip shot without a reel leaves the balloon under the log; holding the kite pops it on the crown thorns.
- **w2_014:** with the breeze off the crate floats under the hole and never reaches the pen; an untethered crate falls with its plank onto the log roof (stuck). Accepted alternatives: crate first, then retarget to the iron; throwing the crate on its down-swing.
- **w2_015:** a sweep of fire ticks 8–260 × angles × releases (26,796 runs, outside the recorded window) found no win from steps 1, 2 or 4. A 2-move route (hook, release at once so the box stays on its step, hook again on step 3) is possible and costs a star.

#### Engine behaviour relied on or found
- **Retargeting to a tip, or tethering, takes the current distance as the rope length** (as in §10.6). In w2_011 the reel sets both swing radius and start height; the release window moves about −0.85 tick per reel tick relative to the tip shot but stays at nearly the same absolute tick. In w2_015 the box is still falling when it is hooked, so the fire tick sets the rope length continuously; thorns above and below bound it.
- **Wind is a force per unit mass** on any payload whose centre is in the zone (wood, iron and balloon alike). A box hanging in a 6 m/s² band leans about 31°, and the swing is symmetric about that leaned axis, which is what throws the box in w2_011. A resting box never slides (wood friction 0.8 g > 6).
- **Reeling to the 0.8 m minimum saturates** (w2_013) and **reeling iron stops mattering once it hangs** (w2_014: held reel until release). Both make the reel stop insensitive; use them to keep a reel from being the tightest command.
- **A `reelStart` while the hook is still in flight is ignored**: start reels at least ~15 ticks after the fire.
- **A falling plank drops through the plank below; the box riding it lands on that plank and lights its fuse** (w2_015). A plank lit by the player's landing (w2_012) works the same as one lit at spawn.
- **Hard landings need a curb:** in w2_012 a box landing on the plank at ~9 m/s bounced off a bank corner onto the thorns until the banks rose 1 m above the plank. In w2_014 rims right at a hole's edge bounced the iron out of the creel; rims 0.5 m back fixed it.
- **A balloon pressed under a plain slab keeps rolling sideways** at about 0.2 m/s and doesn't damp out (w2_013); it can roll out from under the slab. The level puts thorns under the slab. See Requests.
- **The bough barely bends under a balloon** (0.025 kg, lift about 0.09 N), so w2_013's "lift bends the bough up" does not show; under a wooden box in a gust (w2_011) the bend is visible.
- **Tooling:** several `flutter test` runs in one worktree at once clash on `build/native_assets/windows/box2d.dll` and `build/unit_test_assets`; retrying after a few seconds works. Plain `dart` on PATH (`/c/tools/dart-sdk`) fails with a native-assets error; use `bash scripts/dart.sh`.

#### Art notes
- **w2_011:** the trunk hangs from the canopy with the bough pointing left; the gust band should show as streaming leaves/air lines; the nest sits on a high ledge with a lip on the right.
- **w2_012:** `lid` is a mossy, rotten trapdoor plank set into a stone well; banks are stone curbs rising 1 m above the plank; the pad is a lily pad on dark water under the plank; floor spikes are brambles.
- **w2_013:** `canopy` is a mat of leafy branches with brambles underneath; `crown` is the thorny crown of the right-hand tree; `trunk` + bough read as one tree; `roof` over the nest is a branch or knot-hole lip with a bird's nest under it; `log` is a fallen log. While anchored to the tip the rope could read as a kite string.
- **w2_014:** the log roof reads as floating logs with a gap; rims are broken stubs or knots; t2 is a sunken wicker creel; t1 a lily pad in a pen under the logs; `plank1` a rotten plank; the breeze shows as ripples just over the water (same layering as w2_005). Tag chips "C" (crate) and "I" (iron).
- **w2_015:** four short rotten planks stepping down to the right with a crumble cue, step 3 the most rotten (short fuse); `h3` + `h6` one thorny horizontal bough with a hanging thorn knot (`h5`); the hedge is a wood post with a thorny top (`h2`) forming the basket's left wall; `h4` a bramble strip on the right wall; `h1` brambles across the floor.

### 10.8 Levels 16–20 (as built, WP AM, 2026-12-24)

Briefs: `levels/briefs/w2_016.md`–`w2_020.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes all gears.

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w2_016 | Windbreak | Challenge | Branch `breakForce` + wind: the brittle bough is the lid over the crate's nest; hang the iron from it over its creel so the snap both opens the nest and drops the iron home, then reel the crate into a gust that blows it into the open nest | 3 | 1 | 200/200 (100 %) |
| w2_017 | Lock Keeper | Challenge | Water + lever gate + falling platform: the crate's plank crumbles before you can open the sluice, so park the crate in a little well, pull the lever, then fish it out and swing it through the sluice onto the lily pad | 3 | 1 | 200/200 (100 %) |
| w2_018 | Hand-Off | Expert | Two branches, order matters: a cracked twig (20 N) can't catch a falling crate, so let the strong oak take the slack jerk first and pass the crate to the twig at the end of the oak swing, then throw from the twig under a roof into the nest | 3 | 1 | 199/200 (99.5 %) |
| w2_019 | Three Fuses | Expert | Three planks crumble together (1.5 / 4.0 / 5.2 s); each shot grabs the next payload and in doing so drops the one you hold: iron sinks and rolls to the creel, crate lands on the ledge, raft floats onto the pad | 3 | 1 | 200/200 (100 %) |
| w2_020 | Old Oak | Boss | One tree, two jobs: swing the crate from the bough into the hollow before the fungus shelf gives way, then pull the crown lever to raise the sluice and let an underwater current (wind inside water) roll the sunken iron into the creel | 4 | 1 | 200/200 (100 %) |

Tolerance (`tool/difficulty_report.dart`, defaults, seed 1; same method as §9; measured on `ca114f9` plus these levels). Fire ticks bound by tick 0 are left out, as in §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t |
|---|---|---|---|---|---|---|---|
| w2_016 | Challenge | 18 (lid tip shot) | 0.130 (lid tip) | 100 % | 80 % | 100 % | 55 % |
| w2_017 | Challenge | 22 (park release; reel start 28) | 0.135 (crate in the well) | 100 % | 87 % | 100 % | 64 % |
| w2_018 | Expert | 17 (oak shot) | 0.140 (twig) | 100 % | 90 % | 99 % | 59 % |
| w2_019 | Expert | 15 (raft shot; release 17) | 0.200 (iron) | 100 % | 100 % | 100 % | 58 % |
| w2_020 | Boss | 16 (bough shot) | 0.150 (lever) | 100 % | 95 % | 100 % | 50 % |

All five are inside the cycle-B bands (TASKS.md): slots 16–17 at 18 and 22 ticks (band 16–22) and 55 % / 64 % at ±12 t (band 50–65 %); slots 18–19 at 17 and 15 ticks (band 14–18), 59 % / 58 % (band 45–60 %); boss at 16 ticks (band 12–16), 50 % (band 40–55 %). Read against §10.6: every level is tighter than the cycle-A mini-boss (20 ticks, 74 %), and the boss sits with w1_010 (17 ticks).

Puzzle requirements: in w2_016 the branch snap is the point (it opens the nest); in w2_017 the falling plank forces the order (park, open, fetch); in w2_018 the order of the two branches is the puzzle; in w2_019 the three plank timers are the puzzle; w2_020 uses wind, water, falling platform, branch, lever and gate.

#### Engine behaviour relied on or found
- **Falling platform loaded at spawn** (as §10.6): the fall comes exactly `round(fallDelay × 60)` ticks after the level starts, so every stage that starts from a plank is independent of the player's earlier commands. All five levels use this to decouple stages.
- **A free iron ball falling onto a `breakForce` 85 branch snaps it** (w2_016: if the iron is not hooked, it falls on the lid, snaps it and lands in the crate's nest; stuck, reset).
- **Branch loads** (w2_018): a crate falling slack onto a tip loads it 27–220 N; passing it over near the top of a swing loads the new branch under 10 N, so a 20 N `breakForce` separates the two cleanly. A hanging iron ball loads a branch 40–70 N, too close to 85 N to use reliably.
- **Branch tips in a line** (w2_018): a shot aimed at one tip can be caught by another tip in line with it (aim magnet 0.45 m). In w2_016 the tip magnet also caught a crate shot until the crate was moved off the tip's line.
- **Water depth and drag** (w2_017): a crate dropped about 6 m into a `drag` 2 pond plunges deep and takes about 3 s to resurface. A narrow well with `drag` 10 stops it within a second, and a small wind zone at the surface (5 m/s², blowing to the wall) settles it in the corner, so the next shot always finds it in the same place.
- **Floating wood drifts** (w2_019): a box floating on the surface keeps drifting slowly, so a surface target needs about 1.2 m; a much wider one makes the release window too loose.
- **Wind inside water is a current** (w2_020): a strength-6 wind zone near the pond floor rolls a sunken iron ball at about 3 m/s. A gate must reach the pond floor to stop it.
- **Walls next to targets are backstops**: a wall beside a target widens the release window a lot (w2_016: 57 ticks against 18 with thorns on the wall). w2_016 puts thorns on the wall; w2_017's pad ends at the right wall on purpose (its tight window is the park release, not the throw).
- **Reel-dragging a heavy iron is very sensitive** (w2_016 drafts): the start tick of a drag couples strongly with every later command; replaced by a rotten perch.
- **Tools:** two `flutter test` runs at once in the same package clash on `build/native_assets/windows/box2d.dll` ("Flutter failed to delete file"). Running the tools one after another, or from private copies of the package, avoids it. (Tooling note, not an engine bug; no Request.)
- No Requests were needed; no engine changes.

#### Art notes
- **w2_016 Windbreak:** the lid is a long thin brittle bough over a nest on a tree stump (rims as twigs); the rotten perch top left holds the iron; the gust as streaks blowing left under the crane; a creel by the right wall, with thorns on the wall above it and on the floor.
- **w2_017 Lock Keeper:** a stone dam splits the scene; the sluice is a wooden gate in it that slides up into the dam's top; the lever hangs from the roof beside the crane; the well is a narrow stone-lined pool by the left wall with a little swirl (the eddy) at its surface; the right pond has a lily pad against the wall; thorns on the dry floor between the well and the dam; the crate starts on a rotten plank.
- **w2_018 Hand-Off:** a thick oak limb, a visibly cracked thin twig on the right wall, a nest under a small roof, a stump post, thorns along the floor.
- **w2_019 Three Fuses:** three crumbling planks (smoulder or cracks could hint at which goes first), a creel rim post standing in the pond, a lily pad target, a stone bank, a mossy ledge on the left wall.
- **w2_020 Old Oak:** trunk, hollow and lip read as one oak; the sluice is a root gate that slides 4 m up into the trunk; the current shows as water streaks along the pond floor; t2 is a creel; thorns in the crown; the fungus plank is a bracket fungus; the lever handle hangs from the crown at (5.0, 1.0–2.0).

## 11. World 3: Factory

Theme: brass and steam. Cycle A is `w3_001`–`w3_010`, cycle B `w3_011`–`w3_020`; the world unlocks at 45★ (manifest). Mechanics, in teaching order: **conveyor** and **electric barrier** (levels 1–5), then **pulley** and **cog** (levels 6–10; ADR-0021, 04-physics-spec.md §8.3). Slots and target bands: `progress/TASKS.md`, "World 3 (Factory), phase 1".

### 11.1 Levels 1–5 (as built, WP AP, 2026-12-24)

Briefs: `levels/briefs/w3_001.md`–`w3_005.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

#### Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_001 | Assembly Line | Teach | Conveyor: the basket is under a spiked roof; drop the box on the open part of the belt and it is carried in | 1 | 1 | 200/200 (100 %) |
| w3_002 | Clean Cut | Teach | Electric barrier: it cuts the rope, not the box, so it does the release; the reel sets the speed at the cut | 1 | 1 | 200/200 (100 %) |
| w3_003 | Hitch a Ride | Practice | The belt brings the box out of a tunnel and throws it off the end; the moment you hook it sets the rope length | 1 | 1 | 200/200 (100 %) |
| w3_004 | Power Cut | Practice | Pulsed barrier as a clock: cross in the dark, and the power coming back cuts the rope at the far end of the swing | 2 | 1 | 200/200 (100 %) |
| w3_005 | Night Shift | Combine | One lever slides in the stopper plate and shuts the loading hatch, so the box must be on the belt first | 2 | 1 | 196/200 (98 %) |

#### Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

Fire ticks bound by tick 0 and capped windows are left out of "tightest", as in docs/07 §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_001 | Teach | 26 (reel start) | 0.310 (box) | 100 % | 100 % | 100 % | 73 % | 24–34 / 65–85 % ✓ |
| w3_002 | Teach | 25 (reel start, reel stop) | 0.200 (box) | 100 % | 100 % | 100 % | 74 % | 24–34 / 65–85 % ✓ |
| w3_003 | Practice | 20 (release; fire 30) | 0.290 (box) | 100 % | 94 % | 100 % | 77 % | 20–30 / 60–80 % ✓ (ticks at the low edge) |
| w3_004 | Practice | 24 (anchor shot) | 0.250 (anchor) | 100 % | 100 % | 100 % | 78 % | 20–30 / 60–80 % ✓ |
| w3_005 | Combine | 21 (reel start, reel stop) | 0.100 (lever) | 100 % | 67 % | 98 % | 69 % | 18–26 / 55–70 % ✓ (±12 t near the high edge) |

Every tightest window is centred within ±1 tick. The w3_003 fire window is −12..+17.

#### Shortcuts checked
- **w3_001:** belt stopped: the recorded solution fails; 7/1,103 reel/release combinations still tumble in (single-tick wins). No reel: 0/36.
- **w3_002:** barrier removed: the recorded solution never lets go. A hand release at about the cut does the same job (accepted; 28-tick window without the barrier).
- **w3_003:** belt stopped: the box can't be hooked under the tunnel roof (0/488). Before the roof, a reel could drag the box off a stopped belt.
- **w3_004:** always-live barrier 0/375, no barrier 0/375 (both over reel stops and anchor-shot ticks), launcher rope only 0/248. Hand release at the far end works, but only after a dark crossing.
- **w3_005:** lever first 0/36, box without lever 0/646, unlinked lever 0/749 with hand releases; recorded idea with belt stopped, no barrier or unlinked lever 0/36 each.

#### Engine behaviour relied on or found
- **Round payloads ride a belt at a third of its speed.** On a 2 m/s belt a box moves at 2.0 m/s, but an iron or rubber ball rolls and settles at about 0.7 m/s. All five levels use a box.
- **The barrier cuts as soon as the rope crosses it.** With a vertical barrier that starts near the launcher's height, the cut comes when the payload's centre passes its x, wherever it is on the arc. The cut is an exact release, so the reel carries the difficulty: only (reel stop − reel start) matters, both windows are equal, and a 25-tick window gives about 74 % at ±12 t.
- **A pulsed barrier has no phase field.** The first `onTicks` of every period from tick 0 are live, so the player waits for the clock; the first usable shot in w3_004 is about 3.6 s in.
- **To make a barrier necessary, use the cut as the release.** As a plain obstacle, removing it only makes a level easier. In w3_004 the dark crossing and the live cut are both needed.
- **Lever handles have no aim magnet.** The angle window is about 0.4 m / distance (0.100 rad at 3.7 m, 0.040 rad at 9 m), so keep levers within about 6 m of the launcher.
- **Walls are backstops** (as in W2): w3_003 went from about 70 release ticks to 20, and w3_004 from winning nearly everywhere to 24, with spikes on the right wall.
- **A box dropped about 10 m onto a belt tumbles once** (up to about 0.5 m) before it rides. Low roofs over the landing spot are risky; keep about 1.9 m between belt and roof edge.
- No element misbehaved in a way that needs a Request.

#### Art notes
- w3_001: the roof is a machine housing with spikes on top; the belt runs into it like a tunnel. The basket is a parts bin.
- w3_002, w3_005: the barrier needs an emitter at each end (steel posts); it hangs free in the air.
- w3_003: the tunnel roof is the mouth of a chute on the left wall; the bar under the launcher is a spiked girder.
- w3_004: the barrier should show its dark phase (dim emitters) and a cue just before it goes live.
- w3_005: `plate` is a stopper on a rail along y 13.8 and `hatch` a sliding steel lid that parks inside the hood (it sticks out about 1 m on the left when open). Mark lever, plate and hatch in one colour. The belt's arrows point left.

### 11.2 Levels 6–10 (as built, WP AQ, 2026-12-24)

Briefs: `levels/briefs/w3_006.md`–`w3_010.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

#### Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_006 | Dumbwaiter | Introduce | Pulley: the iron can't be lifted, but on one platform its weight brings the crate up the other shaft | 2 | 1 | 200/200 (100 %) |
| w3_007 | Big Wheel | Introduce | Cog: the wheel scoops up the iron and carries it over the top into the basket | 1 | 1 | 199/200 (99.5 %) |
| w3_008 | Stop the Line | Challenge | Dead man's switch: a weight on the plate runs the belt under the barrier; lift the weight off to stop the crate on the pad | 2 | 1 | 189/200 (94.5 %) |
| w3_009 | Rush Order | Expert | The cog kicks the iron off the lift, so both crates must be out before it sinks; the shot at the second drops the first | 3 | 1 | 190/200 (95 %) |
| w3_010 | Grand Works | Mini-boss | The barrier guards the crate: lift it through with the iron, take it, then one lever starts the cog and belt that deliver the iron | 3 | 1 | 185/200 (92.5 %) |

#### Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_006 | Introduce | 28 (second reel start) | 0.215 (crate) | 100 % | 100 % | 100 % | 62 % | 22–32 / 60–80 % ✓ (±12 t near the low edge) |
| w3_007 | Introduce | 27 (reel start, release) | 0.335 (iron) | 100 % | 100 % | 99 % | 75 % | 22–32 / 60–80 % ✓ |
| w3_008 | Challenge | 18 (first release) | 0.210 (weight, second shot) | 100 % | 100 % | 96 % | 64 % | 16–24 / 50–65 % ✓ (±12 t at the high edge) |
| w3_009 | Expert | 19 (first reel start) | 0.170 (iron) | 100 % | 85 % | 96 % | 58 % | 15–20 / 45–60 % ✓ (both near the loose edge) |
| w3_010 | Mini-boss | 18 (second reel start) | 0.160 (lever) | 100 % | 100 % | 94 % | 49 % | 13–18 / 40–55 % ✓ (ticks at the loose edge) |

The tightest windows of w3_007–w3_010 are centred within 2 ticks; w3_006's second reel start is −11..+16.

#### Shortcuts checked
Win counts are over grids of angles, reels and releases, not proofs.
- **w3_006:** crate shots without the iron 0/756; pulley travel 0.05 m 0/756.
- **w3_007:** wheel stopped 0/589. Accepted: a very early release rolls the iron off the roof into the same ramp.
- **w3_008:** single-move variants 0/460. Catching the crate with the rope: 0/378 with the barrier, 12/378 without it.
- **w3_009:** same grid: unchanged 66/110, cog stopped 0/110, pulley travel 0.05 m 0/110. Accepted: releasing the first crate by hand before the third shot (20/20, same moves).
- **w3_010:** direct shots at the crate 0/882 with the barrier, 99/882 without it. Recorded idea with the pulley, cog or belt disabled: 0/5 each (5/5 unchanged). Iron and crate shots without the lever: 0/56. Accepted: lever first, then a race against the cog (21/63 crate-shot times, same moves).

#### Engine behaviour relied on or found
- **A loaded platform sinks at spawn.** Any crate outweighs an empty platform, so put a solid plinth under the crate, level with the platform's underside or top.
- **Iron landing on B throws the crates on A up** by 1–3 m, more from a higher drop. Inside a shaft they land back on the platform.
- **A cog under platform B makes a timed lift.** Teeth that reach above the platform's lowest position push the iron off after about 0.3–2 s, and the lift sinks. Leave more than 0.8 m between cog and wall or the iron wedges.
- **A cog can lift iron like a Ferris wheel.** Radius 2.2 m, 6 teeth, 45°/s, a ramp ending just above hub height and a slanted guard near the tips. With 8 teeth the ball rides on the tips and falls back.
- **A row of small cogs doesn't work as a roller table:** a crate sticks in the dips.
- **A rolling iron ball crosses a stopped belt.** Let it hit a baffle first if the belt must matter. On a running belt it moves at a third of the belt's speed (3 m/s belt, 1.0 m/s ball), as AP found.
- **A weight dropped on a button bounces** and switches the link off and on for a moment. A straight, repeatable drop keeps the timing stable.
- **Spikes on a wall next to a target** are a fine dial for release and reel windows: in w3_010 a 0.6 m strip cut the reel start from about 30 to 18 ticks.
- No element misbehaved in a way that needs a Request.

#### Art notes
- w3_006, w3_009, w3_010: the platforms run inside shafts, with at least 1.3 m clear above their highest point. The plinth should read as the shaft's floor.
- w3_007: the wheel is the level's landmark, 4.4 m across; the ramp and curb form a hopper. Give the slanted guard the look of a sheet-metal cover.
- w3_008: `plate` and `belt` need one shared colour, and the belt should look dead when stopped. The barrier runs across the belt like a safety curtain, with emitters at x 3.0 and 9.7.
- w3_009, w3_010: show the bins t2 as scrap bins for iron and t1 as crate baskets (`accepts` is by tag).
- w3_010: mark lever, cog and belt in one colour. The baffle hangs from the centre shaft.

### 11.3 Levels 11–15 (as built, WP AR, 2026-12-24)

Briefs: `levels/briefs/w3_011.md`–`w3_015.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear. Bands: `progress/TASKS.md`, "World 3 (Factory), phase 2".

#### Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_011 | Featherweight | Practice | Geared pulley (3 : 1): a light box on the long side lifts a heavy barrel that the rope can't reach | 1 | 1 | 200/200 (100 %) |
| w3_012 | Top Dead Centre | Practice | A lever stops the cog; stop it with a tooth gap at the top and it is the shelf the box must rest on | 2 | 1 | 196/200 (98 %) |
| w3_013 | Going Down | Combine | Take the counterweight away and the lift sinks through the belt, which peels the hidden box off the platform; then send the counterweight after it | 2 | 1 | 197/200 (98.5 %) |
| w3_014 | Lights Out | Combine | A live wire across the whole room: the cog deals the box out as the wire goes dark, and the wire coming back lets go of it | 1 | 1 | 200/200 (100 %) |
| w3_015 | Switchyard | Challenge | One lever stops the feed belt and starts the lower line: take the crate out of the queue, let the barrel ride home, switch last (deliveries by tag) | 2 | 1 | 200/200 (100 %) |

#### Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

Fire ticks bound by tick 0 and capped windows are left out of "tightest", as in docs/07 §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_011 | Practice | 23 (release) | 0.305 (box) | 100 % | 100 % | 100 % | 73 % | 20–28 / 55–75 % ✓ (±12 t near the high edge) |
| w3_012 | Practice | 25 (box reel start; box reel stop 29, lever reel 33) | 0.115 (lever) | 100 % | 71 % | 97 % | 69 % | 20–28 / 55–75 % ✓ |
| w3_013 | Combine | 24 (anchor shot, release) | 0.195 (box) | 100 % | 100 % | 99 % | 66 % | 18–26 / 55–70 % ✓ |
| w3_014 | Combine | 21 (reel start) | 0.190 (box) | 100 % | 100 % | 100 % | 68 % | 18–26 / 55–70 % ✓ (±12 t near the high edge) |
| w3_015 | Challenge | 16 (release) | 0.120 (lever) | 100 % | 70 % | 100 % | 59 % | 16–22 / 50–65 % ✓ (ticks at the low edge) |

Every tightest window is centred within ±1 tick. Off-centre: w3_011 reel start −13..+32 and reel stop −38..+13, w3_012 lever reel −12..+20, w3_014 box shot −41..+26 and reel stop −12..+19.

w3_015 has only one tight command, so its ±12 t rate follows the release window alone; the rest of its difficulty is the order.

#### Shortcuts checked
- **w3_011:** `ratio` 1: 5/836 reel/release combinations, in two short bursts; the recorded idea fails. `ratio` 1.3 already lifts the barrel (118/836). The barrel is out of rope range and behind the roof.
- **w3_012:** cog never stopped 0/1,111. The stopping moment is forgiving: a little over half of all moments work.
- **w3_013:** belt stopped 0/204, pulley held (`travel` 0.1) 0/204, launcher rope only 0/225. A draft without `cover` let p2 be thrown straight into the basket.
- **w3_014:** cog stopped 0/704, wire always live 0/15, wire removed and no hand release 0/36, no reel 0/81. **Accepted and easier:** letting go by hand before the wire returns wins at any release tick from 235 to 288 after the recorded reel (54 ticks). The player can only find it after hooking in the dark, but it does mean the cut is not strictly needed.
- **w3_015:** lever first 0/756. Lever unlinked 2/4,214 (the crate tumbles along the stopped line); drafts without the chute wall or with the line running right had many more. Untouched, the level fails at tick 241.

#### Engine behaviour relied on or found
- **A pulley platform sinks through a belt and leaves its load on it** (w3_013). The box touches the belt while the platform is still passing, tilts about 3° and rides off cleanly.
- **A sill level with a pulley platform's top carries its load at the start** (w3_011). Without it the loaded side sinks as soon as the level starts.
- **A balanced pulley holds exactly** (two wooden boxes, `ratio` 1), and starts to move as soon as the reel takes weight off one side, before the box has left the platform.
- **A 6-tooth, 1.5 m cog holds a wooden box between two teeth**, also at up to about 20° of tilt. 8 teeth leave gaps too narrow for a 0.8 m box at that radius.
- **A box on a turning cog leaves it in about 1.5 s at 60°/s** and lands on a tray in the same place every run, because the cog starts from tick 0. At 80°/s it overshoots.
- **A crate that tips off a belt end keeps spinning on the rope** (about 95°/s) and turns that spin into a sideways kick when a corner lands. Run the next belt against the kick: w3_015's line runs left for that reason.
- **A horizontal barrier under the launcher is a clock for every rope below it.** The cut comes at a fixed tick, so the hook tick hardly matters (68-tick window) and the reel start carries the timing.
- No element misbehaved in a way that needs a Request.

#### Art notes
- w3_011: show the 3 : 1 gearing with a small and a large wheel. The sill is a bracket under platform A; t1 floats at the top of A's travel (a marked dock).
- w3_012: the pad t1 sits on the cog's top, so it should read as a painted zone, not as a plate. `guard` is a hanging bumper.
- w3_013: the belt needs to read as a grid or rollers that the platform passes through. `cover` and `hood` are spiked housings.
- w3_014: emitters on both walls at y 4.4; a cue before the wire goes live matters more here than in w3_004.
- w3_015: mark lever, `feed` and `line` in one colour, and show `line` clearly stopped. Tag chips "C" (crate) and "B" (barrel).

### 11.4 Levels 16–20 (as built, WP AS, 2026-12-24)

Briefs: `levels/briefs/w3_016.md`–`w3_020.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear. Bands: `progress/TASKS.md`, "World 3 (Factory), phase 2".

#### Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_016 | Live Wire | Challenge | Pulley as a counterweight: the wire cuts ropes, not crates, so an iron ball on the far platform pushes the crate up through it | 2 | 1 | 200/200 (100 %) |
| w3_017 | Buffer Stop | Challenge | The barrier releases the crate too fast; the moving wall must be in front to stop it over the basket | 2 | 1 | 200/200 (100 %) |
| w3_018 | Handle with Care | Expert | Chain reaction: barrier drops a barrel on the belt, flame, blast, iron ball, seesaw, crate in the basket | 2 | 1 | 194/200 (97 %) |
| w3_019 | Double Duty | Expert | One iron ball, two jobs: off the lift it lowers the crate out of its cage, on the plate it opens the lid | 3 | 1 | 200/200 (100 %) |
| w3_020 | Main Drive | World boss | One machine: barrier drops crate 1 on the belt, a lever starts belt and cog, the cog bridges the gap to the lift, the lift raises crate 2 through a live wire | 4 | 1 | 184/200 (92 %) |

#### Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

Fire ticks bound by tick 0 and capped windows are left out of "tightest", as in docs/07 §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_016 | Challenge | 20 (crate reel start) | 0.220 (crate) | 100 % | 100 % | 100 % | 53 % | 16–22 / 50–65 % ✓ |
| w3_017 | Challenge | 17 (anchor shot) | 0.310 (anchor) | 100 % | 100 % | 100 % | 58 % | 16–22 / 50–65 % ✓ |
| w3_018 | Expert | 16 (anchor shot) | 0.300 (barrel) | 100 % | 100 % | 98 % | 53 % | 14–18 / 45–60 % ✓ |
| w3_019 | Expert | 17 (last release) | 0.100 (crate) | 100 % | 64 % | 100 % | 52 % | 14–18 / 45–60 % ✓ |
| w3_020 | Boss | 14 (anchor shot) | 0.125 (crate 2) | 100 % | 77 % | 94 % | 52 % | 12–16 / 40–55 % ✓ |

Tightest windows: −9..+10, −8..+8, −8..+7, −7..+9 and −8..+5. The boss's is 1.5 ticks off centre: one tick earlier centres it, but fuzz drops to 177/200. Boss fuzz (184) is the closest number to a limit in this set. Boss shot windows: 0.375, 0.310, 0.220 (lever), 0.125 rad.

#### Shortcuts checked
Counts are wins / combinations tried on a grid, so 0 means "none found", not a proof.

- **w3_016:** crate hooked directly 0/735; the same without the wire 13/315.
- **w3_017:** wall removed 0/36 (recorded idea) and 0/1156 (hand releases); barrier removed 0/282, but a hand release at about the cut does the same job (accepted); one move 0/132; no waiting for the wall 1/495.
- **w3_018:** belt stopped 0/407, barrier off 0/110, burner off 0/110; launcher rope only 0/180; iron first 0/129, 0/43, 0/407; crate directly 0/22.
- **w3_019:** caged crate first 0/800; lift nearly fixed 0/21; plate unlinked 0/115. A two-move throw from the launcher rope won 37/216 on a fine grid (the crate landed on the fence top and slid in); spikes on the fence closed it (0/1066, 0/216, 0/73).
- **w3_020:** barrier off, cog removed, cog stopped, belt stopped, lever left alone 0/9 each; lift fixed 0/99; crate 2 before the lever 0/840 (282/840 without its wire); crate 1 onto the belt without the anchor 0/1952; crate 1 to the lift without the lever 0/6318. Accepted: lever first, a hand release at the anchor (10/41), later barrier pulses.

#### Engine behaviour relied on or found
- **Pulley platforms pass through solids, payloads don't.** A static sill or shelf whose top is level with a platform holds the load until the other side is loaded.
- **A stopped cog is a wall, a turning one is a bridge.** A crate leaves the belt at 1.8 m/s and rides over the turning cog; with a gap wide enough the cog is needed. Cog contact is a little chaotic: single ticks inside a window can fail, which is what costs the boss its fuzz.
- **A clock-bound release gives an independent window.** When a pulsed barrier (or a moving wall) fixes the release time, only the anchor shot matters: 14–17 ticks give 52–58 % at ±12 t with fuzz 184–200. Two commands coupled only by their gap did worse on fuzz at the same window.
- **A payload right under the launcher can't be swung from it.** That makes the anchor necessary without extra walls (w3_017, w3_018, w3_020).
- **Flat tops are landing spots.** Fences and hoods need spikes on top, or crates land there and slide in.
- **A barrel explodes on impact** at about 7.9 m/s or more.
- No element misbehaved in a way that needs a Request.

#### Art notes
- w3_016: emitters on both pit walls; the lift needs a visible cable from the pit to the left shaft.
- w3_017: the moving wall is a sprung buffer on a vertical rail; show the rail over its full 5.6 m.
- w3_018, w3_020: the pulsed barrier needs a cue just before it goes live. The burner sits in the tunnel mouth under a flue.
- w3_019: crane rail at the top for the trolley; the plate and the lid should share a colour.
- w3_020: draw belt, cog and lift as one drive train, with a shaft or cable from the lever.
- w3_018 and w3_020 open the same way (reel up, retarget in the dark, cut on the pulse); different dressing will help them read as different rooms.
