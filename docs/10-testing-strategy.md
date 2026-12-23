# 10 — Testing Strategy

## 1. Test pyramid

| Layer | Tool | What | Runs |
|---|---|---|---|
| Unit | `flutter test` | Simulation core: rope state machine, win evaluator, stars, tick clock, command log, level parser/validator, economy math | Every commit |
| Replay (golden gameplay) | `flutter test test/replay` | Load each level, replay its solution headless, assert `expect.result` within `expect.maxTick` and `moves`; replays are bit-identical | Every commit (CI) |
| Robustness fuzz | `flutter test test/replay/fuzz_test.dart` (20 runs per level); `dart run tool/fuzz_solution.dart <levelId>` for long runs | Jitter every command tick and fire angle, report success rate (target ≥ 80%) | Every commit (short); on level change, nightly (long) |
| Component | `flame_test` | Hook raycast hits, rope attach/detach, contact processing order | Every commit |
| Bloc | `bloc_test` + `mocktail` | GameplayBloc (event → state for every GameEvent), WalletCubit (spend/earn), ProgressCubit (best result), CosmeticsCubit, SettingsCubit | Every commit |
| Widget | `flutter test` | HUD, Level Complete screen, World Map gating (with mocked blocs) | Every commit |
| Integration | `integration_test` | App launch → play level 1 via scripted input → complete → progress saved | Before release |
| Device / performance | Manual + Flutter DevTools | Frame time, physics step time, memory on low/mid devices | Each milestone |

## 2. Headless replay harness

`lib/game/replay/replayer.dart` (it imports Flame and Forge2D, so it runs under `flutter test`, not plain `dart run`):

```dart
ReplayResult replay(LevelDefinition level, Iterable<GameCommand> commands, {int maxTick = kReplayMaxTicks});
ReplayResult replaySolution(LevelDefinition level, Solution solution); // maxTick = expect.maxTick

final class ReplayResult {
  final WinStatus status;                       // Won, Failed, or InProgress if it ran out of ticks
  final int tick, moves, gears;
  final List<GameEvent> events;
  final Map<EntityId, BodySnapshot> payloads;   // final x, y, angle, vx, vy of surviving payloads
  bool get won;
  bool matches(SolutionResult result);          // won ↔ Won, failed ↔ Failed
}
```

`replay()` builds the level in a fresh `LevelWorld` with `LevelFactory().build(level, world, addComponents: false)`, creates `SimulationRules`, queues every command at its tick, and calls `world.stepOneTick()` until the attempt is won or failed or `maxTick` has run. It destroys the native world before returning. Call `initializeForge2D()` once first (in tests, in `setUpAll`).

`stepOneTick()` is the same code path as the per-frame loop. Don't make a separate "test physics" path.

`test/replay/`:

| File | What |
|---|---|
| `replay_helpers.dart` | `manifestLevels()`, `loadLevel(entry)`, `loadSolution(entry)` from `assets/` |
| `all_levels_test.dart` | Every manifest level: the solution's `levelId` matches; `result.matches(expect.result)`; `tick ≤ expect.maxTick`; `moves ≤ expect.moves` and `≤ stars.maxMoves`; the `LevelWon` event agrees. Then every level twice: identical tick, moves and **bit-identical** final payload snapshots (validator rule L010, determinism) |
| `fuzz_test.dart` | `fuzzSolution(level, solution, runs:, seed:)` for every level (20 runs by default) must reach `kFuzzTargetRate` (80 %). `--dart-define`s `FUZZ_LEVEL`, `FUZZ_RUNS` and `FUZZ_SEED` narrow and lengthen it; `tool/fuzz_solution.dart` uses them |
| `validate_solutions_test.dart` | L009 and the static L010 checks of `tool/validate_levels.dart` on temporary fixtures |

**Fuzz** (`lib/game/replay/solution_fuzzer.dart`): `jitterCommands` moves **every command's tick** by up to ±`kFuzzTickJitter` (6; never below 0 or before the previous command) and every fire angle by up to ±`kFuzzAngleSteps` × `kAngleQuantum` (±0.03 rad), from a `Random` seeded with `seed`. Each run may take up to `expect.maxTick` plus the largest delay. Same seed, same `FuzzReport`.

