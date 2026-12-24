# 05 — Level Format Specification

**Current schema version:** `1`

Levels are UTF-8 JSON files in `assets/levels/<worldId>/<levelId>.json`. All positions and sizes are in **metres** (see 04-physics-spec.md §1). Angles are in **degrees** in the files, for readability, and are converted to radians when parsed.

## 1. Manifest — `assets/levels/manifest.json`

```json
{
  "schemaVersion": 1,
  "worlds": [
    {
      "id": "w1",
      "name": "Workshop",
      "theme": "workshop",
      "unlockStars": 0,
      "levels": ["w1_001", "w1_002", "w1_003", "w1_004", "w1_005",
                 "w1_006", "w1_007", "w1_008", "w1_009", "w1_010"]
    },
    { "id": "w2", "name": "Forest",  "theme": "forest",  "unlockStars": 20, "levels": ["w2_001"] },
    { "id": "w3", "name": "Factory", "theme": "factory", "unlockStars": 45, "levels": ["w3_001"] }
  ]
}
```

## 2. Level file — full example

```json
{
  "schemaVersion": 1,
  "id": "w1_007",
  "worldId": "w1",
  "index": 7,
  "name": "Gatekeeper",
  "world": { "width": 10, "height": 17.78, "gravity": [0, 10] },

  "launcher": { "position": [1.5, 15.5], "minAngle": -170, "maxAngle": -10 },

  "payloads": [
    { "id": "p1", "kind": "rubberBall", "position": [2.5, 12.0], "tags": ["main"] }
  ],

  "anchors": [
    { "id": "a1", "position": [5.0, 4.0] }
  ],

  "targets": [
    { "id": "t1", "kind": "basket", "position": [8.2, 14.6], "size": [1.4, 1.0], "accepts": ["p1"] }
  ],

  "solids": [
    { "id": "floor", "type": "box",  "position": [5, 17.5], "size": [10, 0.6], "angle": 0, "material": "wood" },
    { "id": "ledge", "type": "poly", "points": [[6.5, 10], [10, 10], [10, 10.4], [6.5, 10.4]], "material": "metal" }
  ],

  "mechanisms": [
    {
      "id": "lever1", "kind": "lever",
      "position": [3.0, 6.0], "handleLength": 1.2,
      "restAngle": -30, "triggerAngle": 30,
      "links": [{ "targetId": "gate1", "action": "open" }]
    },
    {
      "id": "gate1", "kind": "gate",
      "position": [7.2, 13.5], "size": [0.3, 2.5],
      "openOffset": [0, -2.6], "speed": 3.0, "startsOpen": false
    }
  ],

  "hazards": [
    { "id": "h1", "kind": "spikes", "position": [5.0, 17.0], "size": [3.0, 0.4], "angle": 0 }
  ],

  "zones": [],

  "gears": [
    { "id": "g1", "position": [5.0, 8.0] },
    { "id": "g2", "position": [6.8, 11.5] }
  ],

  "deliveries": [
    { "payloadId": "p1", "targetId": "t1" }
  ],

  "stars": { "maxMoves": 3 },

  "tutorial": null
}
```

## 3. Entity reference

### 3.1 `launcher`
| Field | Type | Required | Notes |
|---|---|---|---|
| position | [x,y] | ✅ | Pivot point |
| minAngle / maxAngle | deg | ❌ | Aim clamp; default −180..0 (upper half) |
| hookType | string | ❌ | `normal` (MVP) |

The launcher has no `id` in the file; the game always calls it `launcher` (`LevelEntities.launcherId`, the rope end in `EntityRef(launcher, 'launcher')`). Avoid that id for other entities (L002 does not check it). It may sit **high and aim down**: angles are clockwise from +x with y down, so positive angles point below the horizontal. W1 uses a crane launcher near the top left, for example `"position": [1.6, 2.0], "minAngle": -10, "maxAngle": 120`.

### 3.2 `payloads[]`
| Field | Type | Required | Notes |
|---|---|---|---|
| id | string | ✅ | Unique within the level |
| kind | enum | ✅ | `rubberBall`, `ironBall`, `woodBox`, `balloon`, `boomBarrel`, `iceBlock` |
| position | [x,y] | ✅ | Centre |
| angle | deg | ❌ | Default 0 |
| tags | string[] | ❌ | For deliveries by tag |
| required | bool | ❌ | Default `true`; losing a required payload fails the level |
| initialVelocity | [vx,vy] | ❌ | m/s |

