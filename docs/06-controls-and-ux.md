# 06 — Controls & UX

## 1. Input model

One finger on the play field, plus one HUD button for reeling. Only the first finger down aims; other fingers are ignored until it lifts, and one drag fires at most once.

| Gesture | When | Result |
|---|---|---|
| **Drag** anywhere on the play field | Attempt in progress, no hook in flight (not Firing or Retargeting) | Aim: the launcher rotates toward the finger and a dotted aim line is shown |
| **Lift finger** after a drag | Aiming, and the finger moved ≥ `kTapMaxMovePx` (12 logical px) from where it went down | Fire the hook along the aim line. A press that moved less never fires, even if it was held a long time |
| **Tap** (moved < 12 px, held < 250 ms) | Rope attached (including Retargeting) | Release the rope |
| **Tap** | Idle | No effect (planned: a ripple hint "drag to aim"; not built) |
| **Hold Reel button** | Tethered / Anchored / Mechanism | Reel in while held (see "Reel details") |
| **Drag back to the launcher and lift** (within `kAimCancelRadius`, 1 m) | Aiming | Cancel the aim; no move is spent |
| Drag cancelled by the system (e.g. notification shade, app switch) | Aiming | The aim line disappears; nothing fires and no move is spent |
| Reset button | Any | Instant restart |
| Hint button | Playing | Show the aim line of the next step from the recorded solution for 3 s. The first hint on this level visit is free, later ones cost 100 coins or a rewarded ad (see "Hints" below, 09-economy-and-monetization.md §4) |
| Pause button | Any | Pause menu (resume, restart, level select, settings) |
| Auto-play button (robot icon, `DEBUG_TOOLS` builds only) | Any | Restarts the level and plays its recorded solution at the solution's exact ticks, through the normal command queue. A win shows the result screen but saves nothing (no stars, coins or unlocks, no analytics); a manual Reset ends auto-play. For testers |
| Unlock all (`DEBUG_TOOLS` + `UNLOCK_ALL` builds only) | World map, level select | Every world and level is playable regardless of stars; results still save. For testers |

### Aim details
- The aim direction runs from the launcher pivot toward the finger's **current** position. The finger doesn't need to start at the launcher.
- The aim line length is `kMaxRopeLength`. It ends early at the first solid it hits (closed gates and platforms count as solid; open gates do not), so the player sees what the hook will hit.
- When the line passes within the assist radius of an anchor or payload, it **snaps** and the target glows. That glow confirms "you'll hit this".
- The angle is clamped to the launcher's `minAngle`/`maxAngle`. Past the clamp, the line turns grey.
- The line comes from `HookSweep.trace`, the same resolver the hook uses, so it shows exactly what the hook will hit if nothing moves.
- **Held payload blocks the shot.** While a payload is held, the hook can hit it too, and that counts as a retarget miss (a move is spent, nothing changes). The aim line turns **red** when the shot would hit the held payload, so the player can aim around it. This is an intended puzzle mechanic (07-level-design-guide.md §8).

### Reel details
- The Reel button is a hold button: finger down starts reeling, finger up (or cancel) stops it. Commands take effect on the next tick.
- It is enabled only while the rope is Tethered, Anchored or Mechanism and the level is playing. Pressing it while the hook is in flight (Retargeting) does nothing; letting go always sends stop.
- **A successful retarget stops reeling** (to an anchor or to a new payload): the new rope starts at its current length. To reel the new rope, lift the finger and press Reel again. A retarget **miss** keeps the old rope and keeps reeling.
- Release and rope cuts also stop reeling.
- Reeling stops at `kMinRopeLength` (0.8 m). There a taut rope (ends at least `kMinRopeLength − kReeledInTautSlack`, 0.05 m, apart) brakes the payload's swing across the rope (`kReeledInDamping`, 8/s), so it settles under the launcher or anchor instead of orbiting it. Payloads heavier than `kMaxReelableMass` (3 kg) are only dragged, never lifted: a force-capped reel motor (`kMaxReelForce`) pulls them (04-physics-spec.md §6).

### Hints
- The Hint button's tooltip says "Hint" while the next hint is free and "Hint (100 coins)" once it costs coins. There is no confirmation before coins are spent; the tooltip shows the price.
- The free hint is the first one per visit to the level (the gameplay route); resets don't give a new free hint.
- With too few coins, a dialog ("Need another hint?") offers **Watch ad** or **Cancel**. If no ad can be shown, a snackbar says so and no hint is given.

### Why no "tap the rope"
A rope is a few pixels wide and moving. Releasing by tapping anywhere is reliable and stays one-handed. See ADR-0003.

## 2. Gameplay HUD (portrait)

```
┌───────────────────────────────────┐
│ ⏸   W1-7 Gatekeeper   ⚙ 1/2   ↻ 2 │  ← pause · title · gears · moves (≤ 3 shows gold)
│                                   │
│                                   │
│          [ play field ]           │
│                                   │
│                                   │
│                                   │
│                         ┌──────┐  │
│ 💡 ⟲                    │ REEL │  │  ← hint · reset below the field; REEL on the right,
│                         └──────┘  │     left-hand mode swaps them
└───────────────────────────────────┘
```

