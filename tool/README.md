# tool/ — developer scripts

The Dart scripts run with `dart run tool/<script>.dart`; they parse arguments with `package:args` and join paths with `package:path` (dev dependencies). On Windows Git Bash: `bash scripts/dart.sh run tool/<script>.dart`). The art scripts run inside Blender or under Blender's bundled Python; see [art/README.md](art/README.md).

| Script | Purpose | Used in |
|---|---|---|
| `validate_levels.dart [options]` | Runs validator rules L000–L012 on the manifest, every level it lists and the sandbox level, plus L009 (solution file exists; a warning, or an error with `--require-solutions`) and the static part of L010 (the solution parses, names the level, expects `won`, uses ≤ `stars.maxMoves`). The replay itself runs in `flutter test test/replay`. Options: `--levels-dir=<dir>` (default `assets/levels`), `--sandbox=<file>`, `--no-sandbox`, `--solutions-dir=<dir>` (default `<levels-dir>/../solutions`), `--require-solutions`, `-h`. Exit 0 = clean or warnings only, 1 = errors, 64 = bad arguments | CI (`--require-solutions`), pre-commit |
| `fuzz_solution.dart <levelId> [--runs=200] [--seed=1]` (also `--runs 50`; options in any order) | Replays the solution with every command's tick jittered by up to ±6 and every fire angle by up to ±0.03 rad, and prints the success rate. It runs `test/replay/fuzz_test.dart` under `flutter test` (native Box2D) with `--dart-define=FUZZ_LEVEL/FUZZ_RUNS/FUZZ_SEED`. Same seed, same report. Exit 0 = ≥ 80 %, 1 = below target or failed, 64 = bad arguments | Level PRs, nightly |
| `difficulty_report.dart [levelId...] [options]` | Measures how forgiving recorded solutions are (docs/07-level-design-guide.md §9, "Tolerance analysis"). For each command, with the others fixed, it reports the widest contiguous tick window and fire-angle window around the recorded value that still wins. It also prints a seeded jitter curve: the win rate at ±0.01/0.02/0.03/0.05/0.08 rad and ±3/6/12 ticks. Output is markdown, with the levels ranked by their tightest tick window. It runs `test/replay/difficulty_report_test.dart` under `flutter test` with `--dart-define=DIFFICULTY_*`; that test is skipped in normal runs. No level ids = every level in the manifest. Options: `--runs=100` (per curve point), `--seed=1`, `--max-ticks=120`, `--max-angle-steps=500` and `--angle-step=5` (both in 0.001 rad), `-h`. Deterministic; W1 takes about 90 s. Exit 0 = report printed, 1 = run failed, 64 = bad arguments | Level tuning, ad hoc |
| `new_level.dart <levelId> [options]` | Starts a new level: a valid starter level, an empty brief and the manifest entry. For a new world also `--world-name=<name>` (required), `--theme=workshop\|forest\|factory` and `--unlock-stars=<n>`; it adds the world and its asset folders to `pubspec.yaml`. `--name=<text>` names the level. Never overwrites. Exit 0 = created, 1 = not possible, 64 = bad arguments | Level work |
| `audio/synthesize.py [--only name …]` | Writes every sound effect and music loop to `assets/audio/` (Python with numpy, and ffmpeg for the music). Same output every run | Audio changes |
| `check_imports.dart [-h]` | Enforces layer import rules (docs/16-coding-standards.md §2). Exit 0 = clean, 1 = violations, 64 = bad arguments | CI |
| `cli_args.dart` | Shared helper, not a tool: `package:args` parsing, usage errors and exit codes for the scripts above | — |
| `solve_level.dart <levelId>` | *Planned:* headless brute-force search over angle/timing grids to find shortcuts or confirm solvability (ADR-0016) | Nightly |
| `level_stats.dart` | *Planned:* body counts, entity counts and estimated difficulty per level | Ad hoc |

## Art scripts (`tool/art/`)

Full commands, requirements and conventions: [art/README.md](art/README.md). Pipeline overview: [docs/14-art-pipeline.md](../docs/14-art-pipeline.md).

| Script | Purpose | Used in |
|---|---|---|
| `art/build_all.sh` | Runs the five steps below in order (scene, models, renders, atlases, validation) | Art pipeline |
| `art/build_master_scene.py` | Builds `art/master_scene.blend`: camera, lights, `MAT_*` materials, render settings (run in Blender) | Art pipeline |
| `art/build_models.py [-- --only a,b]` | Models each asset in metres from `payload_specs.dart`; one `.blend` per asset (run in Blender) | Art pipeline |
| `art/render_sprites.py -- --config <name> \| --all` | Blender headless render of layers and frames from `art/configs/<name>.yaml` at 128 px/m | Art pipeline |
| `art/pack_atlases.py --atlas <name>` | Packs frames into `assets/images/<atlas>/<tier>/<atlas>.atlas.{png,json}` for the high, standard and low tiers | Art pipeline |
| `art/export_glb.py`, `art/render_backdrops.py`, `art/render_ui_art.py` | Models, backdrops, key art and icons for the real-time 3D scene and menus (docs/14-art-pipeline.md, "Real-time 3D models") | Art pipeline |
| `art/validate_assets.py [-v] [--skip-renders]` | Checks configs, renders and atlases (naming, pivots, size budgets); `--skip-renders` on a clean checkout | Art changes; CI runs `--skip-renders` (`.github/workflows/assets.yml`, numpy only, no Blender) |

Scripts that run the simulation headlessly import `package:hook_it/...` and use the same `LevelWorld.stepOneTick()` as the game, through `replay()` (docs/10-testing-strategy.md §2). Because the game code imports Flame and native Box2D, they run under `flutter test`, not plain `dart run`.
