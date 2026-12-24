# Task board — Hook It

Status words: TODO, READY (dependencies met, claimable), IN PROGRESS (agent, machine, date), BLOCKED (reason), REVIEW (branch), DONE (date).
How agents claim, branch and hand off: **AGENTS.md → "Working in parallel"**. Milestones: docs/11-roadmap.md.

## Dependency graph

```
DONE: M0 setup · M1 LevelWorld + sandbox + rope spike (ADR-0017)

            ┌──────────────┐
            │ C0 Contracts │  (one agent, serial, small; gates everything below)
            └──────┬───────┘
   ┌───────────┬───┴───────┬────────────┬─────────────┐
   ▼           ▼           ▼            ▼             ▼
 A Sim core  B Levels   C Hook/rope   E App shell   G Art pipeline (independent, can start now)
   │           │           │            │
   │           ▼           │            │
   │       D Factory +     │            │
   │       components      │            │
   └─────┬─────┴───────────┘            │
         ▼                              │
   F Game integration + replay CI ◄─────┘ (E's GameplayBloc wires to F's controller)
```

Parallel lanes after C0: **A, B, C, E, G** at once; **D** after B's models; **F** last (integrator).

## Shared files (single owner, everyone else asks)

| Path | Owner | Others |
|---|---|---|
| `pubspec.yaml`, `pubspec.lock` | Integrator (F) | Add the package you need under **Requests** below; don't edit |
| `lib/app/router.dart`, `lib/main.dart` | E | — |
| `lib/core/constants/*.dart` | Any WP may **add** constants in its own block; **changing a value** needs a replay run and the integrator |
| `docs/`, ADRs, `AGENTS.md`/`CLAUDE.md` | Integrator | Propose changes under **Requests**; new ADR text may ship in the WP branch |
| Contract files from C0 (listed there) | Frozen after C0 | Change only via **Requests** + integrator |
| `progress/TASKS.md` | Everyone, **own WP section + Requests only**, tiny commits on `main` |

---

## C0: Contracts (types and interfaces only)
**DONE (2026-12-12)** · merged `d6ba4b9` · contract files below are now frozen
Goal: freeze the types every lane codes against, with stub implementations that compile. No behaviour.
Owns:
- `lib/simulation/`: `entity_ref.dart` (EntityId, EntityKind, EntityRef), `commands.dart` (sealed GameCommand: Aim/Fire/Release/ReelStart/ReelStop, `quantiseAngle`), `game_events.dart` (sealed GameEvent per docs/03 §4.1, FailReason), `rope_state.dart` (RopePhase, RopeState, RopeEffect, RopeTransition, HitInfo/HitKind, CutReason), `win_status.dart` (WinStatus sealed, DeliveryRequirement), `contact_log.dart` (ContactEvent value types + ContactLog API)
- `lib/levels/model/` freezed `LevelDefinition` + all entity defs + `LevelManifest` (docs/05 §1–3), generated files committed
- `lib/levels/level_repository.dart` (interface), `lib/data/repositories/{progress,settings}_repository.dart` (interfaces), `lib/data/models/` freezed `LevelResult`, `PlayerProgress`, `Settings`
- `lib/game/hook_it_game_controller.dart`: public API of the bridge (docs/03 §4.1) as an abstract class
- `pubspec.yaml`: nothing new expected (freezed/json already in)
Frozen contract files: `lib/simulation/{entity_ref,commands,rope_state,win_status,game_events,contact_log}.dart`, `lib/levels/model/**`, `lib/levels/level_repository.dart`, `lib/data/models/**`, `lib/data/repositories/{progress,settings}_repository.dart`, `lib/game/hook_it_game_controller.dart`, `build.yaml`.
Notes: angles in `lib/levels/model` are **degrees** as in the file (the factory converts); `ContactHit` carries approach speed (Box2D v3 has no impulse in hit events); `RopeRules`/`WinRules` are the interfaces A implements.

## A: Simulation core (pure Dart)
**DONE (2026-12-12)** · merged `8f8acb1` · 132 simulation tests, >95 % line coverage
Owns: `lib/simulation/{rope_state_machine,win_evaluator,command_log,command_queue}.dart`, `test/simulation/**`
- [ ] `RopeStateMachine`: every row of docs/03 §1.4 table; pure transitions returning `RopeTransition`
- [ ] `WinEvaluator`: settle ticks/speed, all deliveries at once, reset on leave, out-of-bounds and destroyed → Failed
- [ ] `CommandLog` (+ solution JSON, docs/05 §6) and `CommandQueue` (drain by tick, always `tick + 1`)
- [ ] docs/10 §3 unit checklist items for these; coverage ≥ 85 %
Done when: check green; no Flutter/Flame/Forge2D imports (`tool/check_imports.dart`).

## B: Level pipeline
**DONE (2026-12-12)** · merged `b31a6ba` · 64 level tests; validate_levels in CI
Owns: `lib/levels/{level_parser,level_validator,asset_level_repository}.dart`, `tool/validate_levels.dart`, `assets/levels/manifest.json`, `assets/levels/sandbox.json`, `test/levels/**`
- [ ] Parser with `schemaVersion` migration hook; degrees → radians
- [ ] Validator L001–L008, L011, L012 (L009/L010 come with F); one failing fixture per rule
- [ ] Asset repository: manifest first, lazy level files
- [ ] `tool/validate_levels.dart` (CLI, exit code) and enable it in `.github/workflows/ci.yml`
Requests: add `assets/levels/` paths to `pubspec.yaml` (integrator).

## C: Hook and rope runtime
**DONE (2026-12-12)** · merged `1d44e64` · RopeController, HookSweep (shared with AimPreview), RopeRenderer, RopeEffectRunner, launcher, anchors, InputRouter; sandbox playable with stand-in `DebugRopeRules`
Owns: `lib/game/components/{hook,launcher,anchors}/**`, `lib/game/input/**`, `test/game/components/{hook,launcher,anchors}/**`, `test/game/input/**`
- [ ] `RopeController` on `ropeJointDef`/`setRopeMaxLength` (ADR-0017): attach, reel (mass limit), detach, rope-cut raycast
- [ ] `HookProjectile` sweep raycast, anchor/payload assist radii (ADR-0013); aim preview uses the same function
- [ ] `RopeRenderer` Verlet (visual only, may use frame dt) replacing the sandbox's `_RopeLine`
- [ ] `LauncherComponent`, `AnchorComponent`, `InputRouter` (drag aim, lift fire, tap release, cancel radius)
- [ ] Add hook + launcher to the sandbox to tune feel (sandbox file: coordinate with D)
Done when: check green; `test/spikes/adr_0008_rope_test.dart` deleted (its cases live in RopeController tests).

