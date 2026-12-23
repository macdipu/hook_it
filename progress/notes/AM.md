# WP AM — World 2 levels w2_016–w2_020 (cycle B, slots 16–20)

Briefs: `levels/briefs/w2_016.md`–`w2_020.md`. Every level's `maxMoves` equals the moves in its recorded solution, and every recorded solution takes all gears. For the integrator to merge into docs/07 §10 (new subsection, e.g. §10.8 "Levels 16–20 (as built, WP AM, 2026-12-24)").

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

## Engine behaviour relied on or found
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

## Art notes
- **w2_016 Windbreak:** the lid is a long thin brittle bough over a nest on a tree stump (rims as twigs); the rotten perch top left holds the iron; the gust as streaks blowing left under the crane; a creel by the right wall, with thorns on the wall above it and on the floor.
- **w2_017 Lock Keeper:** a stone dam splits the scene; the sluice is a wooden gate in it that slides up into the dam's top; the lever hangs from the roof beside the crane; the well is a narrow stone-lined pool by the left wall with a little swirl (the eddy) at its surface; the right pond has a lily pad against the wall; thorns on the dry floor between the well and the dam; the crate starts on a rotten plank.
- **w2_018 Hand-Off:** a thick oak limb, a visibly cracked thin twig on the right wall, a nest under a small roof, a stump post, thorns along the floor.
- **w2_019 Three Fuses:** three crumbling planks (smoulder or cracks could hint at which goes first), a creel rim post standing in the pond, a lily pad target, a stone bank, a mossy ledge on the left wall.
- **w2_020 Old Oak:** trunk, hollow and lip read as one oak; the sluice is a root gate that slides 4 m up into the trunk; the current shows as water streaks along the pond floor; t2 is a creel; thorns in the crown; the fungus plank is a bracket fungus; the lever handle hangs from the crown at (5.0, 1.0–2.0).
