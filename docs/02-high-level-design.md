# 02 — High-Level Design

**Status:** Draft v1.0

## 1. Goals and constraints

| Goal | Implication |
|---|---|
| Deterministic puzzles | Fixed timestep; inputs recorded by simulation tick (ADR-0004, ADR-0007) |
| Fast content creation | Data-driven JSON levels plus an in-game debug editor (ADR-0006) |
| Testable game logic | Simulation core has no Flutter UI dependency; it is driven by commands |
| 60 fps on mid-range Android | ≤ 60 dynamic bodies per level, a visual-only rope, sprite atlases |
| Small team / solo | A few clear layers; no backend for MVP |

## 2. Layered architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│  Presentation (Flutter)                                             │
│  go_router screens: Home · WorldMap · Gameplay · LevelComplete ·    │
│  Shop · Settings      — flutter_bloc Blocs/Cubits for app state     │
└───────────────▲─────────────────────────────────────┬───────────────┘
                │ GameEvent stream                    │ GameCommand / lifecycle
┌───────────────┴─────────────────────────────────────▼───────────────┐
│  Game Bridge  (HookItGameController)                                 │
│  Owns the HookItGame instance, turns UI intents into commands,       │
│  exposes Stream<GameEvent>, HUD state (moves, gears, rope state)     │
└───────────────▲─────────────────────────────────────┬───────────────┘
                │                                     │
┌───────────────┴─────────────────────────────────────▼───────────────┐
│  Game Runtime (Flame)                                               │
│  HookItGame · LevelWorld (Forge2DWorld w/ fixed step) · Camera ·     │
│  Components (Launcher, Hook, Rope, Payload, Anchor, Target, Hazard,  │
│  Mechanism, Gear) · InputRouter · Effects · Audio                    │
│  Visual components may read Blocs via flame_bloc (cosmetics only)    │
└───────────────▲─────────────────────────────────────┬───────────────┘
                │ LevelDefinition                     │ uses
┌───────────────┴──────────────┐      ┌───────────────▼───────────────┐
│  Level System                │      │  Simulation Core (pure Dart)  │
│  LevelRepository (assets)    │      │  RopeStateMachine, HookRules, │
│  LevelParser + Validator     │      │  WinEvaluator, StarCalculator,│
│  LevelFactory (→ components) │      │  CommandLog, Tick clock       │
└──────────────────────────────┘      └───────────────────────────────┘
┌─────────────────────────────────────────────────────────────────────┐
│  Data / Services                                                    │
│  ProgressRepository · SettingsRepository · WalletRepository         │
│  (SharedPreferences, ADR-0010) · AdsService · AnalyticsService ·    │
│  AudioService                                                       │
└─────────────────────────────────────────────────────────────────────┘
```

**Dependency rule:** arrows only point down. The simulation core imports neither Flutter widgets nor Bloc. Visual-only Flame components may use `flame_bloc` (ADR-0014); physics-affecting ones may not. Flame components can depend on the simulation core, never the other way round.

## 3. Module map (folder structure)

```
lib/
├── main.dart
├── app/
│   ├── app.dart                    # MaterialApp.router
│   ├── router.dart                 # go_router config
│   └── theme.dart
├── core/
│   ├── constants/                  # physics + gameplay tuning constants
│   ├── utils/
│   └── result.dart
├── data/
│   ├── models/                     # freezed: PlayerProgress, LevelResult, Settings, Wallet
│   ├── repositories/               # interfaces + SharedPreferences impls
│   └── services/                   # ads, analytics, audio
├── features/                       # each feature: bloc/ · view/ · widgets/
│   ├── home/
│   ├── world_map/                  # WorldMapScreen (gating via ProgressCubit; no bloc)
│   ├── gameplay/                   # GameplayBloc, GameplayScreen, HUD
│   ├── level_complete/             # LevelCompleteScreen (data via route extra; no cubit)
│   ├── shop/                       # not built yet
│   └── settings/                   # SettingsCubit
├── app_state/                      # app-wide cubits: AppCubit, WalletCubit, ProgressCubit, CosmeticsCubit
├── game/
│   ├── hook_it_game.dart           # HookItGame (fresh LevelWorld per attempt)
│   ├── hook_it_game_controller.dart # HookItGameController contract + factory typedef
│   ├── game_controller.dart        # GameController (real controller, hints)
│   ├── level_factory.dart          # LevelFactory → LevelEntities (needs Forge2D, so not in levels/)
│   ├── simulation_rules.dart       # SimulationRules: commands, rope, WorldRules, win per tick
│   ├── world_rules.dart            # WorldRules: movers, zones, contacts, hazards, targets
│   ├── level_world.dart            # Forge2DWorld subclass, fixed step
│   ├── camera/
│   ├── input/                      # InputRouter, gesture → command
│   ├── replay/                     # replay(), replaySolution(), fuzzSolution() (headless)
│   ├── components/
│   │   ├── launcher/
│   │   ├── hook/                   # HookProjectile, HookSweep, RopeController, RopeEffectRunner, RopeRenderer, AimPreview
│   │   ├── payloads/
│   │   ├── anchors/
│   │   ├── targets/
│   │   ├── hazards/
│   │   ├── mechanisms/
│   │   ├── collectibles/
│   │   ├── solids/
│   │   └── zones/
│   ├── effects/
│   └── debug/                      # editor overlay, physics debug draw (DEBUG_TOOLS only)
├── simulation/                     # pure Dart, unit-tested
│   ├── commands.dart
│   ├── command_log.dart
│   ├── rope_state_machine.dart
│   ├── win_evaluator.dart
│   ├── star_calculator.dart
│   └── tick_clock.dart
└── levels/
    ├── model/                      # freezed LevelDefinition + entity defs
    ├── level_parser.dart
    ├── level_validator.dart
    └── level_repository.dart
