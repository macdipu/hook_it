# Task board (template)

Status words: TODO, IN PROGRESS (machine, date), BLOCKED (reason), DONE (date).

## T0: Template base
**DONE (2026-12-04)**
- [x] Flutter + Flame app with placeholder tokens (new_game / New Game / NewGame / newGame)
- [x] Harness: CLAUDE.md, AGENTS.md, progress/, scripts/, ADR-0001 (bloc + flame_bloc)
- [x] Pure Dart engine package packages/game_engine with tests
- [x] flutter-flame-games skill in .agents/skills (linked from .claude/skills)
- [x] scripts/create_game.sh: copy, rename, fresh progress, checks, first commit

## T1: Shared pieces to add (port from Tint Tangle when needed)
**TODO**
- [ ] Service interfaces + fakes: AdsService (test ids), AnalyticsService, persistence (BlobStore)
- [ ] Asset generator skeleton in tool/ (writePng art kit), golden test setup
- [ ] Release basics: signing config from key.properties, R8 keep rules (Room/WorkManager), privacy policy site/ + Pages workflow

## M0: Hook It project setup (docs/11-roadmap.md)
**IN PROGRESS (2026-12-12)**
- [x] Template renamed: package `hook_it`, app id `com.chowdhuryelab.hookit`, label "Hook It", portrait
- [x] Template demo (Score, tap game) and `packages/game_engine` removed; rules live in `lib/simulation/`
- [x] Dependencies added; `flame`, `flame_forge2d`, `forge2d`, `flame_bloc` pinned exactly
- [x] App shell: `main.dart` boot, `MaterialApp.router` + go_router, theme, `AppBlocObserver`, Home screen
- [x] Constants (`lib/core/constants/`), `TickClock`, `calculateStars` with tests
- [x] `tool/check_imports.dart` + `.github/workflows/ci.yml`
- [ ] `git init` + Git LFS (or separate art repo) before any `.blend`/large PNG
- [ ] Master Blender scene (art track)
