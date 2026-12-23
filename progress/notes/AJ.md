# WP AJ notes: W1 levels w1_011–w1_015

Rows for docs/07 (the integrator merges them into §9/§10). Briefs: `levels/briefs/w1_011.md` … `w1_015.md`.

## Level table (docs/07 style)

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_011 | Ceiling Trolley | Teach | Moving anchor: retarget onto a ceiling trolley as it passes over the box; it carries the box over a stone wall to the basket | 2 | 1 | 198/200 (99 %) |
| w1_012 | Heavy Foot | Teach | Pressure plate: only the iron is heavy enough to hold the plate down; that slides the lid off the basket for the box | 2 | 1 | 200/200 (100 %) |
| w1_013 | Catapult | Practice | Seesaw: drop the iron on the plank's free arm and the box on the other end is thrown up onto a high ledge | 1 | 1 | 200/200 (100 %) |
| w1_014 | Bounce House | Practice | Spring pad: the iron is too heavy to hoist and the ledge is out of the rope's reach; drop it from the end of a swing onto the pad and it bounces up | 1 | 1 | 200/200 (100 %) |
| w1_015 | Cellar Door | Combine | Two payloads: the light box goes onto the plate to open the cellar door, then the iron pendulum is swung in under the roof through the door | 2 | 1 | 186/200 (93 %) |

## Tolerance table (docs/07 §10.6 columns; `tool/difficulty_report.dart`, seed 1, 100 runs per point)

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

## Engine behaviour relied on / found

No engine bugs found; no Requests added. Everything below works as docs/04 and docs/05 describe.
- **Reel stall on the iron ball** (w1_014, w1_015, also w1_012 and w1_013): the reel's 30 N cap is below the iron's weight (37.7 N), so with the iron hanging the reel only pulls in while the rope tension drops below 30 N, i.e. when the swing is wider than about 37° from the vertical. An iron that starts within ~35° of the vertical under the launcher therefore swings as a plain pendulum after `reelStart`, with no `reelStop` needed; that makes the swing independent of the reel timing. A wider start lets the reel pump the swing (rope shortens at the turning points).
- **Hand-stopped reels on a rolling iron are fragile**: when `reelStop` comes while the iron is still rolling along its shelf, the roll speed sets the whole swing, and the windows shrink to 3–5 ticks (first w1_014 drafts).
- **Spring pad**: the impulse (Δv = power / mass) is added on top of the contact response, so the bounce comes out at roughly 45° off the pad normal for a wooden box falling onto a tilted pad, and a box falling 12 m (≈ 15 m/s, 0.25 m per tick) partly tunnels into the 0.25 m pad and bounces chaotically. A round iron ball dropped about 1 m bounces the same way every time (power 40 N·s, angle 8° gives v ≈ (2.8, −9.9) m/s).
- **Seesaw with a pivot above the plank**: `seesaw` accepts a pivot 2 m above the plank, which turns it into a hanging swing-board. With the pivot level with the plank, a box resting on the far end is thrown up and *back* (its centre of mass is above the plank line); with the high pivot it is thrown up and away from the impact (w1_013).
- **Held payload blocks shots**: a box hanging under the launcher blocks shots that leave the launcher downward (w1_015); an iron near a shot line hooks the shot through the 0.25 m payload assist radius and hides a box behind it (w1_013).
- **Plate threshold below a box's mass**: `massThreshold` 0.3 kg lets the 0.38 kg box hold a plate (w1_015).
- **Gate sliding into the floor**: a door with `openOffset` straight down slides through the static floor (kinematic body, no contact with static solids) and stays hidden there (w1_015).

## Art notes
- w1_011: the moving anchor should read as a trolley on a ceiling rail (draw the rail along y 3.0 from x 2.0 to 8.2).
- w1_012: the lid over the basket is a horizontal gate that slides right into the wall pocket.
- w1_013: the seesaw plank hangs from a pivot 2 m above it; draw the pivot post/hanger (two straps from (4.8, 10.0) to the plank), not a fulcrum under the plank. The stone blocks under its ends are rests.
- w1_014: launcher low on the left (3.0, 12.0) — a wall-mounted crane, not the usual ceiling crane.
- w1_015: the cellar door is a tall gate (y 7.4–16.0) that sinks into the floor; the roof over the cellar is stone.