## D: Level factory and world components
**DONE (2026-12-12)** · merged · `lib/game/{level_factory,level_entities,world_rules,prebuilt_body,level_geometry}.dart` (factory lives in lib/game: check_imports bans Forge2D in lib/levels); sandbox loads sandbox.json
Owns: `lib/levels/level_factory.dart`, `lib/game/components/{payloads,targets,hazards,mechanisms,collectibles,solids,zones}/**`, `lib/game/debug/**`, matching tests
- [ ] `LevelFactory.build(def, world)` in level-file order; collision filters per docs/04 §4; `userData = EntityRef`
- [ ] Targets (sensor), gears, spikes/saw/fire, lever + gate (links), water/wind zones, boom barrel (post-step blast)
- [ ] Sandbox loads `assets/levels/sandbox.json` (from B) instead of hard-coded entities; constant sliders
- [ ] Movers are functions of tick (docs/04 §3)

## E: App shell and state
**DONE (2026-12-12)** · merged · prefs repos, services, cubits, GameplayBloc, screens/routes/HUD, l10n; `AssetLevelRepository` wired in `main.dart`; controller factory still a placeholder (F)
Owns: `lib/app/**`, `lib/main.dart`, `lib/app_state/**`, `lib/features/**`, `lib/data/repositories/prefs_*`, `lib/data/services/**`, `test/app/**`, `test/app_state/**`, `test/features/**`, `test/data/**`
- [ ] Prefs repositories (one JSON blob each, `schemaVersion`, corrupt-backup, ADR-0010)
- [ ] Cubits: App, Settings, Progress, Wallet, Cosmetics (ADR-0014) with bloc_test
- [ ] Screens + routes: Home, World Map, Level Select, Settings, Level Complete sheet (docs/03 §4.2, docs/06)
- [ ] `GameplayBloc` + HUD against the C0 controller interface, tested with a mocktail fake controller
- [ ] ARB localisation setup (docs/02 §5)
Requests: `flutter_localizations`, `intl`, `bloc_concurrency` (integrator).

## F: Game integration and replay (integrator lane)
**DONE (2026-12-12)** · merged · M3 exit: real game + controller in main.dart, replay harness, 5 W1 levels with solutions (fuzz 100 %), L009/L010, CI replay step
Owns: `lib/game/hook_it_game.dart`, `lib/game/simulation_rules.dart` (TickRules impl), concrete `HookItGameController`, `lib/game/replay/**`, `test/replay/**`, `tool/fuzz_solution.dart`, `assets/solutions/**`, shared files above
- [ ] `HookItGame` + `SimulationRules` (commands → rope SM → effects; postStep: ContactLog → hazards → gears → barrels → targets → win)
- [ ] Reset by rebuilding from the definition; destroy native world on teardown
- [ ] Headless replay harness (`stepOneTick`), `test/replay/all_levels_test.dart`, validator L009/L010
- [ ] 5 playable W1 levels with briefs + solutions (M3 exit); fuzz tool ≥ 80 %
- [ ] Merge and re-verify each lane; keep docs and ADR index current

## G: Art pipeline (independent)
**DONE (2026-12-12)** · merged · scripted master scene, render/pack/validate (Blender Python), 6 payload atlases × 3 tiers, Hookie spike → keep hybrid plan
Owns: `art/**`, `tool/art/**`
- [ ] Master Blender scene per docs/14 §2 (Git LFS is set up)
- [ ] `render_sprites.py`, `pack_atlases.py`, `validate_assets.py` (headless)
- [ ] 5 layered payload renders; Rive vs sprite-sheet spike for Hookie (docs/14 §4)

---
## H: Art in the game
**DONE (2026-12-12)** · merged · atlas loader + tier by pixel density, payload sprites (rotation frames, shadow ray, hardLight shading), red aim line over held payload
Owns: `lib/game/render/**`, render code in `lib/game/components/payloads/**`, `lib/game/components/hook/aim_preview.dart` (colour only), matching tests
- [ ] Atlas loader (`hook_it_atlas/1`), tier by device pixel ratio
- [ ] Payload sprites: rotation frames, shadow, shading (hardLight) layers; placeholder shapes as fallback
- [ ] Aim line red when the shot would hit the held payload

## DOC: Docs pass
**DONE (2026-12-12)** · merged · docs 02–14, ADR-0017 findings, tool/README
Owns: `docs/**`, `tool/README.md`
- [ ] Every unticked docs request below, plus the reel-stops-on-retarget rule

---
## I: World 1 levels 6–10
**DONE (2026-12-12)** · merged · w1_006–010 (fuzz 85–94 %), briefs, manifest
Owns: `assets/levels/w1/w1_006..010.json`, `assets/solutions/w1/w1_006..010.solution.json`, `assets/levels/manifest.json` (w1 list), `levels/briefs/w1_006..010.md` + status board
- [ ] 5 levels per docs/07 W1 plan, validated, solutions recorded, fuzz 80–95 % (harder than 1–5)

## J: Game wiring and economy
**DONE (2026-12-12)** · merged `2de1601` · paid hints (first free, then 100 coins or ad), GamePresentation (tier, reduce motion, left-handed, loadout), atlas preload, quality → tier
Owns: `lib/features/**`, `lib/app/**`, `lib/app_state/**`, `lib/main.dart`, `lib/game/game_controller.dart`, `lib/game/hook_it_game.dart` (atlas/cosmetic/settings hooks), `lib/game/render/**` (tier override), matching tests
- [x] Paid hints via `spendCoins` (first hint per level free)
- [x] Cosmetics + settings reach the game
- [x] Preload the atlas on the level screen; tests await `atlasLoaded`
- [x] Graphics quality override → art tier

---
## K: Play-test fixes
**DONE (2026-12-12)** · merged · cancelled drag no longer fires (one fire per aiming drag); sandbox launcher at (1.2, 9.4) reaches p1–p5, a1–a3, lever handle
Owns: `lib/game/input/**`, `lib/game/simulation_rules.dart`, `lib/game/hook_it_game.dart`, `lib/features/gameplay/**`, `assets/levels/sandbox.json`, matching tests
- [ ] Emulator run: first drag in w1_001 (after a Hint tap) counted 2 moves; not reproduced after Reset — find cause, regression test
- [ ] Sandbox: launcher can reach payloads/anchors (shelf blocks every shot today)