- The moves counter turns from gold to grey once `maxMoves` is exceeded, so the player knows the three-star condition is lost.
- The Reel button is disabled (dimmed) when there is nothing to reel.
- Safe-area insets are respected. Buttons are at least 48 dp.

## 3. Feedback

| Event | Visual | Audio | Haptic |
|---|---|---|---|
| Aim snap | Target glow + line thickens | soft tick | light |
| Fire | Launcher recoil, hook trail | "thwip" | light |
| Hook attach | Spark + rope tightens | "clank" | medium |
| Re-anchor | Rope moves across with a stretch | "twang" | medium |
| Release | Rope recoils into the launcher | "snap" | light |
| Reel | Gear spin on the launcher | loop "clicks" | — |
| Gear collected | Pop + counter bump | chime | light |
| Payload destroyed | Puff/pop, Hookie winces | "boing-oops" | heavy |
| Delivery settling | Target ring fills over 0.5 s | rising tone | — |
| Win | Confetti, Hookie cheers | jingle | success pattern |

**As built:** all of the table except the gear spin on the launcher, the hook trail and the rising settle tone (ADR-0023). Hits also sound by material and vibrate when they are heavy. Buttons tick. Music follows the screen and pauses in the background. After a win the level stays on screen for 1.1 s before Level Complete.

Settings: SFX volume, music volume, haptics on/off, reduce motion (turns off camera shake and confetti bursts), left-hand mode, and graphics quality.

**Graphics quality as built:** a "Graphics quality" heading with the hint "Applies from the next level", then one radio row per tier: Auto (the default; picked from the device), Low, Standard, High (`GraphicsQualitySelector`, `lib/features/settings/widgets/graphics_quality_selector.dart`). Rows are at least 48 dp tall and wrap at large text scales. The choice is stored in `Settings.graphicsQuality`; a level already loaded keeps its atlas (14-art-pipeline.md §5).

**Reduce motion as built:** the Level Complete stars appear without animation. In the game (`GamePresentation.reduceMotion`, 03-low-level-design.md §4.1) it turns off the launcher recoil, steadies the anchor glow and reduces the gear pop to a fade (08-art-and-audio.md §6). It also turns off camera shake, hit-stop, squash and particle bursts; a short glow replaces explosions and the delivery effect. Every new in-game effect must check `game.presentation.reduceMotion`.

## 4. Screen flow

```
Splash → Home ─┬─► World Map ─► Level Select ─► Gameplay ─► Level Complete ─┬─► Next level
               │                                    ▲                       ├─► Retry
               │                                    └─────── Pause ◄────────┘─► Level Select
               ├─► Shop
               └─► Settings
```

### Back behaviour
- Every screen has Home beneath it, even after a deep link; the system back on Home closes the app, and nowhere else.
- Back from gameplay (system back, pause > Levels, or Levels on Level complete) opens the level select of that level's world. Back from there goes to the world map, then Home.
- Next opens the next level in place of the current one; Retry restarts it.

### Level Complete sheet
- Stars animate in one at a time. A missed star shows why ("Collect all gears" or "Finish in 3 moves").
- Coin breakdown: completion + new stars + perfect bonus.
- Buttons: **Next** (primary), Retry, Levels.
- An interstitial ad may show **after** the sheet is dismissed, following the rules in 09-economy-and-monetization.md (policy written, not wired to ads yet).

## 5. Tutorial approach

- **Goal card:** a level opens with what goes where, how to earn its stars, and "Tap to start". The clock waits for the first touch; a drag starts and aims at once. Restarts don't wait. Arrows mark the targets until the first shot.
- Levels 1–4 each teach one thing with tutorial steps (05-level-format-spec.md §3.13).
- Prompts show a hand animation plus at most 4 words of text.
- Prompts wait for the action. They never pause physics, except in Level 1, where the clock waits with the ball over the pad until the player hooks it (`showWhen.hold`).
- **Nudge:** after a shot and 7 s without input (14 s before the first shot), Hookie suggests Restart or a hint.
- **Mechanic cards:** the first time a level contains something new (lever, pulley, wind, …), a card names it, says in one line what it does and circles it in the level, before the goal card. At most three per level, each shown once (`PlayerProgress.seenMechanics`). They are read off the level's entities (`lib/levels/mechanic.dart`), so new levels need no extra work; a new *kind* of entity needs a `Mechanic` value and two texts in `lib/l10n/app_en.arb`.

## 6. Accessibility

- Target and payload pairs are told apart by **shape and icon** as well as colour.
- Text scales up to 1.3× without the layout breaking.
- Reduce motion option (see §3; in-game effects must honour it).
- Left-hand mode.
- No time pressure in the campaign.
