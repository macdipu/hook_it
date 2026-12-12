# 06 — Controls & UX

## 1. Input model

One finger on the play field, plus one HUD button for reeling.

| Gesture | When | Result |
|---|---|---|
| **Drag** anywhere on the play field | Any state except Firing | Aim: the launcher rotates toward the finger and a dotted aim line is shown |
| **Lift finger** after a drag | Aiming | Fire the hook along the aim line |
| **Tap** (moved < 12 px, held < 250 ms) | Rope attached | Release the rope |
| **Tap** | Idle | No effect (a ripple shows a hint: "drag to aim") |
| **Hold Reel button** | Tethered / Anchored / Mechanism | Reel in while held |
| **Drag back to the launcher and lift** (within 1 m) | Aiming | Cancel the aim; no move is spent |
| Reset button | Any | Instant restart |
| Hint button | Any | Show the hint for the next step |
| Pause button | Any | Pause menu (resume, restart, level select, settings) |

### Aim details
- The aim direction runs from the launcher pivot toward the finger's **current** position. The finger doesn't need to start at the launcher.
- The aim line length is `kMaxRopeLength`. It ends early at the first solid it hits, so the player sees what the hook will hit.
- When the line passes within the assist radius of an anchor or payload, it **snaps** and the target glows. That glow confirms "you'll hit this".
- The angle is clamped to the launcher's `minAngle`/`maxAngle`. Past the clamp, the line turns grey.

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
│ 💡                          ⟲     │  ← hint · reset
│                         ┌──────┐  │
│                         │ REEL │  │  ← right side by default; left-hand mode swaps it
│                         └──────┘  │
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

Settings: SFX volume, music volume, haptics on/off, reduce motion (turns off camera shake and confetti bursts), and left-hand mode.

## 4. Screen flow

```
Splash → Home ─┬─► World Map ─► Level Select ─► Gameplay ─► Level Complete ─┬─► Next level
               │                                    ▲                       ├─► Retry
               │                                    └─────── Pause ◄────────┘─► Level Select
               ├─► Shop
               └─► Settings
```

### Level Complete sheet
- Stars animate in one at a time. A missed star shows why ("Collect all gears" or "Finish in 3 moves").
- Coin breakdown: completion + new stars + perfect bonus.
- Buttons: **Next** (primary), Retry, Levels.
- An interstitial ad may show **after** the sheet is dismissed, following the rules in 09-economy-and-monetization.md.

## 5. Tutorial approach

- Levels 1–4 each teach one thing with tutorial steps (05-level-format-spec.md §3.13).
- Prompts show a hand animation plus at most 4 words of text.
- Prompts wait for the action. They never pause physics, except in Level 1 where the payload starts asleep.
- The first time a new mechanic appears in later worlds, show a one-time card (image + one line). It can be dismissed.

## 6. Accessibility

- Target and payload pairs are told apart by **shape and icon** as well as colour.
- Text scales up to 1.3× without the layout breaking.
- Reduce motion option (see §3).
- Left-hand mode.
- No time pressure in the campaign.