---
## L: Physics fixes (lever, heavy reel, gates)
**DONE (2026-12-19)** · merged · lever reel floor, heavy payload drag via capped motor, MECHANISM blocks hook; w1_009 re-recorded (fuzz 94 %)
Owns: `lib/game/components/hook/**`, `lib/game/components/mechanisms/**`, `lib/game/simulation_rules.dart`, `lib/game/world_rules.dart`, `lib/core/constants/collision_categories.dart`, gameplay constants (values may change), `assets/solutions/**`, `assets/levels/w1/**` (only if a level must change), matching tests
- [ ] Lever holds under a reeling rope
- [ ] Heavy payloads drag only (taut rope)
- [ ] Hook hits closed gates / platforms

## DOC2: Docs for J and K
**DONE (2026-12-12)** · merged · docs 03/06/07/08/09/10/14/15/16
Owns: `docs/**` (not docs/04)
- [ ] J and K requests

---
## M: UX gaps
**DONE (2026-12-19)** · merged · Graphics quality radio rows in Settings; targets draw accepts markers (kind glyphs, tag letter chips)
Owns: `lib/features/settings/**`, `lib/game/components/targets/**` (visuals only), `lib/l10n/**`, matching tests
- [ ] Settings: Graphics quality control
- [ ] Targets show what they accept (payload kind / tag icon)

## N: Scene art (launcher, anchors, gears, targets, solids)
**DONE (2026-12-19)** · merged · launcher (rotating turret), anchor, gear, target (basket/pad/pipe) and solid tile art; tiled 9-slice solids; targets drawn by integrator
Owns: `art/**`, `tool/art/**`, `assets/images/**`, `lib/game/render/**` (additions), rendering in `lib/game/components/{launcher,anchors,collectibles,solids}/**`, matching tests
- [ ] Blender models + renders + atlas for launcher, anchor, gear, target kinds, solid materials
- [ ] Draw them in game with placeholder fallback

---
## DOC3: Docs for L, M, N
**DONE (2026-12-19)** · merged · docs/02, 03, 05, 06, 08, 14, 15, 16 match L–P as built
Owns: `docs/**` except `docs/04` and `docs/adr/**`
- [ ] docs/05, 06, 08, 14 for M and N as built

## O: Reel orbit fix
**DONE (2026-12-19)** · merged · reeled-in payload braked across the rope at kMinRopeLength; no solutions re-recorded
Owns: `lib/simulation/**`, `lib/game/components/hook/**`, `lib/game/simulation_rules.dart`, `lib/core/constants/gameplay_constants.dart`, `assets/solutions/**`, `levels/briefs/**`, `docs/04`, `docs/adr/0017*`, matching tests
- [ ] Reeling to min length does not orbit the payload round the launcher

## P: Art extras (feedback animation)
**DONE (2026-12-19)** · merged · recoil + steam puff, anchor glow, gear pop, chain strip art; reduced motion respected
Owns: `art/**`, `tool/art/**`, `assets/images/**`, `lib/game/render/**`, `lib/game/fx/**` (new), rendering in `lib/game/components/{launcher,anchors,collectibles,solids}/**`, ADD-only `render_constants.dart`, matching tests
- [ ] Launcher recoil + steam puff, anchor glow pulse, gear magnet pop, chain solid art

---
## Q: w1_010 redesign
**DONE (2026-12-20)** · merged · own workbench layout, 3 moves, fuzz 191/200 (95.5 %)
Owns: `assets/levels/w1/w1_010.json`, `assets/solutions/w1_010*`, `levels/briefs/w1_010.md`, matching tests
- [ ] Boss level with its own layout (not w1_006 top half), fuzz ≥ 85 %

---
## R: Visual events (fire / attach) + anchor spin
**DONE (2026-12-20)** · merged · VisualEventBus (ADR-0018), launcher/anchor fx on events, anchor spin
Owns: `lib/game/components/hook/**` (event emission only), `lib/game/simulation_rules.dart` (events only), new `lib/game/events/**`, `lib/game/fx/{fx_probe,launcher_recoil,anchor_glow}.dart`, rendering in `lib/game/components/{launcher,anchors}/**`, matching tests
- [ ] Read-only visual event stream (fired, hooked, retargeted, released, missed, gear collected); fx use it instead of polling
- [ ] Anchor spin on attach

## T: FX sprites (steam puff, sparkles)
**DONE (2026-12-20)** · merged · steam puff 6-frame clip + sparkle frames in common atlas, code fallback
Owns: `art/**`, `tool/art/**`, `assets/images/**`, `lib/game/fx/{steam_puff_effect,gear_pop_effect}.dart`, ADD-only `lib/game/render/**` and `render_constants.dart`, matching tests
- [ ] Rendered steam-puff and sparkle frames; effects draw them with the code-drawn fallback

## U: Tooling (args/path, CI asset validation)
**DONE (2026-12-20)** · merged · args/path CLIs, assets.yml CI (numpy only; not yet run on GitHub)
Owns: `tool/*.dart`, `pubspec.yaml` dev_dependencies only, `.github/workflows/**`, `tool/art/validate_assets.py` (CI path only), `scripts/**`, matching tests
- [ ] `args` + `path` dev deps; tool CLIs use them
- [ ] CI runs asset validation without Blender on art changes

---
## V: Restitution mixing
**DONE (2026-12-20)** · merged with W · rubber ball 0.45 under max mixing; forge2d exposes no restitution callback
Owns: `lib/game/**` restitution/material setup, `lib/core/constants/{gameplay,material}*`, `docs/04`, `docs/adr/**`, matching tests
- [ ] Rubber bounces only where intended; no solution re-recorded without user approval

---
## W: w1_007 redesign for new restitution
**DONE (2026-12-20)** · merged · wall → trampoline rubber route required, 1 move, fuzz 188/200 (94 %), gear 174/200
Owns: `assets/levels/w1/w1_007.json`, `assets/solutions/w1/w1_007.solution.json`, `levels/briefs/w1_007.md`, docs/07 w1_007 row
- [ ] Bounce off rubber needed again, gear on that path, fuzz ≥ 85 %

---
## X: Graphics tier from RAM
**DONE (2026-12-20)** · merged · device_info_plus 13.3.0; Auto tier capped: < 3072 MB low, < 5120 MB standard; override wins
Owns: `pubspec.yaml` dependencies (one device-info plugin), `lib/game/render/**` tier selection, `lib/features/gameplay/models/game_presentation_mapping.dart`, new `lib/data/services/device_memory*`, matching tests, docs/14 §5
- [ ] Auto tier uses device RAM as well as screen density; Settings override wins

