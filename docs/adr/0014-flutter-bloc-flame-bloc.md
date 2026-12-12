# ADR-0014: flutter_bloc + flame_bloc for state management

- **Status:** Accepted — supersedes ADR-0009
- **Date:** 2026-12-12
- **Deciders:** Dipu

## Context
ADR-0009 chose Riverpod. The project owner wants **flutter_bloc** for the app layer. Flame has an official integration, **flame_bloc**, which lets components listen to blocs (`FlameBlocProvider`, `FlameBlocListenable`, `FlameBlocReader`). The deterministic simulation (ADR-0004) still has to stay free of UI frameworks.

## Decision
- **App layer:** `flutter_bloc`. Cubits for simple state (settings, wallet), Blocs for event-driven flows (gameplay session, shop, level select).
- **Game layer:** `flame_bloc` lets **visual-only** components react to app state, for example equipped cosmetics, HUD-linked effects, pause state and reduce-motion.
- **Simulation (`lib/simulation/`) has no bloc dependency.** Game rules never read bloc state during a tick. Anything that affects physics comes in as a `GameCommand` (ADR-0007).
- **Data flow:**
  ```
  Flame tick → GameEvent → GameplayBloc.add(GameEventReceived) → GameplayState → HUD widgets
  HUD button → GameplayBloc.add(ReelPressed) → controller.enqueue(ReelStartCommand) → next tick
  ```
- Navigation: `go_router` (unchanged). DI: `RepositoryProvider` / `MultiRepositoryProvider` (or `get_it` if preferred; pick one and stay consistent).
- Models: `freezed` for states and events where it helps (`@freezed` unions); `equatable` is acceptable for small states.
- Tests: `bloc_test` + `mocktail`.

## Bloc catalogue (MVP)
| Bloc / Cubit | Scope | Responsibility |
|---|---|---|
| `AppCubit` | App | Boot, consent, first-run flags |
| `SettingsCubit` | App | Audio, haptics, reduce motion, left-hand mode, language |
| `WalletCubit` | App | Coins balance, spend/earn |
| `ProgressCubit` | App | Level results, unlocked worlds, stars |
| `CosmeticsCubit` | App | Owned items, equipped loadout (read by Flame via `flame_bloc`) |
| `WorldMapBloc` | Route | World/level tiles, gating |
| `GameplayBloc` | Route | Session: moves, gears, rope phase, pause, hints, win/fail → result |
| `LevelCompleteCubit` | Route | Star animation sequence, coin tally, ad gate |
| `ShopBloc` | Route | Catalogue, purchase flow |

## Consequences
- ✅ Event-sourced gameplay session fits the command/event design well; easy to log and test with `bloc_test`.
- ✅ `flame_bloc` gives cosmetics and visual state to components without custom glue.
- ⚠️ More boilerplate than Riverpod code-gen; reduce with freezed unions and small cubits.
- ⚠️ Rule: **no `FlameBlocListenable` on physics-affecting components.** A reviewer must reject this.

## Alternatives considered
| Option | Why not |
|---|---|
| Riverpod (ADR-0009) | Owner preference is Bloc |
| Bloc state driving physics directly | Breaks determinism and replay |
