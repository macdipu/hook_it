# WP AR notes: W3 levels w3_011–w3_015

Rows for docs/07 (the integrator merges them). Briefs: `levels/briefs/w3_011.md` … `w3_015.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

## Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_011 | Featherweight | Practice | Geared pulley (3 : 1): a light box on the long side lifts a heavy barrel that the rope can't reach | 1 | 1 | 200/200 (100 %) |
| w3_012 | Top Dead Centre | Practice | A lever stops the cog; stop it with a tooth gap at the top and it is the shelf the box must rest on | 2 | 1 | 196/200 (98 %) |
| w3_013 | Going Down | Combine | Take the counterweight away and the lift sinks through the belt, which peels the hidden box off the platform; then send the counterweight after it | 2 | 1 | 197/200 (98.5 %) |
| w3_014 | Lights Out | Combine | A live wire across the whole room: the cog deals the box out as the wire goes dark, and the wire coming back lets go of it | 1 | 1 | 200/200 (100 %) |
| w3_015 | Switchyard | Challenge | One lever stops the feed belt and starts the lower line: take the crate out of the queue, let the barrel ride home, switch last (deliveries by tag) | 2 | 1 | 200/200 (100 %) |

## Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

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

## Shortcuts checked
- **w3_011:** `ratio` 1: 5/836 reel/release combinations, in two short bursts; the recorded idea fails. `ratio` 1.3 already lifts the barrel (118/836). The barrel is out of rope range and behind the roof.
- **w3_012:** cog never stopped 0/1,111. The stopping moment is forgiving: a little over half of all moments work.
- **w3_013:** belt stopped 0/204, pulley held (`travel` 0.1) 0/204, launcher rope only 0/225. A draft without `cover` let p2 be thrown straight into the basket.
- **w3_014:** cog stopped 0/704, wire always live 0/15, wire removed and no hand release 0/36, no reel 0/81. **Accepted and easier:** letting go by hand before the wire returns wins at any release tick from 235 to 288 after the recorded reel (54 ticks). The player can only find it after hooking in the dark, but it does mean the cut is not strictly needed.
- **w3_015:** lever first 0/756. Lever unlinked 2/4,214 (the crate tumbles along the stopped line); drafts without the chute wall or with the line running right had many more. Untouched, the level fails at tick 241.

## Engine behaviour relied on or found
- **A pulley platform sinks through a belt and leaves its load on it** (w3_013). The box touches the belt while the platform is still passing, tilts about 3° and rides off cleanly.
- **A sill level with a pulley platform's top carries its load at the start** (w3_011). Without it the loaded side sinks as soon as the level starts.
- **A balanced pulley holds exactly** (two wooden boxes, `ratio` 1), and starts to move as soon as the reel takes weight off one side, before the box has left the platform.
- **A 6-tooth, 1.5 m cog holds a wooden box between two teeth**, also at up to about 20° of tilt. 8 teeth leave gaps too narrow for a 0.8 m box at that radius.
- **A box on a turning cog leaves it in about 1.5 s at 60°/s** and lands on a tray in the same place every run, because the cog starts from tick 0. At 80°/s it overshoots.
- **A crate that tips off a belt end keeps spinning on the rope** (about 95°/s) and turns that spin into a sideways kick when a corner lands. Run the next belt against the kick: w3_015's line runs left for that reason.
- **A horizontal barrier under the launcher is a clock for every rope below it.** The cut comes at a fixed tick, so the hook tick hardly matters (68-tick window) and the reel start carries the timing.
- No element misbehaved in a way that needs a Request.

## Art notes
- w3_011: show the 3 : 1 gearing with a small and a large wheel. The sill is a bracket under platform A; t1 floats at the top of A's travel (a marked dock).
- w3_012: the pad t1 sits on the cog's top, so it should read as a painted zone, not as a plate. `guard` is a hanging bumper.
- w3_013: the belt needs to read as a grid or rollers that the platform passes through. `cover` and `hood` are spiked housings.
- w3_014: emitters on both walls at y 4.4; a cue before the wire goes live matters more here than in w3_004.
- w3_015: mark lever, `feed` and `line` in one colour, and show `line` clearly stopped. Tag chips "C" (crate) and "B" (barrel).