## Y: Rive spike (desk + prototype)
**DONE (2026-12-20)** · merged · ADR-0019: Hookie as rendered sprite clips, no Rive (native lib ~22.5 MB universal APK, rig outside scripted pipeline)
Owns: new `docs/adr/0019*` + index, `docs/14` §4, `spikes/rive/**` (outside lib)
- [ ] Decide Rive vs sprite sheets for Hookie with evidence

## Z: W1 difficulty analysis
**DONE (2026-12-20)** · merged · tool/difficulty_report.dart; W1 tolerance table in docs/07 §9
Owns: `tool/difficulty_report.dart` (new), `test/replay/difficulty_*` (new), `levels/briefs/w1_00[1-6].md` notes, `docs/07` §9 analysis lines
- [ ] Measure timing/angle tolerance per W1 level; recommend tuning (no level changes)

---
## AA: Back stack after level complete
**DONE (2026-12-21)** · merged · routes nested under Home; Levels opens the world level select; system back in gameplay → level select
Owns: `lib/app/router.dart`, `lib/app/routes.dart`, navigation calls in `lib/features/**/view/**`, matching tests
- [ ] Level complete → Levels keeps Home in the back stack; back never exits the app from an inner screen

## AB: Mechanism and zone art
**DONE (2026-12-21)** · merged · lever, gate, platform, button, seesaw, spring, spikes, saw, electric, fire, water, wind; conveyor, pulley and low-gravity zone skipped (World 3)
Owns: `art/**`, `tool/art/**`, `assets/images/**`, ADD-only `lib/game/render/**` and `render_constants.dart`, rendering in `lib/game/components/{mechanisms,zones,hazards}/**`, matching tests
- [ ] Lever, gate, platform, button, seesaw, spring art; water and wind zone visuals; hazard art if missing

## AC: Lighter metal solid tile
**DONE (2026-12-21)** · merged · metal tile L* 28.5 → 52 (stone 49); new `MAT_steel_plate`

## AD: Tune w1_005, w1_006, w1_007 (re-records approved by the user, 2026-12-21)
**DONE (2026-12-23)** · merged · w1_005 release 75 t, ±12 t 88 %, fuzz 198; w1_006 lever 0.160 rad, ±12 t 98 %, fuzz 200; w1_007 reel start 29 t, ±12 t 86 %, fuzz 195
Owns: each branch only its own level JSON, solution, brief and docs/07 rows
- [ ] Windows fit the slot (docs/07 §5 tolerance table); fuzz ≥ 90 %; replay + validate green

## AE: Tune w1_009, w1_010 (re-records approved by the user, 2026-12-21)
**DONE (2026-12-21)** · merged · w1_009 release window 41 t, iron 0.140 rad, fuzz 200/200; w1_010 release 350→344, ±3 t 100 %, fuzz 193/200 (recorded run skips the gear)
Owns: `assets/levels/w1/w1_0{09,10}.json`, `assets/solutions/w1/w1_0{09,10}.solution.json`, `levels/briefs/w1_0{09,10}.md`, docs/07 W1 rows for these levels
- [ ] w1_009 harder (release window 40–60 t, iron shot ~0.15 rad); w1_010 recorded pair moved off the window edges

## World 2 (Forest), phase 1 (2026-12-23)
Goal: W2 cycle A, `w2_001`–`w2_010`, unlock 20★ (manifest). New mechanics per docs/01 §7/§10: **wind, water** (exist), **branches** and **falling platforms** (new). Integrator added `assets/{levels,solutions}/w2/` and `assets/images/w2_forest/{high,standard,low}/` to pubspec.

**Contract (frozen for phase 1; AG implements it, AF/AH/AI code against it):**
- `fallingPlatform` mechanism: `id`, `kind`, `position` (centre, m), `size` [w, h] (m), `angle` (deg, default 0), `fallDelay` (s, default 1.0): a static platform that turns dynamic `fallDelay` after a payload first touches it (counted in ticks), then falls under gravity and leaves the level. Deterministic. The hook ray treats it as a solid.
- `branch` mechanism: `id`, `kind`, `position` (root, m), `length` (m), `angle` (deg, rest direction), `stiffness` (Hz, default 2.0), `damping` (ratio, default 0.5), optional `breakForce` (N; absent = never breaks): a springy hookable limb hinged at its root. A payload or the rope can hang from its tip and bend it; it snaps (joint removed, limb falls) when the joint force exceeds `breakForce`. The rope attaches to its tip like an anchor (rope state Mechanism or Anchored: AG decides and documents it in the ADR).

## AF: W2 design + levels w2_001–w2_005 (existing mechanics)
**DONE (2026-12-23)** · merged · plan in docs/07 §10; w2_001–005 fuzz 200,200,200,200,191; art notes (sluice gate, lily pads, brambles, creel) open
Owns: `levels/briefs/w2_*.md`, `assets/levels/w2/w2_00{1..5}.json`, `assets/solutions/w2/w2_00{1..5}.solution.json`, `assets/levels/manifest.json` (w2 list), docs/07 new W2 section
- [ ] W2 10-level plan (slots, teaching order) + briefs for all 10; levels 1–5 built with wind, water and swing; solutions, fuzz ≥ 90 %, difficulty report

## AG: Falling platform + branch mechanisms
**DONE (2026-12-23)** · merged · ADR-0020: branch tip = anchor; L013; kCategoryBranch 0x0400
Owns: new files under `lib/game/components/mechanisms/`, parser/model/validator additions in `lib/levels/**`, `lib/core/constants/` (new section), mechanism wiring in `lib/game/level_factory.dart` and rules as needed, docs/04 + docs/05 sections, new ADR + index, sandbox additions, tests
- [ ] Contract above implemented, deterministic, replays unchanged; placeholder rendering

## AH: Forest art kit
**DONE (2026-12-23)** · merged · w2_forest atlas (7 frames), theme background, wood→log / stone→earth in forest; integrator hooked FallingPlatformArt/BranchArt into the components and preloads the world atlas in GameplayScreen
Owns: `art/**`, `tool/art/**`, `assets/images/w2_forest/**`, ADD-only `lib/game/render/**` + `render_constants.dart` (new section), per-theme background hook, docs/08 + docs/14 W2 lines, tests
- [ ] Forest background (sky, treetops), forest solid materials, falling-platform + branch art per the contract, theme picked from the world of the level

