# WP AS notes: W3 levels w3_016–w3_020

Rows for docs/07 (the integrator merges them). Briefs: `levels/briefs/w3_016.md` … `w3_020.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

## Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_016 | Live Wire | Challenge | Pulley as a counterweight: the wire cuts ropes, not crates, so an iron ball on the far platform pushes the crate up through it | 2 | 1 | 200/200 (100 %) |
| w3_017 | Buffer Stop | Challenge | The barrier releases the crate too fast; the moving wall must be in front to stop it over the basket | 2 | 1 | 200/200 (100 %) |
| w3_018 | Handle with Care | Expert | Chain reaction: barrier drops a barrel on the belt, flame, blast, iron ball, seesaw, crate in the basket | 2 | 1 | 194/200 (97 %) |
| w3_019 | Double Duty | Expert | One iron ball, two jobs: off the lift it lowers the crate out of its cage, on the plate it opens the lid | 3 | 1 | 200/200 (100 %) |
| w3_020 | Main Drive | World boss | One machine: barrier drops crate 1 on the belt, a lever starts belt and cog, the cog bridges the gap to the lift, the lift raises crate 2 through a live wire | 4 | 1 | 184/200 (92 %) |

## Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

Fire ticks bound by tick 0 and capped windows are left out of "tightest", as in docs/07 §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_016 | Challenge | 20 (crate reel start) | 0.220 (crate) | 100 % | 100 % | 100 % | 53 % | 16–22 / 50–65 % ✓ |
| w3_017 | Challenge | 17 (anchor shot) | 0.310 (anchor) | 100 % | 100 % | 100 % | 58 % | 16–22 / 50–65 % ✓ |
| w3_018 | Expert | 16 (anchor shot) | 0.300 (barrel) | 100 % | 100 % | 98 % | 53 % | 14–18 / 45–60 % ✓ |
| w3_019 | Expert | 17 (last release) | 0.100 (crate) | 100 % | 64 % | 100 % | 52 % | 14–18 / 45–60 % ✓ |
| w3_020 | Boss | 14 (anchor shot) | 0.125 (crate 2) | 100 % | 77 % | 94 % | 52 % | 12–16 / 40–55 % ✓ |

Tightest windows: −9..+10, −8..+8, −8..+7, −7..+9 and −8..+5. The boss's is 1.5 ticks off centre: one tick earlier centres it, but fuzz drops to 177/200. Boss fuzz (184) is the closest number to a limit in this set. Boss shot windows: 0.375, 0.310, 0.220 (lever), 0.125 rad.

## Shortcuts checked
Counts are wins / combinations tried on a grid, so 0 means "none found", not a proof.

- **w3_016:** crate hooked directly 0/735; the same without the wire 13/315.
- **w3_017:** wall removed 0/36 (recorded idea) and 0/1156 (hand releases); barrier removed 0/282, but a hand release at about the cut does the same job (accepted); one move 0/132; no waiting for the wall 1/495.
- **w3_018:** belt stopped 0/407, barrier off 0/110, burner off 0/110; launcher rope only 0/180; iron first 0/129, 0/43, 0/407; crate directly 0/22.
- **w3_019:** caged crate first 0/800; lift nearly fixed 0/21; plate unlinked 0/115. A two-move throw from the launcher rope won 37/216 on a fine grid (the crate landed on the fence top and slid in); spikes on the fence closed it (0/1066, 0/216, 0/73).
- **w3_020:** barrier off, cog removed, cog stopped, belt stopped, lever left alone 0/9 each; lift fixed 0/99; crate 2 before the lever 0/840 (282/840 without its wire); crate 1 onto the belt without the anchor 0/1952; crate 1 to the lift without the lever 0/6318. Accepted: lever first, a hand release at the anchor (10/41), later barrier pulses.

## Engine behaviour relied on or found
- **Pulley platforms pass through solids, payloads don't.** A static sill or shelf whose top is level with a platform holds the load until the other side is loaded.
- **A stopped cog is a wall, a turning one is a bridge.** A crate leaves the belt at 1.8 m/s and rides over the turning cog; with a gap wide enough the cog is needed. Cog contact is a little chaotic: single ticks inside a window can fail, which is what costs the boss its fuzz.
- **A clock-bound release gives an independent window.** When a pulsed barrier (or a moving wall) fixes the release time, only the anchor shot matters: 14–17 ticks give 52–58 % at ±12 t with fuzz 184–200. Two commands coupled only by their gap did worse on fuzz at the same window.
- **A payload right under the launcher can't be swung from it.** That makes the anchor necessary without extra walls (w3_017, w3_018, w3_020).
- **Flat tops are landing spots.** Fences and hoods need spikes on top, or crates land there and slide in.
- **A barrel explodes on impact** at about 7.9 m/s or more.
- No element misbehaved in a way that needs a Request.

## Art notes
- w3_016: emitters on both pit walls; the lift needs a visible cable from the pit to the left shaft.
- w3_017: the moving wall is a sprung buffer on a vertical rail; show the rail over its full 5.6 m.
- w3_018, w3_020: the pulsed barrier needs a cue just before it goes live. The burner sits in the tunnel mouth under a flue.
- w3_019: crane rail at the top for the trolley; the plate and the lid should share a colour.
- w3_020: draw belt, cog and lift as one drive train, with a shaft or cable from the lever.
- w3_018 and w3_020 open the same way (reel up, retarget in the dark, cut on the pulse); different dressing will help them read as different rooms.
