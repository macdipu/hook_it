# 12 — Analytics & Telemetry

Behind an `AnalyticsService` interface (Firebase Analytics implementation; `NoopAnalyticsService` in debug and tests). Analytics only start after the consent rules allow it.

## 1. Events

| Event | Parameters | Purpose |
|---|---|---|
| `level_start` | level_id, attempt_no, is_replay | Funnel |
| `level_reset` | level_id, attempt_no, ticks_elapsed, moves, reason(`manual`\|`auto_fail`) | Difficulty |
| `level_fail` | level_id, reason(`destroyed`\|`out_of_bounds`), hazard_kind? | Hazard tuning |
| `level_complete` | level_id, stars, moves, gears, attempts, seconds_total | Balancing |
| `hint_used` | level_id, hint_index, source(`free`\|`ad`\|`coins`) | Find stuck points |
| `rope_action` (sampled 10%) | level_id, action(`fire`\|`retarget`\|`release`\|`reel`), result | Mechanic usage |
| `world_unlocked` | world_id, total_stars | Progression |
| `shop_purchase` | item_id, price, coins_after | Economy |
| `ad_shown` | format, placement, result | Ad tuning |
| `physics_nan` | level_id, tick | Stability |
| `session_start` / `session_end` | session_length_s | Retention |

## 2. Key metrics

| Metric | Target |
|---|---|
| D1 / D7 retention | ≥ 35% / ≥ 12% |
| Level 1 → Level 10 completion | ≥ 60% of installs that start level 1 |
| Per-level drop-off | < 8% (flag levels above this) |
| Median attempts per level | Within 07-level-design-guide.md pacing targets |
| Hints per level | Spikes show unclear levels |
| Crash-free sessions | ≥ 99.5% |

## 3. Balancing dashboard (per level)

Plays, completion rate, median time, median attempts, hint rate, ★★★ rate, top fail reason. Rework a level when: completion rate < 85%, OR median attempts > 2× target, OR hint rate > 30%.

## 4. Privacy

- No personal data. No precise location.
- Play Console Data Safety form must match the events above.
- Users who decline consent: analytics disabled, non-personalised ads only.
