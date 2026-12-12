# tool/ — developer scripts

All scripts run with `dart run tool/<script>.dart`, except the art scripts, which run inside Blender or Python.

| Script | Purpose | Used in |
|---|---|---|
| `validate_levels.dart [--require-solutions]` | Runs validator rules L001–L012 on every level in the manifest, plus L009 (solution file; error with `--require-solutions`) and the static part of L010 (the replay itself runs in `flutter test test/replay`) | CI, pre-commit |
| `fuzz_solution.dart <levelId> [--runs=200] [--seed=1]` | Replays the solution with ±6 tick / ±0.03 rad jitter and reports the success rate; runs `test/replay/fuzz_test.dart` under `flutter test` (native Box2D) | Level PRs, nightly |
| `solve_level.dart <levelId>` | Headless brute-force search over angle/timing grids to find shortcuts or confirm solvability (ADR-0016) | Nightly |
| `check_imports.dart` | Enforces layer import rules (docs/16-coding-standards.md §2) | CI |
| `level_stats.dart` | Prints body counts, entity counts and estimated difficulty per level | Ad hoc |
| `art/render_sprites.py` | Blender headless render of layers and frames from a YAML config | Art pipeline |
| `art/pack_atlases.py` | Packs frames into per-world atlases at all device tiers | Art pipeline |
| `art/validate_assets.py` | Checks naming, pivots and size budgets | CI (art changes) |

Scripts that run the simulation headlessly import `package:hook_it/...` and use the same `LevelWorld.stepOneTick()` as the game (docs/10-testing-strategy.md §2).
