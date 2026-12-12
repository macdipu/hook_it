# ADR-0009: Riverpod + go_router app shell; game decoupled via a bridge

- **Status:** Superseded by [ADR-0014](0014-flutter-bloc-flame-bloc.md) (Bloc chosen instead of Riverpod; the bridge principle still applies)
- **Date:** 2026-12-12

## Context
The app has menus, a world map, a shop, settings and persistence around a Flame game. The developer's standard Flutter stack is Riverpod 3, go_router and freezed with a feature-first structure. Putting Riverpod inside Flame components makes the simulation harder to test and ties it to the widget tree.

## Decision
- The app layer uses **Riverpod 3** (code-gen), **go_router**, **freezed** and a feature-first folder structure.
- The Flame game has **no Riverpod dependency**. A `HookItGameController` bridge:
  - takes UI intents (reel, reset, pause, hint) → game commands
  - exposes a `Stream<GameEvent>` and a `ValueListenable<HudState>`
- A Riverpod provider owns the controller for the life of the gameplay route.
- HUD widgets are Flutter overlays on top of `GameWidget`, not Flame text components.

## Consequences
- ✅ The game and simulation can be tested without Flutter widgets or providers.
- ✅ UI uses the familiar stack and tooling (the flutter-skills conventions).
- ⚠️ A small amount of glue code in the bridge.

## Alternatives considered
| Option | Why not |
|---|---|
| `flame_riverpod` inside components | Couples simulation to DI; harder headless tests |
| Flame-only UI | Worse text, layout and accessibility than Flutter widgets |
| Bloc | Not the developer's standard stack |
