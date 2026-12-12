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
| accepts | string[] | Payload ids or `tag:<tag>` |
| angle | deg | Optional |

### 3.5 `solids[]`
| type | Fields |
|---|---|
| `box` | position, size, angle |
| `circle` | position, radius |
| `poly` | points (convex, ≤ 8 vertices, clockwise) |
| `chain` | points (open polyline, for ground and terrain) |

`material`: `wood` \| `metal` \| `stone` \| `rubber` \| `ice` — this sets friction, restitution and the impact sound.

### 3.6 `mechanisms[]`
| kind | Key fields | Behaviour |
|---|---|---|
| `lever` | handleLength, restAngle, triggerAngle, links | Revolute joint with limits; fires links when it passes triggerAngle |
| `gate` | size, openOffset, speed, startsOpen | Kinematic slider; responds to `open` / `close` / `toggle` |
| `platform` | size, path, speed, mode(`loop`\|`pingpong`\|`triggered`) | Kinematic mover |
| `pulley` | platformA, platformB, ratio | Pulley joint between two dynamic platforms |
| `seesaw` | size, pivot | Revolute joint on a plank |
| `spring` | position, angle, power | Impulse pad |
| `button` | position, size, links, massThreshold | Pressure plate (sensor) |
| `conveyor` | size, speed | Sets the tangent speed of contacts (World 3) |

`links[]`: `{ "targetId": "...", "action": "open"|"close"|"toggle"|"start"|"stop" }`.

### 3.7 `hazards[]`
| kind | Fields | Cuts rope? |
|---|---|---|
| `spikes` | position, size, angle | ❌ |
| `saw` | position, radius, movement | ✅ |
| `fire` | position, size | ❌ (destroys flammables) |
| `electric` | from, to, period?, onTicks? | ✅ |

### 3.8 `zones[]`
| kind | Fields |
|---|---|
| `water` | position, size, drag |
| `wind` | position, size, direction(deg), strength |
| `lowGravity` | position, size, gravityScale (post-MVP) |

### 3.9 `gears[]`
`id`, `position`. A gear is collected when any payload overlaps it.

### 3.10 `movement` (shared by anchors, hazards and platforms)
```json
{ "path": [[2,5],[8,5]], "period": 4.0, "mode": "pingpong", "phase": 0.0 }
```
Position at time `t = tick / 60` is calculated directly from these fields, so no state is kept between ticks.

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
    { "id": "aim",     "text": "tut.drag_to_aim",  "highlight": "p1",  "until": "aimStarted" },
    { "id": "fire",    "text": "tut.lift_to_fire", "until": "ropeAttached" },
    { "id": "release", "text": "tut.tap_release",  "until": "ropeReleased", "showWhen": { "payloadNear": ["t1", 4.0] } }
  ]
}
```
Text values are localisation keys.

## 4. Validation rules

| Code | Rule | Severity |
|---|---|---|
| L001 | `schemaVersion` supported | error |
| L002 | All ids are unique | error |
| L003 | Deliveries reference existing payloads and targets | error |
| L004 | Entity inside world bounds | error |
| L005 | Launcher not overlapping a solid | error |
| L006 | Polygon is convex and has ≤ 8 vertices | error |
| L007 | `stars.maxMoves` ≥ 1 | error |
| L008 | Links reference existing mechanisms | error |
| L009 | A solution file exists | error in CI, warning locally |
| L010 | Replaying the solution gives `Won` within `maxMoves` | error in CI |
| L011 | Object smaller than 0.1 m | warning |
| L012 | More than 60 dynamic bodies | warning |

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
