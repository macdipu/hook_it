# 08 — Art & Audio Direction

See ADR-0015 for why the game uses 3D-rendered art on 2D physics, and [14-art-pipeline.md](14-art-pipeline.md) for how the assets are produced.

## 1. Visual target

**"A premium mobile 3D game look, at 2D cost."** Objects look like small, glossy, tactile toys. Lighting is soft, from the top-left. Worlds have depth, haze and movement.

- **Style:** stylised 3D in a cartoon PBR style, similar in feel to high-end casual mobile puzzle games. Rounded bevels, chunky proportions, soft ambient occlusion, gentle rim light. Everything is original; no characters, shapes or palettes copied from reference games.
- **Camera:** orthographic, tilted about 15° top-down, so tops of boxes and platforms are slightly visible. This is the same for **every** asset.
- **Readability rule:** interactive objects are saturated, have a rim light and stand in the foreground. Backgrounds are lower contrast, with atmospheric haze and depth of field.
- **Shadows:** every dynamic object casts a soft blob shadow onto the surface below it (a raycast down finds the surface).

## 2. Character — Hookie

A small, round robot-creature with big expressive eyes sitting in the launcher. It's modelled and rigged in Blender.

| Clip | Frames (24 fps) | Trigger |
|---|---|---|
| idle_loop | 48 | Default |
| idle_fidget (×3 variants) | 36 each | Random after 6–12 s idle |
| aim_track | Blend / 16 directions | While aiming; eyes and body follow the aim |
| fire | 12 | Fire command |
| strain_loop | 24 | Reeling a heavy payload |
| watch | 24 loop | Payload in flight |
| near_miss | 18 | Payload passes the target edge |
| oops | 24 | Payload lost |
| cheer | 36 | Level won |
| super_cheer | 48 | 3 stars |
| sleep | 48 loop | Idle > 30 s |
| wave | 24 | Home screen |

Delivered as rendered sprite clips (no Rive rig; decided by the WP Y spike, ADR-0019; see 14-art-pipeline.md §4).

## 3. Object look and animation

| Object | Look | Animations / FX |
|---|---|---|
| Rubber ball | Glossy red rubber, subtle stripe | Squash and stretch on impact (by impulse), dust puff |
| Iron ball | Dark metal, dents, specular highlight | Heavy thud, camera micro-shake, sparks on metal |
| Wooden box | Planks, metal corners | Wood chips on hard impact, creak on rope tension |
| Balloon | Translucent pink, string | Bob and sway; pop sequence (8 frames) |
| Boom barrel | Orange barrel with a fuse | Fuse sparkle, 16-frame explosion + shockwave ring + debris |
| Ice block (W4) | Translucent with internal bubbles | Melt (shrink + drip particles), shine |
| Launcher | Brass/steel turret with gears | Recoil, gears spin while reeling, steam puff |
| Hook | Chunky 3-claw grapple | Claws open in flight, clamp on attach |
| Rope | Braided rope texture | Sag/tension shading, recoil whip on release |
| Anchor | Brass ring on a bolt | Idle glow pulse; spin on attach |
| Target | Three kinds: basket, pad, pipe (`kind` in the level file) | Ring fills during settle; celebratory burst |
| Target accepts markers | Vector glyphs on a dark disc with a light outline, in a row 0.12 m above the target: one per accepted payload kind (rubber ball: red ball with a seam; iron ball: grey ball with a highlight; wooden box: brown crossed square; balloon: pink oval on a string; boom barrel: red barrel with a yellow band), a letter chip per `tag:<t>`, a grey "?" for an unknown id; none when `accepts` is empty (05-level-format-spec.md §3.4) | Static |
| Solids | 1 m material tile per material (wood, metal, stone, rubber, ice), tiled across boxes and clipped into polygons and circles (14-art-pipeline.md §3); `chain` ground is a 0.14 m strip of the tile with round caps at every point | Static |
| Gear collectible | Shiny golden cog | Rotation loop, magnet pop when collected |
| Lever, gate, platforms | Mechanical, with bolts. As built (WP AB): lever = bracket at the pivot + 9-slice arm turning with the body + red knob; gate = steel panel with fixed hazard-striped caps, stretched to any length (horizontal gates turned a quarter turn); platform and seesaw plank = tiled 9-slice, seesaw with an upright fulcrum; button = 2 frames (up, pressed) on the sensor bottom edge; spring = 3 compression frames, fully compressed after a fire, easing back over 0.25 s | Clunk, slide with dust, light indicators |
| Saws, spikes, fire, electric | Readable danger silhouettes. As built: spikes = seamless 1 m strip (tall boxes are wall spikes pointing left); saw blade scaled to its radius and spun; electric = emitter sprites at both ends + an arc drawn in code (fixed flicker pattern while live, faint line while off); fire drawn in code (glow + swaying tongues) | Spin blur, heat haze shader, electric arcs |
| Water and wind zones | Water: gradient fill, caustic lines and a 1 m periodic surface strip scrolling with time. Wind: very faint fill and streaks drifting downwind (golden-ratio positions, no randomness). Both drawn in code apart from the water strip | With reduced motion the cosmetic clock stays at 0: water, wind, saw, arc and flames hold still |

