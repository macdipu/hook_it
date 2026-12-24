# WP AQ notes: W3 levels w3_006–w3_010

Rows for docs/07 (the integrator merges them). Briefs: `levels/briefs/w3_006.md` … `w3_010.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

## Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_006 | Dumbwaiter | Introduce | Pulley: the iron can't be lifted, but on one platform its weight brings the crate up the other shaft | 2 | 1 | 200/200 (100 %) |
| w3_007 | Big Wheel | Introduce | Cog: the wheel scoops up the iron and carries it over the top into the basket | 1 | 1 | 199/200 (99.5 %) |
| w3_008 | Stop the Line | Challenge | Dead man's switch: a weight on the plate runs the belt under the barrier; lift the weight off to stop the crate on the pad | 2 | 1 | 189/200 (94.5 %) |
| w3_009 | Rush Order | Expert | The cog kicks the iron off the lift, so both crates must be out before it sinks; the shot at the second drops the first | 3 | 1 | 190/200 (95 %) |
| w3_010 | Grand Works | Mini-boss | The barrier guards the crate: lift it through with the iron, take it, then one lever starts the cog and belt that deliver the iron | 3 | 1 | 185/200 (92.5 %) |

## Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_006 | Introduce | 28 (second reel start) | 0.215 (crate) | 100 % | 100 % | 100 % | 62 % | 22–32 / 60–80 % ✓ (±12 t near the low edge) |
| w3_007 | Introduce | 27 (reel start, release) | 0.335 (iron) | 100 % | 100 % | 99 % | 75 % | 22–32 / 60–80 % ✓ |
| w3_008 | Challenge | 18 (first release) | 0.210 (weight, second shot) | 100 % | 100 % | 96 % | 64 % | 16–24 / 50–65 % ✓ (±12 t at the high edge) |
| w3_009 | Expert | 19 (first reel start) | 0.170 (iron) | 100 % | 85 % | 96 % | 58 % | 15–20 / 45–60 % ✓ (both near the loose edge) |
| w3_010 | Mini-boss | 18 (second reel start) | 0.160 (lever) | 100 % | 100 % | 94 % | 49 % | 13–18 / 40–55 % ✓ (ticks at the loose edge) |

The tightest windows of w3_007–w3_010 are centred within 2 ticks; w3_006's second reel start is −11..+16.

## Shortcuts checked
Win counts are over grids of angles, reels and releases, not proofs.
- **w3_006:** crate shots without the iron 0/756; pulley travel 0.05 m 0/756.
- **w3_007:** wheel stopped 0/589. Accepted: a very early release rolls the iron off the roof into the same ramp.
- **w3_008:** single-move variants 0/460. Catching the crate with the rope: 0/378 with the barrier, 12/378 without it.
- **w3_009:** same grid: unchanged 66/110, cog stopped 0/110, pulley travel 0.05 m 0/110. Accepted: releasing the first crate by hand before the third shot (20/20, same moves).
- **w3_010:** direct shots at the crate 0/882 with the barrier, 99/882 without it. Recorded idea with the pulley, cog or belt disabled: 0/5 each (5/5 unchanged). Iron and crate shots without the lever: 0/56. Accepted: lever first, then a race against the cog (21/63 crate-shot times, same moves).

## Engine behaviour relied on or found
- **A loaded platform sinks at spawn.** Any crate outweighs an empty platform, so put a solid plinth under the crate, level with the platform's underside or top.
- **Iron landing on B throws the crates on A up** by 1–3 m, more from a higher drop. Inside a shaft they land back on the platform.
- **A cog under platform B makes a timed lift.** Teeth that reach above the platform's lowest position push the iron off after about 0.3–2 s, and the lift sinks. Leave more than 0.8 m between cog and wall or the iron wedges.
- **A cog can lift iron like a Ferris wheel.** Radius 2.2 m, 6 teeth, 45°/s, a ramp ending just above hub height and a slanted guard near the tips. With 8 teeth the ball rides on the tips and falls back.
- **A row of small cogs doesn't work as a roller table:** a crate sticks in the dips.
- **A rolling iron ball crosses a stopped belt.** Let it hit a baffle first if the belt must matter. On a running belt it moves at a third of the belt's speed (3 m/s belt, 1.0 m/s ball), as AP found.
- **A weight dropped on a button bounces** and switches the link off and on for a moment. A straight, repeatable drop keeps the timing stable.
- **Spikes on a wall next to a target** are a fine dial for release and reel windows: in w3_010 a 0.6 m strip cut the reel start from about 30 to 18 ticks.
- No element misbehaved in a way that needs a Request.

## Art notes
- w3_006, w3_009, w3_010: the platforms run inside shafts, with at least 1.3 m clear above their highest point. The plinth should read as the shaft's floor.
- w3_007: the wheel is the level's landmark, 4.4 m across; the ramp and curb form a hopper. Give the slanted guard the look of a sheet-metal cover.
- w3_008: `plate` and `belt` need one shared colour, and the belt should look dead when stopped. The barrier runs across the belt like a safety curtain, with emitters at x 3.0 and 9.7.
- w3_009, w3_010: show the bins t2 as scrap bins for iron and t1 as crate baskets (`accepts` is by tag).
- w3_010: mark lever, cog and belt in one colour. The baffle hangs from the centre shaft.