## AI: Levels w2_006–w2_010 (new mechanics)
**DONE (2026-12-23)** · merged · fuzz 200,200,196,200,200; w2_006/007 100 % at ±12 t (looser than plan: playtest); 009/010 rely on breakForce 85 (sensitive to physics changes)
Owns: `levels/briefs/w2_0{06..10}.md`, `assets/levels/w2/w2_0{06..10}.json`, their solutions, docs/07 W2 rows for these levels (manifest entries are added by the integrator)
- [ ] Falling platforms and branches taught in slots 6–9, mini-boss 10; fuzz ≥ 180/200; difficulty report

## Cycle B: W1 and W2 levels 11–20 (2026-12-24)
Goal: each launch world reaches 20 levels (docs/01 §10): cycle B `x_011`–`x_020`, ending in the **world boss**. No new engine code: build from what exists (W1 adds pressure-plate `button`, `seesaw`, `spring`, moving anchors (`movement`), `saw`, `boomBarrel`, `iceBlock`; W2 reuses wind, water, falling platform, branch). If an existing element misbehaves, log it under **Requests** and design around it. Cycle B starts at the difficulty of its world's slot 8 and climbs; every level still passes the fuzz gate (≥ 180/200) and every recorded command sits in the middle of its window.

**Lane rules (all four):** worktree + branch `wp/<id>-<slug>`. Each lane may add **only its own ids** to `assets/levels/manifest.json` (the integrator resolves that one-line conflict). Docs/07 rows and the difficulty table go into `progress/notes/<id>.md` (the integrator merges them into docs/07 §9/§10); don't edit docs/07 or `levels/briefs/README.md`. Run `bash scripts/check.sh`, `validate_levels.dart --require-solutions`, `fuzz_solution.dart` and `difficulty_report.dart` for your levels.

**Target bands (`tool/difficulty_report.dart`, seed 1):**
| Slots | W1 tightest ticks / ±12 t | W2 tightest ticks / ±12 t |
|---|---|---|
| 11–14 | 22–30 / 60–80 % | 20–28 / 55–75 % |
| 15–17 | 18–24 / 50–70 % | 16–22 / 50–65 % |
| 18–19 | 15–20 / 45–60 % | 14–18 / 45–60 % |
| 20 boss | 13–17 / 40–60 % | 12–16 / 40–55 % |