## 4. World themes

| World | Palette | Signature environment animation |
|---|---|---|
| Workshop | Warm wood, brass, teal | Swinging lamp light, dust motes in sunbeams |
| Forest | Greens, golden light | Swaying foliage, fireflies, flowing stream |
| Factory | Steel, copper, steam | Pistons, conveyor lights, steam vents |
| Ice World | Blues, white, violet | Snowfall, aurora in the far background |
| Sky City | Pastel sky, white stone | Drifting clouds, flying lanterns |
| Space Station | Navy, neon cyan/magenta | Blinking panels, a slowly rotating planet |
| Volcano | Basalt, orange glow | Lava glow pulse, embers |
| Deep Sea | Teal, bioluminescent | Caustics, bubbles, jellyfish |

**Forest as built (WP AH, 2026-12-23).** The theme comes from the level's world (`LevelDefinition.worldId`, else the level id prefix; manifest `theme`, built-in map `kDefaultWorldThemes` without a manifest; `resolveWorldTheme` in `lib/game/render/world_theme.dart`). Forest levels draw `ThemeBackground` behind every layer: a warm sky fading to sunlit green, the sun's glow top right, four golden light shafts, three treetop silhouette layers that sway gently, and drifting, pulsing fireflies (golden-ratio positions, fixed sines, no randomness). It is a plain component with no body and its own cosmetic clock; with reduced motion the clock stays at 0 and the picture is still. The letterbox is deep forest green. Solids use the `w2_forest` tiles where the material has one: `wood` → mossy log bark, `stone` → grassy earth; `metal`, `rubber` and `ice` keep their common tiles (no level-format change). Falling platforms are weathered planks on a bark beam with rope-lashed ends (an intact and a cracked look); branches are a bark knot at the root, a tapering limb that stretches to the branch length and bends along an arc, and a leafy tip. The flowing stream is the existing water zone. World 1 is unchanged (no background, common atlas only).

**Factory as built (WP AO, 2026-12-24).** Factory levels draw `ThemeBackground` with `FactoryBackground`: a cool steel haze over a warm furnace glow, two rows of sawtooth sheds with chimneys and lit windows, slowly turning cogs, pumping pistons, pipes and rising steam. It is pale and cool so the copper and brass in front stand out; it uses fixed sines and tables (no randomness) and is still with reduced motion. The letterbox is dark steel blue. Solids use the `w3_factory` tiles: `metal` → riveted iron plate with a copper cap, `stone` → red brick with a steel cap, `wood` → freight planks with copper straps; `rubber` and `ice` keep their common tiles (no level-format change).
- **Conveyor:** a cleated belt round two spoked rollers, an iron side panel and chevron lamps. Positive `speed` moves the top surface right, turns the rollers clockwise and points the lamps right. While it runs, two lamps in three are lit and the gap steps along with the belt; stopped, everything is still and every lamp is dark. Reduced motion holds the belt still with every lamp lit.
- **Cog:** a copper wheel with six spokes, one brass tooth sprite repeated `teeth` times and a fixed hub cap; any radius and tooth count.
- **Pulley:** two copper trays with brass lugs, each hung by a sling from a steel cable that runs over two sheaves. Cable twist and sheaves move with the trays.
- **Electric barrier (factory):** live = open prongs round bright orbs, with two jagged arcs in a blue glow; off = prongs shut over dark orbs and a row of small dots. The outline differs, not only the colour. Other worlds keep the common emitters.

## 5. UI

- Chunky 3D-looking buttons (rendered or 9-slice from renders) with a press-down animation.
- The World Map is a 3D-rendered winding path with level nodes. Completed nodes show earned stars; the current node bounces.
- Star award: each star flies in, lands with squash and stretch and spawns sparkle particles.
- The coin counter ticks up, with coins flying from the star area to the counter.
- Screen transitions: iris wipe or curtain, at most 350 ms.