assets/
├── levels/manifest.json
├── levels/w1/w1_001.json …                 # assets/levels/<worldId>/<levelId>.json
├── solutions/w1/w1_001.solution.json …    # assets/solutions/<worldId>/<levelId>.solution.json
├── images/  audio/  fonts/
test/                                    # mirrors lib/
├── simulation/   levels/   game/   features/   app_state/   data/
└── replay/                              # cross-cutting: replays every level solution
```

## 4. Runtime flow

### 4.1 App start
1. `main()` sets up bindings, locks portrait, initialises SharedPreferences, ads (deferred) and audio preload.
2. `MultiRepositoryProvider` → `MultiBlocProvider` (app-wide cubits) → `App` → go_router starts at `/`.
3. Home → World Map → tap a level → `/play/:levelId`.

### 4.2 Starting a level
1. `GameplayScreen` reads `levelId`. A route-scoped `GameplayBloc` is created, and `LevelRepository` (via `RepositoryProvider`) loads and validates the `LevelDefinition`.
2. `HookItGameController.create(level)` builds `HookItGame(level, eventSink)`. Settings and cosmetics reach the game as a `GamePresentation` (03-low-level-design.md §4.1). A `FlameMultiBlocProvider` around the visual layer is planned but not built.
3. `GameWidget` mounts. `onLoad` → `LevelFactory.build(level, world)` adds the components.
4. The tick clock starts at 0 and the `CommandLog` is empty.

### 4.3 During play
- The gesture goes to `InputRouter`, which turns it into a `GameCommand` stamped with the **next tick** and queues it.
- Each fixed tick: apply the queued commands for that tick → step physics → run the rules (hook travel, hazard checks, win evaluation) → emit `GameEvent`s.
- `GameplayBloc` subscribes to the controller's event stream; HUD widgets rebuild with `BlocBuilder`/`BlocSelector`.

### 4.4 Level end
- `WinEvaluator` emits `LevelWon(moves, gearsCollected)`.
- `GameplayBloc` computes stars and calls `ProgressCubit.recordResult` (keeping the best result) and `WalletCubit.earn`.
- The router pushes `/play/:levelId/complete` with a `LevelResult`.

## 5. Cross-cutting concerns

| Concern | Approach |
|---|---|
| State management | flutter_bloc for the app layer; flame_bloc for visual-only game components; the simulation owns gameplay state (ADR-0014) |
| Models | `freezed` + `json_serializable` |
| Navigation | `go_router` |
| Errors | Level load errors show a fallback screen and are logged; physics never throws during play |
| Config | `--dart-define` flags: `DEBUG_TOOLS`, `ADS_ENABLED`, `ANALYTICS_ENABLED` |
| Localization | `flutter_localizations` + ARB from day one (English first) |
| Accessibility | Larger hit areas, colour-blind-safe target colours, reduce-motion option |

## 6. Third-party packages (planned)

| Package | Purpose |
|---|---|
| `flame` | Game engine |
| `flame_forge2d` | Physics |
| `flame_audio` | SFX/music |
| `flutter_bloc`, `bloc` | App state |
| `flame_bloc` | Bloc access inside Flame (visual components) |
| `flame_rive` or `flame_spine` | Character animation (decided in the M1 art spike) |
| `bloc_test`, `mocktail` | Bloc testing |
| `go_router` | Navigation |
| `freezed`, `json_serializable` | Models |
| `shared_preferences` | Local persistence |
| `google_mobile_ads` | Ads (milestone M8) |
| `in_app_purchase` | Remove ads / cosmetics (post-MVP if desired) |
| `firebase_analytics`, `firebase_crashlytics` | Telemetry (optional, M8) |

Pin exact versions in `pubspec.yaml`. Upgrading Forge2D needs replay tests to pass first (see 10-testing-strategy.md).

## 7. Performance budget

| Item | Budget |
|---|---|
| Frame time | ≤ 16.6 ms on a mid-range device (e.g. Snapdragon 6-series) |
| Physics step | ≤ 3 ms per tick, 60 dynamic bodies |
| Level load | ≤ 300 ms |
| Reset | ≤ 200 ms (rebuild the world from the definition, no asset reload) |
| Download size | ≤ 120 MB base AAB; extra worlds as Play Asset Delivery packs (ADR-0015) |
| Memory | ≤ 350 MB (one world's atlases resident at a time) |
| Texture memory | ≤ 150 MB; unload the previous world's atlases when switching |
