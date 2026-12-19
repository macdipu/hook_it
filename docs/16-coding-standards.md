# 16 — Coding Standards

## 1. General Dart
- Dart 3: `sealed` classes for commands, events and states; `switch` expressions with exhaustive matching.
- Prefer `final`; immutable value objects (freezed or `@immutable` + `Equatable`).
- No `dynamic` outside JSON parsing. `strict-casts` is on.
- No `print`. Use the `Log` helper (debug only) or `AnalyticsService` for production signals.
- Public APIs in `lib/simulation` and `lib/levels` have doc comments.

## 2. Layer rules (enforced by `tool/check_imports.dart`)

| Folder | May import | Must not import |
|---|---|---|
| `lib/simulation/` | `dart:*`, `vector_math`, `meta`, `lib/core/constants` | Flutter, Flame, Forge2D, Bloc |
| `lib/levels/` | simulation, core, freezed/json | Flame components, Bloc |
| `lib/game/` | Flame, Forge2D, simulation, levels, core; `flame_bloc` and `lib/app_state/` cubits **only** in visual components | features, go_router, data |
| `lib/features/` | Bloc, go_router, data, `game/` public API (controller, `GamePresentation`) | Forge2D bodies directly |
| `lib/data/` | core, platform plugins | features, game |

`lib/game/` → `lib/data/` is not checked by the tool yet; keep it by review. When the game needs something the app stores (settings, cosmetics), define a game-side value type in `lib/game/` and map to it in `lib/features/`. Example: `GamePresentation` and `GameLoadout` (`lib/game/render/`) mirror `Settings` and `CosmeticLoadout`; `lib/features/gameplay/models/game_presentation_mapping.dart` builds them (03-low-level-design.md §4.1).

## 3. Bloc conventions
- One feature = `bloc/` (`x_bloc.dart`, `x_event.dart`, `x_state.dart`, or a single `x_cubit.dart`) + `view/` + `widgets/`.
- Events are past-tense or user-intent names: `ReelPressed`, `GameEventReceived`, `PurchaseRequested`.
- States are a single freezed class with a `status` enum (avoid many state subclasses unless the UI truly differs).
- No `BuildContext` in blocs. Blocs depend on repositories/services passed in the constructor.
- Use `BlocSelector` for HUD fields that change often.
- Handle concurrency with `bloc_concurrency` transformers where needed (e.g. `droppable()` for purchases).
- Every bloc/cubit has `bloc_test` coverage for each event.

## 4. Flame conventions
- One component per file in `lib/game/components/<group>/`.
- Components get their spec (e.g. `PayloadDef`) in the constructor; no global lookups.
- Sprites come from the game's loaded `HookItAtlas` (`HasCommonAtlas`, 14-art-pipeline.md §5), never `Sprite.load` per frame.
- Physics bodies are created in `createBody()` (Forge2D `BodyComponent`); `userData` is an `EntityRef`.
- **No gameplay logic in `update(dt)`** for physics-affecting components. Use `preStep(tick)` / `postStep(tick)` hooks called by `LevelWorld`.
- Visual-only animations (sprite anims, particles, squash) can use `update(dt)`.
- Remove components with `removeFromParent()`; destroy bodies outside contact callbacks.

## 5. Naming
| Thing | Style | Example |
|---|---|---|
| Files | snake_case | `rope_state_machine.dart` |
| Classes | PascalCase | `RopeStateMachine` |
| Constants | `k` prefix, lowerCamel | `kHookSpeed` |
| Level ids | `w<world>_<nnn>` | `w2_014` |
| Entity ids in JSON | short prefixes | `p1`, `a2`, `lever1` |
| Assets | see 14-art-pipeline.md §7 | `w1_payload_rubberball_albedo.png` |

## 6. Testing rules
- Test files mirror `lib/` paths and end in `_test.dart`. The one exception is `test/replay/`, which replays every level solution.
- Simulation logic: unit tests, no Flame needed.
- Gameplay outcomes: replay tests, not position snapshots.
- Widgets: pump with mocked blocs (`MockBloc` from `bloc_test`).

## 7. Performance rules
- No allocations in per-tick hot paths. Reuse `Vector2` temps and avoid `List` creation in `preStep`/`postStep`.
- One atlas per world; avoid loading individual images at runtime.
- Particle presets respect the device tier caps (14-art-pipeline.md §6).

## 8. Commits & PRs
See [CONTRIBUTING.md](../CONTRIBUTING.md).
