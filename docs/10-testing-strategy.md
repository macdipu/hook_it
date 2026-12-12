# 10 — Testing Strategy

## 1. Test pyramid

| Layer | Tool | What | Runs |
|---|---|---|---|
| Unit | `flutter test` | Simulation core: rope state machine, win evaluator, stars, tick clock, command log, level parser/validator, economy math | Every commit |
| Replay (golden gameplay) | `flutter test test/replay` | Load each level, replay its solution headless, assert `Won` within `expect.maxTick` and `moves` | Every commit (CI) |
| Robustness fuzz | `dart run tool/fuzz_solution.dart` | Jitter solution timing/angles, report success rate (target ≥ 80%) | On level change, nightly |
| Component | `flame_test` | Hook raycast hits, rope attach/detach, contact processing order | Every commit |
| Bloc | `bloc_test` + `mocktail` | GameplayBloc (event → state for every GameEvent), WalletCubit (spend/earn), ProgressCubit (best result), ShopBloc | Every commit |
| Widget | `flutter test` | HUD, Level Complete sheet, World Map gating, Shop (with mocked blocs) | Every commit |
| Integration | `integration_test` | App launch → play level 1 via scripted input → complete → progress saved | Before release |
| Device / performance | Manual + Flutter DevTools | Frame time, physics step time, memory on low/mid devices | Each milestone |

## 2. Headless replay harness

```dart
Future<ReplayResult> runReplay(LevelDefinition level, CommandLog log, {int maxTicks = 3600}) async {
  final game = HookItGame(level: level, events: RecordingSink(), replay: log);
  await game.onLoad();                       // no GameWidget; Flame supports headless via flame_test helpers
  for (var t = 0; t < maxTicks; t++) {
    game.world.stepOneTick();                // public test hook: exactly one fixed tick
    if (game.winStatus is! InProgress) break;
  }
  return ReplayResult(status: game.winStatus, tick: game.world.clock.tick, moves: log.moveCount);
}
```

```dart
// test/replay/all_levels_test.dart
for (final entry in manifest.allLevels) {
  test('solution replays: ${entry.id}', () async {
    final r = await runReplay(await loadLevel(entry.id), await loadSolution(entry.id));
    expect(r.status, isA<Won>());
    expect(r.moves, lessThanOrEqualTo(levelMaxMoves(entry.id)));
  });
}
```

`stepOneTick()` is the same code path as the per-frame loop. Don't make a separate "test physics" path.

## 3. Unit test checklist (simulation)

- [ ] Every row of the rope transition table (03-low-level-design.md §1.4)
- [ ] Release while firing is ignored
- [ ] Payload destroyed while tethered → rope cut → idle
- [ ] Retarget miss keeps the tether and counts a move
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

```yaml
jobs:
  test:
    steps:
      - flutter pub get
      - dart run build_runner build --delete-conflicting-outputs
      - dart format --set-exit-if-changed .
      - flutter analyze
      - flutter test --coverage
      - dart run tool/validate_levels.dart   # L001–L012
```

Coverage target: ≥ 85% for `lib/simulation`, `lib/levels` and all blocs/cubits. No target for rendering code.

## 7. Manual test pass (each release candidate)

- Play all levels in order on two devices (a low-end Android 9 device and a recent Android).
- Rotate / background / return during a swing, and while an ad is showing.
- Airplane mode (ads fail gracefully).
- Fresh install vs upgrade (progress migration).
- Very large font and left-hand mode.
