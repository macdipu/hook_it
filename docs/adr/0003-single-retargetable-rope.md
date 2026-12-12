# ADR-0003: Single retargetable rope model

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The concept describes grab-and-release (rope runs launcher→object) and swinging (object hangs from an anchor) as separate mechanics. With a fixed launcher, both need one consistent rule. The concept's controls ("tap the rope to release", "hold the rope to pull") also need precise touches on a thin, moving line.

## Decision
- There is **one rope** at a time, with two ends.
- Firing at a payload creates a launcher↔payload tether.
- Firing at an anchor while tethered **retargets**: the launcher end moves to the anchor, keeping the current distance as the rope length.
- Firing at a mechanism handle creates a launcher↔handle tether.
- **Tap anywhere** releases. Reeling uses a dedicated **hold button**.
- Dragging always means aiming, including while attached.

## Consequences
- ✅ One state machine covers grab, swing, pull and chain. It is easy to teach and easy to test.
- ✅ Controls are reliable on small screens.
- ⚠️ No multi-rope puzzles until the Double Hook (a future ADR will extend this model).
- ⚠️ Players can't release by accident while aiming, because a drag is never a tap. Tap vs drag thresholds need tuning (12 px / 250 ms initially).

## Alternatives considered
| Option | Why not |
|---|---|
| Tap rope to release | Thin, moving touch target; bad on mobile |
| Separate "swing mode" toggle | Extra UI and modes; less intuitive than firing at the anchor |
| Multiple simultaneous ropes from the start | Harder to learn and design for; saved for a later hook type |