```bash
flutter test test/replay                                 # replays + short fuzz of every level
dart run tool/fuzz_solution.dart w1_005 --runs=200 --seed=1   # long fuzz of one level; exit 1 below 80 %
```

Long-fuzz results (200 runs, seed 1, after the W1 tuning of 2026-12-23): w1_001–004 200/200; w1_005 198, w1_006 200, w1_007 195, w1_008 186, w1_009 200, w1_010 193 (93–100 %). Later levels should stay in the 80–95 % band (07-level-design-guide.md §3); briefs record each level's number.

## 3. Unit test checklist (simulation)

- [ ] Every row of the rope transition table (03-low-level-design.md §1.4)
- [ ] Release while firing is ignored
- [ ] Payload destroyed while tethered → rope cut → idle
- [ ] Retarget miss keeps the tether and counts a move
- [ ] Successful retarget stops reeling; a retarget miss keeps reeling
- [ ] Retargeting shot that hits the held payload is a miss
- [ ] Win requires all deliveries at the same time, and settle ticks are reset when a payload leaves
- [ ] Settle requires speed < `kSettleSpeed`
- [ ] Out of bounds → Failed
- [ ] Stars: all combinations of gears/moves
- [ ] Tick clock: large frame dt is capped; steps ≤ max
- [ ] Angle quantisation round-trip
- [ ] Level validator: one failing fixture per rule code L001–L012
- [ ] Level schema migration v1 → v2 (once v2 exists)
- [ ] Progress repository: best result kept; corrupted JSON recovered

## 4. When a replay test breaks

A broken replay means the simulation behaviour changed. Ask:
1. Was it **intended** (tuning change)? → Re-record the affected solutions, review each level by hand, and commit the new solutions with a note in the PR.
2. **Unintended** (refactor, dependency bump)? → It's a bug. Fix it or revert.

Upgrading Flame or Forge2D: do it on its own branch, run all replays plus the fuzz, and compare success rates before and after.

## 5. Performance tests

- Debug overlay shows the physics step time (moving average) and body count.
- Stress level `stress.json`: 60 dynamic bodies, 3 movers, 1 rope. It must hold 60 fps on the reference mid-range device.
- Profile in `--profile` mode only.

## 6. CI (GitHub Actions)

`.github/workflows/ci.yml`, on pushes to `main` and on pull requests (ubuntu, Flutter stable):

```yaml
- run: flutter pub get
- run: dart run build_runner build
- run: dart format --output=none --set-exit-if-changed lib test tool
- run: flutter analyze
- run: dart run tool/check_imports.dart
- run: flutter test --coverage --exclude-tags golden
- run: flutter test test/replay                              # explicit, so a broken replay is easy to spot
- run: dart run tool/validate_levels.dart --require-solutions # L000–L012; missing solution = error
```

Locally, `bash scripts/check.sh` runs format, analyze, import boundaries and `flutter test --exclude-tags golden` (on Windows it calls Dart through `scripts/dart.sh`). Every machine that runs `flutter test` needs a C toolchain for native Box2D (ADR-0017). It also needs the real art: atlas PNGs under `assets/images/` are Git LFS files, and a fresh clone or `git worktree add` may hold only LFS pointer text. Run `git lfs pull` before testing, or the atlas tests (`test/game/render/`, `hook_it_game_test.dart`, `gameplay_screen_test.dart`) fail to decode the images. Art validation (`tool/art/validate_assets.py --skip-renders`) is not in CI yet: it needs Blender's Python or a numpy-only path.

Coverage target: ≥ 85% for `lib/simulation`, `lib/levels` and all blocs/cubits. No target for rendering code.

## 7. Manual test pass (each release candidate)

- Play all levels in order on two devices (a low-end Android 9 device and a recent Android).
- Rotate / background / return during a swing, and while an ad is showing.
- Airplane mode (ads fail gracefully).
- Fresh install vs upgrade (progress migration).
- Very large font and left-hand mode.
