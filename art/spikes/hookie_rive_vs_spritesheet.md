# Spike: Hookie as rendered sprite sheets vs a Rive rig (docs/14 §4)

**Date:** 2026-12-12 · **WP:** G · **Status:** recommendation, for the integrator and art lead to decide

## What was built

- `art/hookie/hookie_spike.blend` is a stand-in Hookie: a round teal body, eyes,
  eyelids and an antenna, about 0.6 × 0.75 m. It has an 11-frame idle loop with a
  blink and a 2 cm bob, at 24 fps.
- The clip went through the normal pipeline (`art/configs/hookie_idle_blink.yaml`):
  rendered at 128 px/m, then packed at all three tiers into
  `art/spikes/hookie_spike_atlas/<tier>/hookie_spike.atlas.{png,json}`.
  `meta.clips` lists the frame order and the fps.
- No Rive file was made. The Rive figures below are **estimates**, not measurements.

## Measured (sprite sheet, this spike)

| Tier | Trimmed frame (px) | PNG per frame | 11-frame atlas |
|---|---|---|---|
| High (128 px/m) | 82 × 96 | ≈ 11.9 KB | 512 × 256, 128 KiB |
| Standard (96 px/m) | 63 × 73 | ≈ 8.3 KB | 512 × 256, 90 KiB |
| Low (64 px/m) | 42 × 49 | ≈ 4.6 KB | 256 × 256, 49 KiB |

Rendering the clip took ≈ 6 s (Eevee). Packing and validation take seconds.

## Projected to the full clip list (docs/08 §2)

The clip list totals **≈ 430 frames**: idle 48, 3 fidgets × 36, aim 16, fire 12,
strain 24, watch 24, near_miss 18, oops 24, cheer 36, super_cheer 48, sleep 48,
wave 24.

| | Spike-sized Hookie (0.75 m) | Production Hookie (~1.2 m, ≈ 2.5× pixels) |
|---|---|---|
| Disk, high tier | ≈ 5.1 MB | ≈ 13 MB |
| Disk, all 3 tiers shipped | ≈ 10.7 MB | ≈ 27 MB |
| GPU memory, high (RGBA8, ~430 × 7.9 k px) | ≈ 14 MB | ≈ 34 MB |
| GPU memory, standard | ≈ 8 MB | ≈ 20 MB |

The 1.2 m production size is an assumption: Hookie sits in the launcher and
reacts close to the camera. Extra detail (textures, a tool belt) lowers PNG
compression further, so these production numbers are a lower bound.

**Rive estimate:** about 8–12 rendered parts (body, 2 × eye, 2 × lid, pupils,
antenna, arms, mouth shapes), each rendered with `render_sprites.py` as a `static`
asset. That fits in one 512² atlas per tier, ≈ 0.2–0.4 MB on disk for all tiers,
≈ 1 MB of GPU memory. The `.riv` with all state machines is typically tens of KB.

## Comparison

| | Rendered sprite sheets | Rive rig from rendered parts |
|---|---|---|
| **Size** | Large. A full set is ≈ 27 MB for all tiers, which goes over the 25 MB common-atlas budget (docs/14 §6) by itself | Small (< 1 MB) |
| **Runtime cost** | Cheapest: one textured quad per frame, batches with the common atlas. GPU memory is the cost (20–34 MB) | One artboard per frame through `flame_rive`, so some CPU per frame. Fine for a single character; profile on the low-tier device |
| **Blending** | None. Aim tracking needs 16 direction frames and snaps between them; clips cut hard | State machine. Aim follows the angle continuously; idle → fire → watch blend smoothly |
| **3D fidelity** | Full: real lighting and turns are rendered | Limited to what flat parts can fake. Extreme turns (wave, super_cheer spins) look wrong |
| **Workflow** | Fully scripted and deterministic: change the .blend, run `build_all.sh`, validated | Parts are scripted (same pipeline), but rigging and animation are manual in the Rive editor: not reproducible from a script, and a binary to review. A part change needs a manual re-import |
| **Tooling risk** | None (pipeline exists, validated in this WP) | New dependency (`flame_rive`), plus a Rive editor licence for the team plan |

## Recommendation

Keep the **hybrid plan in docs/14 §4**. The numbers support it:

1. **Rive rig from rendered parts** for the long and looping clips: idle,
   3 fidgets, aim_track, watch, strain_loop, sleep. They are about 75 % of the
   frames and need blending (aim).
2. **Rendered sprite sheets** (this pipeline, `type: clip`) for 2–3 short hero
   moments that need real 3D turns: super_cheer (48 frames), oops (24), and
   possibly wave (24). That is ≈ 100 frames, ≈ 6 MB for all tiers at production
   size, which fits the common budget.
3. Before committing to Rive, do a 1-day follow-up spike. Render Hookie's parts
   with `render_sprites.py` (`type: static`, one config per part), build the
   idle + aim_track state machine in Rive, and measure frame time with
   `flame_rive` on the low-tier reference device. If it costs more than about
   1 ms per frame there, fall back to sprite sheets for everything at standard
   and low tier only. Also ship each tier through asset delivery, not all three,
   which cuts the disk cost to about a third.
