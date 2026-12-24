# WP AP notes: W3 levels w3_001–w3_005

Rows for docs/07 (the integrator merges them). Briefs: `levels/briefs/w3_001.md` … `w3_005.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes its gear.

## Level table

| Level | Name | Slot | New idea | maxMoves | Gears | Fuzz |
|---|---|---|---|---|---|---|
| w3_001 | Assembly Line | Teach | Conveyor: the basket is under a spiked roof; drop the box on the open part of the belt and it is carried in | 1 | 1 | 200/200 (100 %) |
| w3_002 | Clean Cut | Teach | Electric barrier: it cuts the rope, not the box, so it does the release; the reel sets the speed at the cut | 1 | 1 | 200/200 (100 %) |
| w3_003 | Hitch a Ride | Practice | The belt brings the box out of a tunnel and throws it off the end; the moment you hook it sets the rope length | 1 | 1 | 200/200 (100 %) |
| w3_004 | Power Cut | Practice | Pulsed barrier as a clock: cross in the dark, and the power coming back cuts the rope at the far end of the swing | 2 | 1 | 200/200 (100 %) |
| w3_005 | Night Shift | Combine | One lever slides in the stopper plate and shuts the loading hatch, so the box must be on the belt first | 2 | 1 | 196/200 (98 %) |

## Tolerance table (`tool/difficulty_report.dart`, seed 1, 100 runs per point)

Fire ticks bound by tick 0 and capped windows are left out of "tightest", as in docs/07 §9.

| Level | Slot | Tightest ticks (command) | Tightest angle, rad (shot) | ±0.05 rad | ±0.08 rad | ±6 t | ±12 t | Band (ticks / ±12 t) |
|---|---|---|---|---|---|---|---|---|
| w3_001 | Teach | 26 (reel start) | 0.310 (box) | 100 % | 100 % | 100 % | 73 % | 24–34 / 65–85 % ✓ |
| w3_002 | Teach | 25 (reel start, reel stop) | 0.200 (box) | 100 % | 100 % | 100 % | 74 % | 24–34 / 65–85 % ✓ |
| w3_003 | Practice | 20 (release; fire 30) | 0.290 (box) | 100 % | 94 % | 100 % | 77 % | 20–30 / 60–80 % ✓ (ticks at the low edge) |
| w3_004 | Practice | 24 (anchor shot) | 0.250 (anchor) | 100 % | 100 % | 100 % | 78 % | 20–30 / 60–80 % ✓ |
| w3_005 | Combine | 21 (reel start, reel stop) | 0.100 (lever) | 100 % | 67 % | 98 % | 69 % | 18–26 / 55–70 % ✓ (±12 t near the high edge) |

Every tightest window is centred within ±1 tick. The w3_003 fire window is −12..+17.

## Conveyors

| Level | Id | Speed before AN (commit "w3_001-w3_005") | Speed now | Real direction |
|---|---|---|---|---|
| w3_001 | `belt` | −2.0 | 2.0 | right (+x) |
| w3_003 | `belt` | −2.0 | 2.0 | right (+x) |
| w3_005 | `belt` | 1.5 | −1.5 | left (−x) |

Designed on the engine before WP AN, where a positive speed carried left. After the rebase onto AN the signs were flipped and everything re-measured: every tick, window, jitter rate and fuzz count is identical.

## Shortcuts checked
- **w3_001:** belt stopped: the recorded solution fails; 7/1,103 reel/release combinations still tumble in (single-tick wins). No reel: 0/36.
- **w3_002:** barrier removed: the recorded solution never lets go. A hand release at about the cut does the same job (accepted; 28-tick window without the barrier).
- **w3_003:** belt stopped: the box can't be hooked under the tunnel roof (0/488). Before the roof, a reel could drag the box off a stopped belt.
- **w3_004:** always-live barrier 0/375, no barrier 0/375 (both over reel stops and anchor-shot ticks), launcher rope only 0/248. Hand release at the far end works, but only after a dark crossing.
- **w3_005:** lever first 0/36, box without lever 0/646, unlinked lever 0/749 with hand releases; recorded idea with belt stopped, no barrier or unlinked lever 0/36 each.

## Engine behaviour relied on or found
- **Round payloads ride a belt at a third of its speed.** On a 2 m/s belt a box moves at 2.0 m/s, but an iron or rubber ball rolls and settles at about 0.7 m/s. All five levels use a box.
- **The barrier cuts as soon as the rope crosses it.** With a vertical barrier that starts near the launcher's height, the cut comes when the payload's centre passes its x, wherever it is on the arc. The cut is an exact release, so the reel carries the difficulty: only (reel stop − reel start) matters, both windows are equal, and a 25-tick window gives about 74 % at ±12 t.
- **A pulsed barrier has no phase field.** The first `onTicks` of every period from tick 0 are live, so the player waits for the clock; the first usable shot in w3_004 is about 3.6 s in.
- **To make a barrier necessary, use the cut as the release.** As a plain obstacle, removing it only makes a level easier. In w3_004 the dark crossing and the live cut are both needed.
- **Lever handles have no aim magnet.** The angle window is about 0.4 m / distance (0.100 rad at 3.7 m, 0.040 rad at 9 m), so keep levers within about 6 m of the launcher.
- **Walls are backstops** (as in W2): w3_003 went from about 70 release ticks to 20, and w3_004 from winning nearly everywhere to 24, with spikes on the right wall.
- **A box dropped about 10 m onto a belt tumbles once** (up to about 0.5 m) before it rides. Low roofs over the landing spot are risky; keep about 1.9 m between belt and roof edge.
- No element misbehaved in a way that needs a Request.

## Art notes
- w3_001: the roof is a machine housing with spikes on top; the belt runs into it like a tunnel. The basket is a parts bin.
- w3_002, w3_005: the barrier needs an emitter at each end (steel posts); it hangs free in the air.
- w3_003: the tunnel roof is the mouth of a chute on the left wall; the bar under the launcher is a spiked girder.
- w3_004: the barrier should show its dark phase (dim emitters) and a cue just before it goes live.
- w3_005: `plate` is a stopper on a rail along y 13.8 and `hatch` a sliding steel lid that parks inside the hood (it sticks out about 1 m on the left when open). Mark lever, plate and hatch in one colour. The belt's arrows point left.
