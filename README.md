# Hook It

> Grab. Swing. Release. Solve.

A 2D physics puzzle game for Android (iOS later), built with Flutter + Flame + Forge2D, with flutter_bloc / flame_bloc for state and a 3D-rendered (2.5D) visual style.
The player is a cute character on a **fixed launcher**. They aim and fire a grappling hook to grab objects, re-anchor them so they swing, reel them in, and release them at the right moment so physics delivers them to the target.

"Hook It" is a working title. Check that the name is free on Google Play before using it in the package ID or the store listing.

## Documentation map

| # | Document | Purpose |
|---|----------|---------|
| 01 | [Game Design Document](docs/01-game-design.md) | Vision, core loop, mechanics, worlds, progression |
| 02 | [High-Level Design](docs/02-high-level-design.md) | System architecture, layers, module boundaries |
| 03 | [Low-Level Design](docs/03-low-level-design.md) | Classes, state machines, algorithms, sequence flows |
| 04 | [Physics Specification](docs/04-physics-spec.md) | Units, timestep, collision filtering, tuning constants |
| 05 | [Level Format Specification](docs/05-level-format-spec.md) | Versioned JSON schema for levels and solutions |
| 06 | [Controls & UX](docs/06-controls-and-ux.md) | Input model, gestures, HUD, screens, feedback |
| 07 | [Level Design Guide](docs/07-level-design-guide.md) | How to design, tune and validate levels |
| 08 | [Art & Audio Direction](docs/08-art-and-audio.md) | Visual style, asset specs, sound list |
| 09 | [Economy & Monetization](docs/09-economy-and-monetization.md) | Coins, stars, shop, ads, IAP |
| 10 | [Testing Strategy](docs/10-testing-strategy.md) | Unit, replay, widget, device and performance testing |
| 11 | [Roadmap](docs/11-roadmap.md) | MVP milestones, post-launch plan, risks |
| 12 | [Analytics & Telemetry](docs/12-analytics.md) | Event list, funnels, balancing metrics |
| 13 | [Release & Store Checklist](docs/13-release-checklist.md) | Play Store prep and launch checklist |
| 14 | [Art Production Pipeline](docs/14-art-pipeline.md) | Blender → sprite pipeline, animation lists, budgets |
| 15 | [Project Setup](docs/15-project-setup.md) | **Start here:** adapting the Flutter template, dependencies, folders, entry point |
| 16 | [Coding Standards](docs/16-coding-standards.md) | Layer rules, Bloc and Flame conventions, naming |
| — | [CONTRIBUTING.md](CONTRIBUTING.md) · [CHANGELOG.md](CHANGELOG.md) | Branches, commits, PR checklist |
| — | [levels/briefs](levels/briefs/README.md) · [tool](tool/README.md) · [art](art/README.md) · [assets/CREDITS.md](assets/CREDITS.md) | Working-folder guides |
| — | [ADR index](docs/adr/README.md) | Architecture Decision Records |
| — | [Glossary](docs/glossary.md) | Shared vocabulary |
| — | [AGENTS.md](AGENTS.md) | Rules for AI coding agents (Claude Code etc.) working in this repo |

## MVP at a glance

| Feature | Target |
|---|---|
| Orientation | Portrait |
| Graphics | 3D-rendered look on 2D physics (Blender → sprites, layered lighting, rich animation) — ADR-0015 |
| Levels | 60 at launch (3 worlds × 20); 200+ planned — ADR-0016 |
| Worlds | Workshop, Forest, Factory |
| Hook types | Normal only |
| Core objects | Rubber ball, iron ball, wooden box, balloon, boom barrel |
| Input | One finger + one reel button |
| Engine | Flutter + Flame + Forge2D |
| State | flutter_bloc + flame_bloc |
| Persistence | Local only |

## Quick start

First follow [docs/15-project-setup.md](docs/15-project-setup.md) to adapt your Flutter template. Then:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run                       # app
flutter test                      # unit + replay tests
flutter run --dart-define=DEBUG_TOOLS=true   # enables level editor and physics overlay
```