### 3.3 `anchors[]`
`id`, `position`, optional `movement` (see §3.10).

### 3.4 `targets[]`
| Field | Type | Notes |
|---|---|---|
| kind | `basket` \| `pad` \| `pipe` | Visual and sensor shape |
| position, size | m | Sensor rectangle (centre + size) |
| accepts | string[] | Payload ids or `tag:<tag>`; an empty list accepts every payload |
| angle | deg | Optional |

A payload is in the target when the target accepts it and its **centre of mass** is inside the rectangle.

**Accepts markers (visual only):** the game draws one marker per distinct `accepts` entry, in list order, in a row centred `kTargetMarkerGap` (0.12 m) above the target's top edge: a payload id draws its kind's glyph, `tag:<t>` a chip with the tag's first letter (upper case), and an id the level does not define a grey "?". Repeats (two payloads of one kind, a repeated tag) are drawn once. An empty `accepts` draws no markers. Sizes and colours: `lib/core/constants/ui_constants.dart`; code: `lib/game/components/targets/target_markers.dart`, `target_marker_painter.dart`.

### 3.5 `solids[]`
| type | Fields |
|---|---|
| `box` | position, size, angle |
| `circle` | position, radius |
| `poly` | points (convex, ≤ 8 vertices, clockwise) |
| `chain` | points (open polyline, for ground and terrain; every segment is a two-sided solid) |

`material`: `wood` \| `metal` \| `stone` \| `rubber` \| `ice` — this sets friction, restitution and the impact sound.

