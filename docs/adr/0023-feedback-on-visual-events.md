# ADR-0023: Sound, haptics and impact effects listen to the visual events

- **Status:** Accepted
- **Date:** 2026-12-24
- **Deciders:** integrator

## Context
The game was silent and hits had no weight. Sound, vibration, camera shake, hit-stop and squash all need to know what the physics did, but nothing they do may change it: every level has a recorded solution that must keep winning. We also have no composer or sound library, and every asset needs a clean licence.

## Decision
- **One listener.** `FeedbackDirector` (`lib/game/feedback/`) listens to the read-only visual events (ADR-0018) of an attempt and turns them into sounds, vibrations, shake, hit-stop, squash and bursts. New events: `PayloadHit`, `PayloadRemoved`, `MechanismActed`, `AttemptEnded`. The contact point and normal travel in `ContactHit` for these events only; no rule reads them.
- **Named, not played.** The game and the screens call a `FeedbackSink` with an `Sfx` or a `HapticPulse` (`lib/core/feedback/`). `DeviceFeedback` (`lib/data/services/`) plays them with audioplayers; tests use `SilentFeedback` or a recorder. A game without a sink has no director at all.
- **Hit-stop holds the clock between two ticks** (`LevelWorld.holdBefore`, as the tutorial does). The simulation counts ticks, not seconds, so it cannot notice.
- **Shake moves the Flutter widget** that holds both the 2D and the 3D view, so picture, overlay and touches stay aligned.
- **Reduce motion** turns off shake, hit-stop, squash and particles. Sound and vibration have their own settings.
- **Audio is synthesised** by `tool/audio/synthesize.py`, so it is ours, repeatable and small (3.4 MB). Effects are WAV; music is AAC in `.m4a`, because iOS does not play OGG.

## Consequences
- Positive: replays are unaffected; `feedback_director_test.dart` compares every tick of four levels with and without feedback. A new sound is one enum value and one file.
- Negative / costs: synthesised sound is plainer than recorded sound. Files can be replaced one by one under the same name.
- Follow-ups: ambience beds, Hookie's voice, pitch by impulse, boss music.

## Alternatives considered
| Option | Why not |
|---|---|
| `FlameAudio.play` inside components | Physics components would do audio; hard to test and to silence |
| Slowing `dt` for hit-stop | Breaks the fixed step (ADR-0004) |
| Flame camera shake | The 3D scene has its own camera and would drift from the overlay |
| A bought or CC0 sound pack | Licence checks and a purchase only the project owner can make; can still replace files later |
