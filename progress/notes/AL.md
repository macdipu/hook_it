# WP AL notes: W2 levels w2_011–w2_015 (2026-12-24)

For the integrator to merge into docs/07 §10 (a new "§10.7 Levels 11–15 (as built, WP AL)"). Briefs: `levels/briefs/w2_011.md`–`w2_015.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes all gears.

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

## Shortcuts checked
- **w2_011:** with the gust off, no reel up to 60 ticks wins; a very long reel (≥ 64 ticks, box almost at the crane) swings high enough on its own with a release window of about 8 ticks (accepted, much harder).
- **w2_012:** with the plank never falling (`fallDelay` 60 s) nothing wins; fire + release without a reel never wins.
- **w2_013:** the launcher tether alone never wins (0/3631 runs over first-shot angles, reels and releases: the balloon pops in the brambles); a tip shot without a reel leaves the balloon under the log; holding the kite pops it on the crown thorns.
- **w2_014:** with the breeze off the crate floats under the hole and never reaches the pen; an untethered crate falls with its plank onto the log roof (stuck). Accepted alternatives: crate first, then retarget to the iron; throwing the crate on its down-swing.
- **w2_015:** a sweep of fire ticks 8–260 × angles × releases (26,796 runs, outside the recorded window) found no win from steps 1, 2 or 4. A 2-move route (hook, release at once so the box stays on its step, hook again on step 3) is possible and costs a star.

## Engine behaviour relied on or found
- **Retargeting to a tip, or tethering, takes the current distance as the rope length** (as in §10.6). In w2_011 the reel sets both swing radius and start height; the release window moves about −0.85 tick per reel tick relative to the tip shot but stays at nearly the same absolute tick. In w2_015 the box is still falling when it is hooked, so the fire tick sets the rope length continuously; thorns above and below bound it.
- **Wind is a force per unit mass** on any payload whose centre is in the zone (wood, iron and balloon alike). A box hanging in a 6 m/s² band leans about 31°, and the swing is symmetric about that leaned axis, which is what throws the box in w2_011. A resting box never slides (wood friction 0.8 g > 6).
- **Reeling to the 0.8 m minimum saturates** (w2_013) and **reeling iron stops mattering once it hangs** (w2_014: held reel until release). Both make the reel stop insensitive; use them to keep a reel from being the tightest command.
- **A `reelStart` while the hook is still in flight is ignored**: start reels at least ~15 ticks after the fire.
- **A falling plank drops through the plank below; the box riding it lands on that plank and lights its fuse** (w2_015). A plank lit by the player's landing (w2_012) works the same as one lit at spawn.
- **Hard landings need a curb:** in w2_012 a box landing on the plank at ~9 m/s bounced off a bank corner onto the thorns until the banks rose 1 m above the plank. In w2_014 rims right at a hole's edge bounced the iron out of the creel; rims 0.5 m back fixed it.
- **A balloon pressed under a plain slab keeps rolling sideways** at about 0.2 m/s and doesn't damp out (w2_013); it can roll out from under the slab. The level puts thorns under the slab. See Requests.
- **The bough barely bends under a balloon** (0.025 kg, lift about 0.09 N), so w2_013's "lift bends the bough up" does not show; under a wooden box in a gust (w2_011) the bend is visible.
- **Tooling:** several `flutter test` runs in one worktree at once clash on `build/native_assets/windows/box2d.dll` and `build/unit_test_assets`; retrying after a few seconds works. Plain `dart` on PATH (`/c/tools/dart-sdk`) fails with a native-assets error; use `bash scripts/dart.sh`.

## Art notes
- **w2_011:** the trunk hangs from the canopy with the bough pointing left; the gust band should show as streaming leaves/air lines; the nest sits on a high ledge with a lip on the right.
- **w2_012:** `lid` is a mossy, rotten trapdoor plank set into a stone well; banks are stone curbs rising 1 m above the plank; the pad is a lily pad on dark water under the plank; floor spikes are brambles.
- **w2_013:** `canopy` is a mat of leafy branches with brambles underneath; `crown` is the thorny crown of the right-hand tree; `trunk` + bough read as one tree; `roof` over the nest is a branch or knot-hole lip with a bird's nest under it; `log` is a fallen log. While anchored to the tip the rope could read as a kite string.
- **w2_014:** the log roof reads as floating logs with a gap; rims are broken stubs or knots; t2 is a sunken wicker creel; t1 a lily pad in a pen under the logs; `plank1` a rotten plank; the breeze shows as ripples just over the water (same layering as w2_005). Tag chips "C" (crate) and "I" (iron).
- **w2_015:** four short rotten planks stepping down to the right with a crumble cue, step 3 the most rotten (short fuse); `h3` + `h6` one thorny horizontal bough with a hanging thorn knot (`h5`); the hedge is a wood post with a thorny top (`h2`) forming the basket's left wall; `h4` a bramble strip on the right wall; `h1` brambles across the floor.
