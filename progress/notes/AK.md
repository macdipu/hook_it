# AK — World 1 levels w1_016–w1_020 (Workshop, cycle B)

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w1_016 | Counterweight | 16 Combine | Moving crane anchor drags an iron ball (too heavy to lift) over a lip; the drop onto the seesaw flings the box | 2 | 1 | 189/200 (94.5 %) |
| w1_017 | Saw Mill | 17 Challenge | Moving saw cuts the rope; its phase sets when you may retarget and swing | 2 | 1 | 190/200 (95.0 %) |
| w1_018 | Powder Keg | 18 Challenge | Boom barrel as a tool: an impact blast knocks the iron ball off its shelf into the bin; fire under the low arc | 2 | 1 | 188/200 (94.0 %) |
| w1_019 | Shift Change | 19 Expert | One lever opens one lid and closes another, so the deliveries must happen in order (box, lever, iron) | 4 | 1 | 182/200 (91.0 %) |
| w1_020 | The Big Machine | 20 Boss | Saw-timed swing onto a button (opens the door), then a lever drops iron onto the seesaw to launch the box | 3 | 1 | 193/200 (96.5 %) |

## Tolerance (tool/difficulty_report.dart, seed 1)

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

## Engine behaviour relied on / found
- Reel commands sent before the hook attaches are ignored. A reelStart close to the attach tick (about 15 ticks after the fire) makes the fire window tiny, so the reels start ≥ 15 ticks after the fire.
- Payloads over 3 kg (iron ball) cannot be lifted by the reel, but a rope joint to a moving (kinematic) anchor has unbounded force and drags the ball over a 0.5 m lip (w1_016).
- Boom barrel: impact ignition needs mass × approach speed ≥ 6 N·s. A blast from above presses a box into its shelf (it does not move), but a blast from the side rolls a ball off (w1_018).
- A seesaw plank (no limits) launches a box almost straight up off its short arm. A funnel (posts, steel slope, rubber deflector) is needed to put a falling iron ball onto the long arm reliably (w1_016, w1_020).
- A rubber ball in a bin bounces unpredictably: replaced with an iron ball in w1_019.
- When the only timing that matters is the gap between a retarget and a release, the two single-command windows equal that gap window and combined jitter costs fuzz. About 22 ticks keeps fuzz ≥ 90 %. Windows tied to the level clock (saw phase, moving anchor) fuzz better.
- No element misbehaved, so no Requests were added.

## Art notes
- w1_016: crane trolley on an overhead rail (the moving anchor); steel funnel with a rubber bumper; the iron shelf has a small riveted lip.
- w1_017: a circular saw on a vertical piston rail; sawdust on the spikes below.
- w1_018: red powder keg on a pedestal; a fire grate under the swing; the bin wall is wood planks.
- w1_019: shift-board lever on the ceiling; two sliding steel lids (bin A on the left opens, basket B on the right closes); spikes between the bins and on the left wall.
- w1_020: the boss machine. Saw on a piston, a pressure plate on the right ledge, a tall drop door, a trapdoor cradle for the iron ball, and a seesaw catapult. Light the linked parts (button → door, lever → trapdoor) in a matching colour.