## AJ: W1 levels w1_011–w1_015
**DONE (2026-12-24)** · merged · fuzz 198,200,200,200,186 · tightest 26/30/37/26/20 ticks; w1_013 easier than its band, w1_015 ±12 t 75 %: playtest; docs/07 §9
Owns: `levels/briefs/w1_01{1..5}.md`, `assets/levels/w1/w1_01{1..5}.json`, their solutions, `progress/notes/AJ.md`, own manifest ids
Slots: 11 Teach **moving anchor** (anchor `movement`: retarget timing) · 12 Teach **button** (a resting payload's weight holds a gate open) · 13 Practice **seesaw** (drop an iron ball on one end to throw a box) · 14 Practice **spring** pad (bounce a released payload up onto a ledge) · 15 Combine button + lever or swing, two payloads
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands (except w1_013 and w1_015 ±12 t, see notes); notes file

## AK: W1 levels w1_016–w1_020 (world boss)
**DONE (2026-12-24)** · merged · fuzz 189,190,188,182,193; out of band: w1_016 looser (±12 t 77 %), w1_018 looser (22 ticks, 65 %), w1_019 harder (±12 t 40 %), w1_020 harder (±12 t 30 %): playtest; docs/07 §9
Owns: `levels/briefs/w1_01{6..9}.md` + `w1_020.md`, `assets/levels/w1/w1_01{6..9}.json` + `w1_020.json`, their solutions, `progress/notes/AK.md`, own manifest ids
Slots: 16 Combine seesaw + moving anchor · 17 Challenge **saw** hazard (cuts the rope; a moving saw sets timing) · 18 Challenge **boom barrel** or ice block with a hazard · 19 Expert 3–4 moves, order matters · 20 **World boss "The Big Machine"**: multi-stage workshop machine using swing, lever, button, seesaw/spring and a hazard, 3–5 moves
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report (4 of 5 outside a band, see status); notes file

## AL: W2 levels w2_011–w2_015
**DONE (2026-12-24)** · merged · fuzz 186,200,199,194,200; all in band (w2_011 ±12 t at the low edge); docs/07 §10.7
Owns: `levels/briefs/w2_01{1..5}.md`, `assets/levels/w2/w2_01{1..5}.json`, their solutions, `progress/notes/AL.md`, own manifest ids
Slots: 11 Practice wind + branch (gusts bend the bough) · 12 Practice water + falling platform · 13 Combine balloon + branch · 14 Combine wind over water + two payloads by tag · 15 Challenge falling-platform staircase with thorns
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file

## AM: W2 levels w2_016–w2_020 (world boss)
**DONE (2026-12-24)** · merged · fuzz 200,200,199,200,200; all in band; docs/07 §10.8
Owns: `levels/briefs/w2_01{6..9}.md` + `w2_020.md`, `assets/levels/w2/w2_01{6..9}.json` + `w2_020.json`, their solutions, `progress/notes/AM.md`, own manifest ids
Slots: 16 Challenge branch `breakForce` + wind · 17 Challenge water + lever gate + falling platform · 18 Expert two branches, order matters · 19 Expert 3–4 moves, three payloads · 20 **World boss "Old Oak"**: one tree machine with all four W2 mechanics plus a W1 lever/gate, 4–5 moves
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file


## World 3 (Factory), phase 1 (2026-12-24)
Goal: W3 cycle A, `w3_001`–`w3_010`, unlock 45★ (manifest). Mechanics per docs/01 §7/§10: **conveyors** and **electric barriers** (exist), **pulleys** (stub today) and **cogs** (new; the docs/01 "rotating gear", named `cog` because `gears` are the collectibles). The docs/01 "moving wall" is the existing `platform` with `movement`. AN, AO and AP run in parallel; AQ starts when AN is merged.

**Contract (frozen for phase 1; AN implements it, AO/AP/AQ code against it):**
- `pulley`: existing fields (`platformA`, `platformB` as `{position, size}`, `ratio`, default 1) plus optional `travel` (m, default 2.0). Both platforms only move vertically, coupled every tick: B's displacement = −`ratio` × A's. A moves at most `travel` either way from its start. Unloaded or balanced it stays where it is; the heavier side (weight × lever arm by `ratio`) sinks. Payloads ride the platforms. Solid to the hook, not hookable.
- `conveyor`: existing fields plus optional `running` (default `true`) and working `start` / `stop` / `toggle` links. Positive `speed` carries payloads toward +x (corrected 2026-12-24: the pre-AN code carries them toward −x, so AN flips the sign). Apart from the sign, a belt that is never linked behaves exactly as before AN; AP records on the old sign and its speeds are negated after AN merges.
- `cog`: `id`, `kind`, `position` (centre, m), `radius` (m, to the tooth tips), `teeth` (default 8), `speed` (deg/s, positive = clockwise), `running` (default `true`), `start` / `stop` / `toggle` links. A kinematic toothed wheel that pushes payloads; its angle is a pure function of the running ticks. Solid to the hook, not hookable, harmless.

**Lane rules:** as in Cycle B (own worktree and branch; own manifest ids only; docs/07 rows in `progress/notes/<id>.md`; run the tools one at a time in a worktree). Level names must be unique across all worlds.

**Target bands (`tool/difficulty_report.dart`, seed 1); every level fuzzes ≥ 180/200:**
| Slots | Tightest ticks | ±12 t |
|---|---|---|
| 1–2 Teach | 24–34 | 65–85 % |
| 3–4 Practice | 20–30 | 60–80 % |
| 5 Combine | 18–26 | 55–70 % |
| 6–7 Introduce | 22–32 | 60–80 % |
| 8 Challenge | 16–24 | 50–65 % |
| 9 Expert | 15–20 | 45–60 % |
| 10 Mini-boss | 13–18 | 40–55 % |

## AN: Pulley, conveyor links, cog
**DONE (2026-12-24)** · merged · ADR-0021, docs/04 §8.3; L014 (cog tip speed); pulley platforms pass through solids
Owns: `lib/game/components/mechanisms/{pulley,conveyor,cog}_component.dart`, parser/model/validator additions in `lib/levels/**`, `lib/core/constants/` (new section), mechanism wiring in `lib/game/level_factory.dart` and world rules as needed, docs/03 + docs/04 + docs/05 sections, new ADR + index, sandbox additions, tests
- [x] Contract above implemented, deterministic, all existing replays unchanged; placeholder rendering

## AO: Factory art kit
**DONE (2026-12-24)** · merged · w3_factory atlas (17 frames), background; integrator hooked the art into conveyor, cog, pulley and barrier (cog teeth drawn from the collision shape)
Owns: `art/**`, `tool/art/**`, `assets/images/w3_factory/**`, ADD-only `lib/game/render/**` + `render_constants.dart` (new section), docs/08 + docs/14 W3 lines, tests
- [x] Factory background (brass, copper, steam), factory solid materials, pulley, conveyor, cog and electric-barrier art per the contract; art classes ready for the integrator to hook into the components

## AP: W3 plan + levels w3_001–w3_005 (existing mechanics)
**DONE (2026-12-24)** · merged · fuzz 200,200,200,200,196; all in band; docs/07 §11.1
Owns: `levels/briefs/w3_00{1..5}.md`, `assets/levels/w3/w3_00{1..5}.json`, their solutions, `progress/notes/AP.md`, own manifest ids
Slots: 1 Teach **conveyor** · 2 Teach **electric barrier** (cuts the rope, not the payload) · 3 Practice conveyor · 4 Practice pulsed barrier (`period`) · 5 Combine conveyor + barrier + lever/gate or moving wall. No `running` or conveyor links, pulley or cog
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file

## AQ: Levels w3_006–w3_010 (new mechanics)
**DONE (2026-12-24)** · merged · fuzz 200,199,189,190,185; all in band; docs/07 §11.2
Owns: `levels/briefs/w3_0{06..10}.md`, `assets/levels/w3/w3_0{06..10}.json`, their solutions, `progress/notes/AQ.md`, own manifest ids
Slots: 6 Introduce **pulley** · 7 Introduce **cog** · 8 Challenge linked conveyor + barrier · 9 Expert pulley + cog, 3–4 moves · 10 **Mini-boss** using all four W3 mechanics
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file

## World 3 (Factory), phase 2: cycle B (2026-12-24)
Goal: `w3_011`–`w3_020`, ending in the World 3 boss; this completes the 60 launch levels. No new engine code. Contract and lane rules as in phase 1. AQ's mini-boss may still be in progress, so the bands continue from the phase-1 table rather than from its result.

**Target bands (`tool/difficulty_report.dart`, seed 1); every level fuzzes ≥ 180/200:**
| Slots | Tightest ticks | ±12 t |
|---|---|---|
| 11–12 Practice | 20–28 | 55–75 % |
| 13–14 Combine | 18–26 | 55–70 % |
| 15–17 Challenge | 16–22 | 50–65 % |
| 18–19 Expert | 14–18 | 45–60 % |
| 20 Boss | 12–16 | 40–55 % |

## AR: Levels w3_011–w3_015
**DONE (2026-12-24)** · merged · fuzz 200,196,197,200,200; all in band; docs/07 §11.3
Owns: `levels/briefs/w3_01{1..5}.md`, `assets/levels/w3/w3_01{1..5}.json`, their solutions, `progress/notes/AR.md`, own manifest ids
Slots: 11 Practice pulley with `ratio` ≠ 1 · 12 Practice cog that a lever or button starts or stops · 13 Combine pulley + conveyor · 14 Combine cog + pulsed barrier · 15 Challenge two payloads by tag on linked belts
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file

## AS: Levels w3_016–w3_020 (world boss)
**DONE (2026-12-24)** · merged · fuzz 200,200,194,200,184 (boss 182 on seeds 2 and 3); all in band; docs/07 §11.4
Owns: `levels/briefs/w3_01{6..9}.md` + `w3_020.md`, `assets/levels/w3/w3_01{6..9}.json` + `w3_020.json`, their solutions, `progress/notes/AS.md`, own manifest ids
Slots: 16 Challenge pulley as a lift or counterweight past a hazard · 17 Challenge moving wall (`platform`) + barrier · 18 Expert chain reaction (barrel, seesaw or spring with a World 3 mechanism) · 19 Expert 3–4 moves, order matters · 20 **World boss**: one large factory machine with all four World 3 mechanics and a World 1 lever or button, 4–5 moves
- [x] Briefs, levels, solutions; fuzz ≥ 180/200; difficulty report in the bands; notes file

---

## AT: Real-time 3D (flame_3d), onboarding and game UI (requested by the user, 2026-12-24)
Status: DONE (merged 2026-12-24) · Owns: `lib/game3d/`, `lib/features/**`, `lib/app/theme.dart`, `lib/l10n/`, `tool/art/export_glb.py`, `assets/models/`, tutorial data in `w1_001`–`w1_004`, `pubspec.yaml` (flame_3d), ADR-0022
- [x] Real-time 3D scene under the 2D game, sprites as fallback (ADR-0022); `HookItGame` gained `scene3d` and `guided`
- [x] Blender exports: models, tiles, backdrops, key art, icons
- [x] Goal card and start gate, tutorial for W1 1–4, stuck nudge
- [x] Game-style theme, home, worlds, level select, HUD, pause, result, settings
- [ ] Check on a real low-end Android phone and on iOS (only tested on an Android 17 emulator)
- [x] One-time card for each new mechanic (docs/06 §5); sound and music (M7): done in WP AU

---

## AU: Sound, haptics, impact effects, shop, mechanic cards, level scaffolding (requested by the user, 2026-12-24)
Status: DONE (merged 2026-12-24) · Owns: `lib/core/feedback/`, `lib/core/cosmetics/`, `lib/game/feedback/`, `lib/features/shop/`, `lib/data/services/`, `tool/audio/`, `assets/audio/`, `tool/new_level.dart`, ADR-0023
- [x] 42 sound effects and 4 music loops, synthesised; volumes and haptics follow Settings
- [x] Shake, hit-stop, squash, dust, explosions, pops, splashes (off with reduce motion)
- [x] Shop with 24 items, worn in the game
- [x] One-time mechanic cards, read off the level
- [x] `tool/new_level.dart`, solution export in DEBUG_TOOLS builds, themes from the manifest
- [ ] Listen to the sounds and judge them; try haptics on a real phone; run on iOS

## AV: World 4 "Ice": theme, melting ice, elastic rope, levels (requested by the user, 2026-12-24)
Status: IN PROGRESS (Claude Code, macOS, 2026-12-24) · Branch `wp/av-world4` · Owns: `assets/levels/w4/`, `assets/solutions/w4/`, `levels/briefs/w4_*`, ice theme files (`lib/game/render/`, `tool/art/`, `tool/audio/`), rope elasticity and melting in `lib/game/`, `tool/solve_level.dart`, ADR-0024

---

## Requests (cross-lane changes for the integrator)
Format: `- [ ] <WP>: <what> — <why>`
- [x] B: add `assets/levels/`, `assets/levels/w1/`, `assets/solutions/w1/` to pubspec assets — level loading
- [x] B: docs/05 §4 — add L000 (file format/shape/id mismatch); spell out L003 extras (accepts refs, tag deliveries), L004 reference points only (edges inside), L006 winding = positive shoelace Σ(xᵢyᵢ₊₁−xᵢ₊₁yᵢ) in y-down
- [x] F: wire L009/L010 via `LevelValidator(extraChecks: …)` (codes `missingSolution`/`solutionFails` exist)
- [x] B: consider `args` + `path` dev deps so tool/validate_levels.dart can drop hand-rolled arg parsing
- [x] A: docs/03 §1.4 table — despawn on every hook hit; fire from anchored/mechanism → retargeting; fire/cut while retargeting; reel survives retarget, resets on release/cut
- [x] A: docs/03 §1.3/§1.5 — `CommandLog` (commands array) vs `Solution` (whole file); real `WinEvaluator(requirements, {requiredPayloads, payloadTags, settleTicks, settleSpeed})` signature
- [x] A: docs/05 §6 — `expect.result` may be `failed` (negative tests)
- [x] C: ADR-0017 note — ray queries need non-zero masks both ways (use `kCategoryQueryOnly` as mask for raycast-only shapes); rays hit sensors; destroying a body frees its joints (check `joint.isValid`); joint has no force limit, so heavy-payload "drag only" is soft — evaluate `maxMotorForce` reel
- [x] C: docs/03 §2.4 payload magnet measured from surface (±assist-radius side rays), tie order distance → solid → id; docs/06 press must move ≥ `kTapMaxMovePx` to fire
- [x] F: swap `DebugRopeRules` for A's `RopeStateMachine`; reuse `RopeEffectRunner`, `tickReel()` in preStep, `findCutter()` in postStep
- [x] E: add `flutter_localizations`, `intl`, `bloc_concurrency` — localisation, purchase droppable()
- [x] D: docs/04+05 — lever (arm origin = handle tip, hold motor, trigger tolerance), movement (constant speed, period = cycle, phase = fraction, no `once`), barrel trigger mass×approachSpeed, button release reverses links, target accepts + centre-in-rect, chain = 2-sided segments, electric onTicks default period/2, launcher id `launcher`, out-of-bounds destroys
- [ ] D: World 3 — real pulley (Box2D v3 has none) and conveyor start/stop (needs forge2d tangent-speed setter or shape rebuild); ice melts in fire (post-MVP)
- [x] F: compose `WorldRules` before rope rules; feed `lastReport` to `WinEvaluator`; `entities.bodyOf` for `RopeEffectRunner`; camera from level world size
- [x] E: contract — add `Future<PlayerProgress?> spendCoins(int amount, String reason)` to `ProgressRepository` (paid hints, docs/09 §4)
- [x] E/F: cosmetics + settings reach the game — captured in the factory closure (J; contract unchanged)
- [x] F: replace `placeholderGameControllerFactory` in `lib/main.dart`, delete `lib/app/placeholders/`
- [x] E: docs — no WorldMapBloc/LevelCompleteCubit (pure gating on ProgressState; route data); HUD reads bloc state, not `controller.hud`; hints free for now; interstitial policy/shop/language picker not wired
- [x] F: docs/03 §2.1/§4.1 real class names, reset = fresh world, async destroy, hint fallback; docs/05 §4 L010 replay in test/replay + `--require-solutions`; docs/10 §2 `replay()` API, fuzz under flutter test; docs/07 §3 fuzz jitters every command tick; launcher may sit high and aim down
- [x] Design: reeling stops on a successful retarget (anchor or new payload); a retarget miss keeps reeling. Decided 2026-12-12; replays unchanged
- [x] Design: aim line turns red when the shot would hit the held payload (rule kept: held payload blocks shots)
- [x] Design: payload held at min rope length blocks nearby shots (intended; red aim line; docs/06 §1, docs/07 §8) (hook hits held payload = miss; w1_005 uses it)
- [x] Design: W1 1–5 fuzz 100 % — likely easy; playtest
- [x] E/F: hints still free — charge via `spendCoins` (100) after first free hint (J)
- [x] G: pubspec — `assets/images/common/{high,standard,low}/`
- [x] G: docs/14 — tier layout `assets/images/<atlas>/<tier>/<atlas>.atlas.{png,json}`, `hook_it_atlas/1` JSON, shading layer = hardLight over albedo, rotation frames i·360/32° clockwise, 2 px padding + bleed, YAML-subset configs, `-- --config <name>` CLI
- [x] G: tool/README.md — add build_master_scene.py, build_models.py, build_all.sh; link tool/art/README.md
- [x] G: CI — run `validate_assets.py --skip-renders` on art changes (needs Blender in CI or a numpy-only path)
- [x] G: 1-day Rive part-rig spike with low-tier frame-time measurement (docs/14 §4)
- [x] J: docs/09 §4 "As built" — first hint per session (route, across resets) free, then 100 coins via `WalletCubit.spendCoins(…, 'hint')`; too few coins → dialog: rewarded ad (`extra_hint`) or cancel; no ad → message; analytics `source` free/coins/ad. No confirm before spending (HUD tooltip shows the price)
- [x] J: docs/14 §5 runtime — `Settings.graphicsQuality` overrides `ArtTier.select` (auto = density); `GameplayScreen` preloads the common atlas and hands it over with `HasCommonAtlas.useAtlas`; `loadAtlasOnce` is the sandbox fallback; a tier change mid-level applies from the next level
- [x] J: docs/03 §4 / docs/16 §2 — `GamePresentation` (lib/game/render) is the game-side view of settings + loadout (lib/game may not import lib/data); `AppScope.controllerFactory` is now a builder `(presentation) => factory`; changes go UI → `PresentationChanged` → `GameplayBloc` → `GamePresentationTarget.applyPresentation`
- [x] J: docs/06 §3 / docs/08 — reduce motion reaches the game but nothing in-game uses it yet (no shake/hit-stop/flash exists); new effects must check `game.presentation.reduceMotion`. Cosmetic loadout also reaches the game but no skin art exists yet
- [x] Runtime: game still draws placeholder shapes — load atlases (tier by device), payload sprites with rotation frames + shadow/shading layers
- [x] H: preload the common atlas on the level screen (features) so payloads don’t pop in; then let game/sandbox tests await `game.atlasLoaded`
- [x] H: tier from RAM + Settings → Graphics quality override (docs/14 §5)
- [x] Physics: lever joint limit fails under a reeling rope (arm overshoots, spins loose after ~25 ticks) — stop reel when the lever fires or cap reel on handles
- [x] Physics: `kMaxReelableMass` ineffective when taut (`max(L-0.067, dist-0.2)` = L-0.067) — heavy payloads lift
- [x] Physics: MECHANISM (gates/platforms) not in `kHookRayMask` — hook passes through a closed gate
- [x] UX: target `accepts` / payload tags not drawn — player cannot tell which bin takes which payload
- [x] Physics: restitution mixes by max — rubber bounces on everything, settles slowly
- [x] Physics: reeling to min length orbits the payload round the launcher
- [x] Levels: w1_010 reuses w1_006 top half
- [x] CI: checkout with `lfs: true` (atlas tests need real PNGs)
- [x] UX: Settings screen has no Graphics quality control (`SettingsCubit.setGraphicsQuality` exists)
- [x] Docs: update docs/07 §9 engine quirks after WP L merges
- [x] Docs: docs/06 §3 graphics quality setting; docs/08 (+ docs/05 §3.4) accepts markers, `ui_constants.dart`
- [x] N: target art must leave room for the accepts marker row above targets
- [x] Docs: docs/14 §1 `art/props/`, §3 tiled vs stretched 9-slice, §5 `LauncherArt`/`SpriteArt`/`SolidArt`/`TargetArt`/`NineSlice`/`SceneArtRendering`, atlas sizes; docs/08 target kinds basket/pad/pipe (not cup/zone)
- [x] Art: launcher recoil/steam, anchor glow pulse, gear magnet pop, chain solid art
- [x] Hook: explicit fire/attach events for visual code (P polls move count and rope state)
- [x] Art: rendered steam-puff/sparkle sprites; anchor spin on attach
- [x] Docs: docs/03 §2.2/§4 visual event channel (ADR-0018); docs/08 §6 fx triggers + anchor spin as built
- [ ] Gear pop could trigger from `GearPickedUp` (optional)
- [ ] forge2d upstream: expose `WorldDef.restitutionCallback` for a true material pair table
- [ ] Desktop RAM (Windows `systemMemoryInMegabytes`, macOS `memorySize`) could feed DeviceMemoryService
- [ ] Levels (needs approval to change levels + re-record): w1_007 widen 16-tick reel window; w1_006 easier lever/gate for Introduce; w1_009 move centre basket off launcher vertical; w1_005 shift basket; w1_010 centre the fire/release pair (docs/07 §9 recommendations)
- [ ] Design: human playtest of W1
- [ ] AG: C0 contract — add `CutReason.branchBroken` (rope_state.dart) if audio/analytics must tell a branch snap from a cut; today a snap uses `payloadDestroyed` (ADR-0020)
- [ ] AL: Physics — a balloon pressed under a solid slab keeps rolling sideways at ~0.2 m/s without damping out (w2_013 puts thorns under its slab to design around it); consider angular damping for balloons
- [x] Art: grey spikes had too little contrast on the factory background — tinted hot orange in the factory only (`kFactorySpikesFilter`); W1 and W2 unchanged
- [ ] Art: when a pulley's platforms are nearly in line (w3_019), `PulleyRig` shrinks both wheels to dots (radius = gap / 4); draw one full-size wheel instead
- [ ] Art: a closed lid hides the target's accepts marker under it (w3_019 `t2`); draw markers above mechanisms
- [ ] Design: human playtest of all 60 levels, first w1_013 (easy), w1_019, w1_020 (hard), w3_002 and w3_014 (hand release beats the barrier), w3_008 (two identical crates)

## History
- **M1 (DONE 2026-12-12):** `LevelWorld` fixed tick + `TickRules`; Box2D v3 rope spike → ADR-0017; payload specs; sandbox at `/debug/sandbox`.
- **M0 (DONE 2026-12-12):** template → Hook It (rename, deps pinned, app shell, constants, TickClock, stars, import check, CI, git + LFS). Open: master Blender scene → G.
