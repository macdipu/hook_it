# Rive spike (WP Y)

Throwaway benchmark for ADR-0019 (Hookie animation). Not part of the app: the
root `pubspec.yaml` does not depend on `rive` or `flame_rive`, and nothing here
is imported by `lib/`.

It draws N Hookie stand-ins (N = 1, 10, 50) in a Flame 1.38 game as:

- `sprite`: the rendered `hookie_spike` idle_blink clip (11 frames, 24 fps)
  from `art/spikes/hookie_spike_atlas/<tier>/`, one `drawImageRect` per
  instance, like `lib/game/render`;
- `rive`: a vector-rig character (`Zombie_Character.riv`) through
  `flame_rive`'s `RiveComponent`;
- `parts`: an image-parts rig with embedded PNGs (`coyote.riv`), the closest
  public sample to "Rive rig from rendered parts".

Both `.riv` files are example assets of the `rive` package (MIT, (c) Rive),
copied from the local pub cache. Each instance is a 96 × 96 logical px box.
It logs Flutter `FrameTiming` build and raster times (p50/p90), Flame
update/render time and process RSS per scenario, then exits (desktop) and
writes `spike_results.json` (Windows).

## Run

```bash
cd spikes/rive
flutter create . --platforms android,windows,web --project-name rive_spike --org dev.hookit
bash tool/fetch_assets.sh            # needs `git lfs pull` and `flutter pub get` first
flutter build windows --profile && ./build/windows/x64/runner/Profile/rive_spike.exe
flutter run --profile -d <android device>   # logs "SPIKE result ..." lines
flutter build apk --release --target-platform android-arm64 --analyze-size
```

Options: `--dart-define=SCENARIOS=sprite:1,parts:1` and `--dart-define=SECONDS=6`.

## Build gotchas found

- `rive_native` runs `dart run rive_native:setup` from CMake/Gradle, which
  **downloads prebuilt native libraries from the network at build time**.
- On Windows CMake finds the first `dart` on `PATH`. Here that was an old
  standalone Dart 3.4.1 (`C:\tools\dart-sdk`), so setup failed with
  "The current Dart SDK version is 3.4.1 … Failed to run setup command.
  Exit code: 255". Fix: put the Flutter-bundled Dart first on `PATH`
  (`export PATH="$HOME/fvm/default/bin:$PATH"`) and delete `build/windows`
  (CMake caches `DART_EXECUTABLE`).
- `flame_rive` re-exports `rive_native`, whose `Component`, `Factory`,
  `Animation` and `File` clash with Flame/Flutter/`dart:io` names; import it
  with a prefix.
- `RiveComponent` without a state machine only calls `artboard.advance`, which
  does not play animations; play an `Animation` yourself (see `HookieRive`).
- Inside Flame, Rive draws through `Factory.flutter` (Flutter canvas paths and
  images); the faster Rive Renderer (`Factory.rive`) draws to its own texture
  and is not usable from a Flame `Canvas`.

Results and the decision are in `docs/adr/0019-hookie-animation.md`.
