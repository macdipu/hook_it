# ADR-0005: World units in metres, 9:16 fixed viewport

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The concept's example level used pixel positions (e.g. `[250, 200]`). Box2D is tuned for objects of 0.1–10 m. Pixel-sized bodies behave wrongly (sluggish or unstable), and levels written in pixels break on different screen sizes.

## Decision
- 1 world unit = 1 metre, everywhere: physics, level files, constants.
- The design viewport is **10 × 17.78 m** (9:16 portrait), drawn through a fixed-resolution camera that letterboxes on other aspect ratios.
- Art is authored at 108 px per metre (1080 px width).

## Consequences
- ✅ Stable physics, levels that don't depend on screen size, readable level files.
- ⚠️ Letterbox bars on tall phones (e.g. 20:9). They're filled with an extended background and HUD space.
- Follow-up: if text or sprite scaling looks bad with the camera's world-unit resolution, switch to a pixel resolution with `viewfinder.zoom = 108` and record that in an amendment.

## Amendment (2026-12-12)
The art pipeline (14-art-pipeline.md, ADR-0015) renders masters at **128 px per metre** and downscales per device tier (128 / 96 / 64 px/m). This replaces the 108 px/m figure above. If the camera switches to a pixel resolution, set `viewfinder.zoom` to the active tier's px/m, not a fixed 108.

## Alternatives considered
| Option | Why not |
|---|---|
| Pixel units | Box2D instability; screen-dependent levels |
| Expand the visible world to fit the screen | Changes the puzzle on different devices; breaks fairness |