## 6. Juice checklist (every interaction must have at least 2 of these)

Sound · particles · squash/stretch · camera shake · hit-stop (2–4 frames) · flash/glow · Hookie reaction · haptic.
Reduce-motion mode turns off shake, hit-stop and large flashes.

**Effects as built (WP P, R, T; `lib/game/fx/`, constants in `lib/core/constants/render_constants.dart`).** All cosmetic and deterministic (no randomness); they never touch a body.
- **Launcher recoil + steam puff:** on `HookFired` (the visual event channel, ADR-0018), the turret kicks back 0.12 m along its barrel over 0.22 s, and a steam puff swells, drifts and rises from the muzzle, 0.7 m from the pivot, over 0.5 s. The puff plays the 6-frame atlas clip `common_fx_steam_puff_00`–`_05`, mirrored when the barrel points left.
- **Anchor glow:** a halo that fades in while the aim line or hint snaps to the anchor, or while the rope is tied to it (set by `HookAttached`/`RopeRetargeted`, cleared by `RopeReleased`/`RopeCut`), and pulses with a 1.1 s period while shown; it fades out otherwise.
- **Gear pop:** when a collected gear is removed, a stand-in cog swells to 1.4× then shrinks and fades over 0.3 s, with 6 sparkles at fixed angles, drawn from `common_fx_sparkle_00`/`_01` and twinkling between them. The gear's body is still removed on the collecting tick.
- **Anchor spin:** when a rope ties to an anchor, its ring turns once clockwise over 0.45 s, eased out (`kAnchorSpinSeconds`, `kAnchorSpinTurns`).
- **Fallback:** without the atlas frames, the puff and sparkles are drawn as code circles.
- **Reduce motion:** no recoil (the puff stays), no anchor spin, a steady glow without pulse, and the gear only fades (no swell, no sparkles). The setting reaches the game as `GamePresentation.reduceMotion` (03-low-level-design.md §4.1); every new effect must check it. It also turns off everything in the next point that moves.
- **Impacts (WP AU, ADR-0023; `lib/game/feedback/`, constants in `lib/core/constants/feedback_constants.dart`):** a hit squashes the payload along the contact normal by its softness, raises dust above 3.5 m/s, shakes the picture by impulse and freezes it for 3 frames when it is heavy. Barrels explode with a ring, 4 frames of freeze and the largest shake; balloons and other lost payloads pop; water splashes. Freezes are at least 0.6 s apart.
- **Delivery effect:** the equipped one plays over each target on a win (`delivery_effect.dart`).
- Not done yet: the launcher gears spinning while reeling.

Outside the game, the Level Complete stars appear without animation when reduce motion is on. The equipped cosmetics (`GamePresentation.loadout`) are worn in the game: hook, rope and launcher are tinted, hats are models in Hookie's own frame (`assets/models/hat_*.glb`).

## 7. Audio

| Category | Items |
|---|---|
| Music | Menu loop, 1 loop per world (60–90 s, seamless), boss variants (layered intensity), win stinger |
| Hook | Aim tick, fire "thwip", claw open, attach "clank", re-anchor "twang", release "snap", reel loop (pitch by load), miss "thunk" |
| Impacts | Per material pair: rubber, wood, metal, stone, ice (3–5 variations each; volume and pitch set by impulse) |
| Objects | Balloon pop, barrel fuse + boom, water splash, fire whoosh, electric zap, gear chime |
| Mechanisms | Lever clunk, gate slide, platform hum, spring boing, pulley squeak |
| Ambience | 1 bed per world (birds, factory hum, wind) |
| UI | Button tap, star 1/2/3 (rising pitch), coin tally, purchase |
| Hookie | 10–12 short non-verbal vocalisations |

**As built:** everything is synthesised by `tool/audio/synthesize.py` (ADR-0023): 42 effects (`assets/audio/sfx/*.wav`) and 4 loops of 32–44 s (`assets/audio/music/<theme>.m4a` and `menu.m4a`). A theme without a track plays the menu music. Not built: ambience, Hookie's voice, boss variants, pitch by load or impulse.

Format: AAC (`.m4a`) for music, because iOS does not play OGG; WAV for SFX; about −14 LUFS for music. All SFX are loaded once at startup. Impact sounds are rate-limited to one per body per 80 ms.

## 8. Licensing

`assets/CREDITS.md` lists the source and licence of every third-party asset (models, textures, HDRIs, fonts, sounds). Only use CC0/CC-BY assets or ones bought with commercial rights. Store original `.blend` files in a separate art repository or Git LFS.
