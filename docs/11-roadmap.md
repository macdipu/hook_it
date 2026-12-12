# 11 — Roadmap

Solo developer, about **14–16 weeks to launch** with 60 levels and 3D-rendered art. Every milestone ends with something you can play. Art (A-track) runs alongside code (C-track).

## Launch milestones

| # | Weeks | Code track | Art track | Exit criteria |
|---|---|---|---|---|
| M0 | 0.5 | Repo, folder structure, CI, pinned `flame`/`flame_forge2d`/`flame_bloc`, bloc scaffolding | Master Blender scene | CI green; docs committed |
| M1 | 1–2 | Fixed-step world, physics sandbox, **ADR-0008 resolved** | Render/pack scripts; 5 payloads (layered); **character animation spike (Rive vs sprites)** | Sandbox with real 3D-look payloads rotating correctly |
| M2 | 3 | Hook & rope: aim, fire, tether, retarget, reel, release; rope renderer | Launcher, hook, rope textures; Hookie model | Core loop feels good with real art |
| M3 | 4 | Level pipeline (parser/validator/factory/manifest), win, stars, reset, command log, headless replay | Workshop kit v1 | 5 playable levels; replay CI green |
| M4 | 5–6 | Mechanisms, hazards, zones, barrel; **level editor with prefabs and variants** | Mechanisms + hazards; VFX flipbooks | Editor exports JSON; all elements in sandbox |
| M5 | 7–8 | App shell with Blocs: Home, World Map, Level Select, Gameplay HUD, Level Complete, Settings; persistence; device tiers | UI kit, World Map, Hookie clips integrated | Full flow from launch to level complete |
| M6 | 9–12 | Content tools: fuzz, solver (nightly); tutorials | Forest + Factory kits and backgrounds | **60 levels** with briefs + solutions; replays green; fuzz ≥ 80% |
| M7 | 13 | Juice pass (hit-stop, shake, squash), audio, haptics, hints, shop, cosmetics | Cosmetic skins, store art | Playtest with 8–10 external testers |
| M8 | 14 | Ads + consent, analytics, Crashlytics, performance pass on low tier | Store screenshots, trailer | Low tier holds 60 fps (or a steady 30 fps fallback) |
| M9 | 15 | Closed testing, fixes, release checklist (13) | Polish fixes | Production rollout started |
| — | 16 | Buffer | | |

## Post-launch

| Update | Content |
|---|---|
| 1.1 (+6 wks) | World 4 Ice (25 levels) + Elastic hook, Daily Challenge, IAP (Remove Ads, Starter Pack) |
| 1.2 (+6 wks) | World 5 Sky City (25) + Double hook, Limited Moves mode, normal-mapped lighting (if within budget) |
| 1.3 (+6 wks) | World 6 Space (25) + Magnetic hook, Time Attack, cloud save |
| 1.4–1.5 | Worlds 7–8 (Volcano, Deep Sea) → 200 levels; seasonal events |
| Later | iOS, community level sharing (with moderation) |

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Art workload (3D look) overruns | **High** | High | Buy a stylised prop pack; script the render pipeline; placeholder renders until M7 |
| Rope physics feels bad | Medium | High | M1 spike; physics rope separate from visual rope |
| 60 levels take too long | High | High | Prefabs, variants (≤ 25%), solver, 4–6 levels/day target from M6 |
| Asset size too big | Medium | Medium | Device tiers; Play Asset Delivery; atlas budgets enforced in CI |
| Low-end performance | Medium | Medium | Low tier; particle caps; profile from M5 |
| Determinism differs across devices | Low–Med | Medium | Outcome-based replay checks; generous solution windows |
| Name conflict on Play Store | Medium | Low | Check before M8 |

## Definition of Done (for any feature)

- Code follows AGENTS.md; `flutter analyze` clean.
- Unit / bloc tests for logic; all replay tests pass.
- Art follows 14-art-pipeline.md §8.
- Docs updated; ADR for architectural choices.