### 3.6 `mechanisms[]`
| kind | Key fields | Behaviour |
|---|---|---|
| `lever` | position (pivot), handleLength, restAngle, triggerAngle, links | Revolute joint limited to rest..trigger. The arm's body origin is the handle tip, so the rope pulls there; a weak motor holds it until pulled. Fires its links **once**, within 0.05 rad of (or past) `triggerAngle` |
| `gate` | size, openOffset, speed, startsOpen | Kinematic slider; responds to `open` / `close` / `toggle` |
| `platform` | size, movement (§3.10), triggered (default `false`) | Kinematic mover. A `triggered` platform waits for `start`; `stop` pauses, `toggle` flips |
| `pulley` | platformA, platformB (each `{position, size}`, position = centre at the start), ratio (default 1), travel (m, default 2.0) | Two platforms that only move vertically: B moves −`ratio` × A, A at most `travel` either way. The heavier side (B's weight × `ratio`) sinks at up to 1.5 m/s; unloaded or balanced it stays. Passes through solids; the hook treats it as a solid (World 3, ADR-0021) |
| `seesaw` | position, size, pivot | Plank on a revolute joint at the world point `pivot` |
| `spring` | position, power, angle (default 0) | Impulse pad |
| `button` | position, size, links, massThreshold | Pressure plate (sensor). Pressed while the payload mass on it ≥ `massThreshold`; **release fires the opposite actions** (`open` ↔ `close`, `start` ↔ `stop`, `toggle` again) |
| `conveyor` | position, size, speed (m/s, positive = toward +x), running (default `true`) | Carries what rests on it. `start` / `stop` / `toggle` links switch it (World 3) |
| `cog` | position (centre), radius (m, to the tooth tips), speed (deg/s, positive = clockwise), teeth (default 8, 3–24), running (default `true`) | Turning toothed wheel that pushes payloads; harmless. `start` / `stop` / `toggle` links switch it; it carries on from the angle where it stopped. The hook treats it as a solid (World 3) |
| `fallingPlatform` | position (centre), size `[w, h]`, angle (default 0), fallDelay (s, default 1.0) | Static until a payload first touches it, then turns dynamic `round(fallDelay × 60)` ticks later and falls through the level (payloads only); leaving the world is not a fail. The hook treats it as a solid (World 2) |
| `branch` | position (root), length, angle (rest direction), stiffness (Hz, default 2.0), damping (ratio, default 0.5), breakForce (N, optional; absent = never breaks) | Springy limb hinged at its root. Its tip is hookable **as an anchor** (rope state `anchored`; same id as the branch): retarget a held payload to it to swing from it, and the load bends the limb. Snaps when the hinge force exceeds `breakForce`: the limb falls and a rope hanging from it is cut (World 2, ADR-0020) |

`links[]`: `{ "targetId": "...", "action": "open"|"close"|"toggle"|"start"|"stop" }`. Behaviour details: 04-physics-spec.md §8.1 (World 2: §8.2, World 3: §8.3).

### 3.7 `hazards[]`
| kind | Fields | Cuts rope? |
|---|---|---|
| `spikes` | position, size, angle | ❌ |
| `saw` | position, radius, movement? | ✅ (destroys payloads too) |
| `fire` | position, size | ❌ (destroys flammables, ignites barrels) |
| `electric` | from, to, period? (s), onTicks? | ✅ while live: always without `period`; otherwise the first `onTicks` ticks of every period (default half the period) |

### 3.8 `zones[]`
| kind | Fields |
|---|---|
| `water` | position, size, drag (default 2) |
| `wind` | position, size, direction(deg), strength |
| `lowGravity` | position, size, gravityScale (multiplies the payload's gravity scale while its centre is inside) |

### 3.9 `gears[]`
`id`, `position`. A gear is collected when any payload overlaps it.

### 3.10 `movement` (shared by anchors, hazards and platforms)
```json
{ "path": [[2,5],[8,5]], "period": 4.0, "mode": "pingpong", "phase": 0.0 }
```
Position at time `t = tick / 60` is calculated directly from these fields, so no state is kept between ticks. The mover travels at **constant speed** along the polyline. `period` (s) is one full cycle: `pingpong` (default) goes first → last → first; `loop` goes through every point and back to the first along a closing segment. `phase` is a **fraction of the period** (`0.5` starts half a cycle in). There is no `once` mode.

### 3.11 `deliveries[]`
Every entry must be satisfied at the same moment for a win. `payloadId` may be replaced with `"tag": "fruit"` to accept any payload with that tag.

### 3.12 `stars`
| Field | Notes |
|---|---|
| maxMoves | Number of fire commands allowed for ★★★ |

The gears star is implicit: collect all `gears[]`.

### 3.13 `tutorial` (optional)
```json
{
  "steps": [
    { "id": "aim",     "text": "tutAimBox",  "highlight": "p1",  "until": "aimStarted" },
    { "id": "fire",    "text": "tutLetGo", "until": "ropeAttached" },
    { "id": "release", "text": "tutDrop",  "until": "ropeReleased", "showWhen": { "payloadAbove": ["t1", 0.8] } }
  ]
}
```
Text values are localisation keys, listed in `coachText` (`lib/features/gameplay/widgets/coach_bubble.dart`). Steps run in order; a player who is ahead skips the steps in between. The tutorial is shown by `Coach` (`lib/game/coach/`) and never changes the simulation.

- `until`: `aimStarted`, `ropeAttached`, `reelStarted`, `ropeAnchored` or `ropeReleased`.
- `highlight`: the payload, anchor, target or mechanism to point at.
- `showWhen.hold: <tick>`: the clock waits before that tick until the player fires, and only a shot that hits `highlight` is accepted. Time spent waiting does not exist for the simulation, so solutions stay valid.
- `showWhen.payloadAbove: [targetId, metres]`: show once a payload hangs nearly still within that distance left or right of the target's middle.

## 4. Validation rules

| Code | Rule | Severity |
|---|---|---|
| L000 | The file can be read, is JSON and matches the schema (types, unknown keys, required fields), and a level's `id` matches the id it was loaded as. Reported by the parser and loaders, not `LevelValidator` | error |
| L001 | `schemaVersion` supported (after migration) | error |
| L002 | All ids are unique across payloads, anchors, targets, solids, mechanisms, hazards, zones and gears | error |
| L003 | Every delivery names an existing target and exactly one of an existing payload or a tag that at least one payload carries; the target accepts that payload (by id or `tag:`); every `accepts` entry names an existing payload or a carried tag | error |
| L004 | Every entity **reference point** is inside `[0, width] × [0, height]` (edges count as inside): centres (a branch's is its root), poly and chain points, electric `from`/`to`, pulley platforms, seesaw pivots and movement path points. Extents are not checked, so a floor may overhang the edge | error |
| L005 | The launcher is not inside or on the edge of a box (rotated), circle or poly solid. Chains are open lines and are skipped | error |
| L006 | Poly solids have 3–8 vertices, are strictly convex and simple, and are **clockwise on screen** (y down): a positive shoelace sum `Σ (xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ)` | error |
| L007 | `stars.maxMoves` ≥ 1 | error |
| L008 | Lever and button links reference existing mechanisms | error |
| L009 | A solution file exists | error with `--require-solutions` (CI), warning otherwise |
| L010 | The solution wins within `maxMoves` | error |
| L011 | Body dimension smaller than 0.1 m (payload specs, box and target sizes, circle and saw diameters, mechanism sizes, lever handles, branch lengths, cog diameters and tooth widths) | warning |
| L012 | More than 60 dynamic bodies (payloads, levers, seesaws, falling platforms, branches, 3 per pulley) | warning |
| L013 | Mechanism fields in range: falling platform `size` > 0 and `fallDelay` ≥ 0; branch `length` > 0, `stiffness` > 0, `damping` ≥ 0, `breakForce` > 0 when present; pulley platform sizes, `ratio` and `travel` > 0; cog `radius` > 0 and 3–24 `teeth` | error |
| L014 | Cog tooth tips faster than 6 m/s (`speed` in rad/s × `radius`) | warning |

L009 and L010 need solution files and the simulation, so `LevelValidator` gets them as `extraChecks`. They are enforced in two places:

- `dart run tool/validate_levels.dart [--require-solutions]` checks L009 and the **static** part of L010: the solution parses, names the level, expects `won`, and uses at most `stars.maxMoves`.
- `flutter test test/replay` replays every manifest level's solution headless (`test/replay/all_levels_test.dart`) and checks the expected result, `expect.maxTick`, `expect.moves` and `stars.maxMoves`. Plain `dart run` cannot load Flame and native Box2D, so the replay lives in the test suite.

CI runs both, the tool with `--require-solutions`.

## 5. Schema evolution

- Bump `schemaVersion` for breaking changes.
- `LevelParser` contains `migrate_v{n}_to_v{n+1}` functions that are applied in order.
- New optional fields with defaults don't need a version bump.

## 6. Solution file — `assets/solutions/<worldId>/<levelId>.solution.json`

```json
{
  "schemaVersion": 1,
  "levelId": "w1_007",
  "recordedWith": "0.3.0+12",
  "expect": { "result": "won", "maxTick": 900, "moves": 3 },
  "commands": [
    { "t": 30,  "type": "fire",      "angle": -1.134 },
    { "t": 110, "type": "reelStart" },
    { "t": 150, "type": "reelStop" },
    { "t": 170, "type": "fire",      "angle": -0.785 },
    { "t": 260, "type": "release" }
  ]
}
```

Angles in solution files are in **radians**, quantised to 0.001. They're recorded by the game, not written by hand.

| Field | Notes |
|---|---|
| schemaVersion | `1` (`kSolutionSchemaVersion`); any other value is rejected |
| levelId | Must match the level |
| recordedWith | App version that recorded it |
| expect.result | `won`, or `failed` for **negative tests** (a solution that must lose a required payload). Shipped level solutions must expect `won` (`tool/validate_levels.dart` rejects `failed` as L010) |
| expect.maxTick | The result must be reached by this tick; the replay stops here |
| expect.moves | Moves the solution uses; must be ≤ `stars.maxMoves` |
| commands[] | `{ "t": int ≥ 0, "type": "fire" \| "release" \| "reelStart" \| "reelStop", "angle": rad }`; `angle` only for `fire`. Ticks must not decrease |

`Solution` in `lib/simulation/command_log.dart` reads and writes the whole file; `CommandLog` reads and writes only the `commands` array (03-low-level-design.md §1.3). Hand-edited angles are re-quantised on load, so `-1.134` replays exactly like the recorded value. Commands the rope rules ignore (for example a fire while the hook is still flying) change nothing and are not counted as moves.
