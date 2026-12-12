# AGENTS.md — rules for AI coding agents

Read this file before changing code. (Symlink or copy it to `CLAUDE.md` if your tool expects that name.)

## Project in one paragraph
Hook It is a Flutter + Flame + Forge2D physics puzzle game, with flutter_bloc/flame_bloc for state and a 3D-rendered 2.5D art style. The player aims a fixed launcher and fires a single rope that can tether a payload, retarget to an anchor (swing), reel, and release. Levels are JSON. The simulation is deterministic (fixed 1/60 s ticks), and every level has a recorded solution that CI replays.

## Read before working on…
| Area | Docs |
|---|---|
| Project setup / folders | docs/15-project-setup.md, docs/16-coding-standards.md |
| Any gameplay code | docs/03-low-level-design.md, docs/04-physics-spec.md, ADR-0017 (Box2D v3 API) |
| Rope / hook | ADR-0003, ADR-0008, ADR-0013, ADR-0017 |
| Levels | docs/05-level-format-spec.md, docs/07-level-design-guide.md |
| UI / screens / state | docs/06-controls-and-ux.md, ADR-0014 |
| Art / animation / assets | docs/08-art-and-audio.md, docs/14-art-pipeline.md, ADR-0015 |
| Economy / ads | docs/09-economy-and-monetization.md, ADR-0012 |

## Hard rules
1. **Never step physics with a variable dt.** Physics only advances in `LevelWorld` fixed ticks (ADR-0004).
2. **Never use randomness in gameplay.** Cosmetic randomness uses a separate `Random` and never touches bodies.
3. **Never change the physics world inside contact callbacks.** Record into `ContactLog`; process in `postStep`.
4. **`lib/simulation/` must not import Flutter widgets, Flame or Bloc.**
5. **Only visual-only Flame components may use `flame_bloc`.** Components that affect physics never read bloc state; UI → game goes through `GameplayBloc` → `HookItGameController` → `GameCommand` (ADR-0014).
6. **All lengths are metres.** No pixel values in gameplay code or level files (ADR-0005).
7. Tuning constants live in `lib/core/constants/`. No magic numbers in components.
8. If you change physics constants or simulation code, run `flutter test test/replay`. If replays fail, stop and report which levels broke; don't re-record solutions without being asked.
9. Level JSON changes need a matching solution file and must pass `dart run tool/validate_levels.dart`.
10. Architectural changes need a new ADR in `docs/adr/` (use the template) and an update to the ADR index.

## Agent skills
Installed from `flutter/skills` and `dart-lang/skills` into `.claude/skills/` (Claude Code) and `.agents/skills/` (other agents); versions pinned in `skills-lock.json`. **Before starting any task in the table below, load the matching skill (Claude Code: the `Skill` tool) without being asked. Load every skill that applies, and load it again if the task changes.** Where a skill conflicts with this file or the docs, this file wins (e.g. mocks use mocktail, not mockito; physics only in `LevelWorld` fixed ticks). When the game is built with Flame, use bloc for state, as Flame recommends: flutter_bloc for UI and flame_bloc inside the game (visual-only components, rule 5).

| Task | Skill |
|---|---|
| Flame components, camera, input, game loop | `flutter-flame-games` |
| Project structure / layering | `flutter-apply-architecture-best-practices` |
| go_router setup | `flutter-setup-declarative-routing` |
| Responsive screens / layout errors | `flutter-build-responsive-layout`, `flutter-fix-layout-issues` |
| Widget previews | `flutter-add-widget-preview` |
| Localization | `flutter-setup-localization` |
| JSON models (hand-written) | `flutter-implement-json-serialization` |
| HTTP | `flutter-use-http-package` |
| Widget / integration tests | `flutter-add-widget-test`, `flutter-add-integration-test` |
| Unit tests / coverage | `dart-add-unit-test`, `dart-collect-coverage`, `dart-migrate-to-checks-package` |
| Mocks | `dart-generate-test-mocks` (adapt to mocktail) |
| Analyzer / lints | `dart-run-static-analysis` |
| Runtime errors | `dart-fix-runtime-errors` |
| `pub get` conflicts | `dart-resolve-package-conflicts` |
| Dart idioms | `dart-use-pattern-matching`, `dart-use-primary-constructors`, `dart-use-path-package` |
| Doc comments | `dart-write-documentation`, `dart-use-doc-examples` |
| `tool/` CLI scripts | `dart-build-cli-app` |
| Native / FFI | `dart-setup-ffi-assets`, `dart-use-ffigen` |

## Working in parallel
Several agents may work at once. `progress/TASKS.md` is the board: work packages (WPs), the paths each one owns, dependencies and the shared-file owners.
1. **Claim:** pick a WP marked READY. On `main`, set it to `IN PROGRESS (<agent>, <machine>, <date>)` and commit only that line.
2. **Isolate:** work in your own git worktree on branch `wp/<id>-<slug>` (Claude Code: `EnterWorktree`, or `git worktree add ../hook_it-<id> -b wp/<id>-<slug>`).
3. **Stay in your lane:** edit only the paths your WP owns. Contract files from C0 are frozen. Need a change elsewhere (a package, a shared file, a contract)? Add a line under **Requests** in TASKS.md and stub around it; don't edit it.
4. **Code against contracts, not branches:** depend on C0 types and interfaces; fake what isn't merged yet (mocktail).
5. **Hand off:** rebase on `main`, run `bash scripts/check.sh` until green, tick your checklist, set the WP to `REVIEW (<branch>)`, and run `bash scripts/session.sh end "<summary>" "<next>"`.
6. **Integrate:** only the integrator (WP F, or the user) merges to `main`, one branch at a time, re-running the checks after each merge, then marks the WP DONE and the next ones READY.

## Conventions
- Dart 3, null safety, sealed classes for commands, events and states.
- flutter_bloc (Cubit for simple state, Bloc for event flows), flame_bloc, go_router, freezed + json_serializable, feature-first folders (`bloc/ view/ widgets/`).
- Blocs are tested with `bloc_test`; mocks use `mocktail`.
- File names `snake_case.dart`; one public class per file where practical.
- Prefer immutable value objects in `lib/simulation/`; pure functions for transitions.
- Tests mirror the `lib/` path under `test/`.

## Commands
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test                         # all
flutter test test/simulation         # fast unit tests
flutter test test/replay             # level solvability
dart run tool/validate_levels.dart
dart run tool/fuzz_solution.dart w1_007
flutter run --dart-define=DEBUG_TOOLS=true
```

## Definition of done
Analyzer clean · tests pass (including replay) · docs/ADR updated if behaviour or format changed.
