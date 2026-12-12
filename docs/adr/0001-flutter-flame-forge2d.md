# ADR-0001: Use Flutter + Flame + Forge2D

- **Status:** Accepted
- **Date:** 2026-12-12
- **Deciders:** Dipu

## Context
The game is a 2D physics puzzle game for Android first, then iOS. The developer already ships Flutter apps and a Flutter/Flame game, so the menus, shop and settings can reuse that Flutter experience. The physics needs rigid bodies, joints (rope, revolute, pulley), sensors and raycasts.

## Decision
- **Flutter** for the app shell and UI.
- **Flame** as the game engine (component tree, camera, input, effects, audio).
- **Forge2D** (a Dart port of Box2D, used through `flame_forge2d`) for physics.
- Pin exact versions. Upgrades go through replay tests (ADR-0007).

## Consequences
- ✅ One language and toolchain; menus are fast to build in Flutter; one codebase for Android and iOS.
- ✅ Box2D semantics are well documented, and solutions to most physics problems are already known.
- ⚠️ Forge2D follows an older Box2D API. Some joint features (min/max distance, gravityScale) may differ, so each one is checked in the M1 spike.
- ⚠️ Flame/Forge2D APIs change between versions. Pin them and isolate any version-specific code.

## Alternatives considered
| Option | Why not |
|---|---|
| Unity / Godot | Stronger tooling, but a second stack to learn; the developer's Flutter UI experience wouldn't carry over |
| Hand-written physics | Ropes, joints and stacking are hard to get stable |
| Flame without Forge2D (custom physics + collisions) | Not enough for joints and stacking |
