# Architecture Decision Records

ADRs record **why** a significant decision was made. They are immutable once Accepted. To change a decision, write a new ADR that supersedes the old one and update the old one's status.

| ADR | Title | Status |
|---|---|---|
| [0001](0001-flutter-flame-forge2d.md) | Use Flutter + Flame + Forge2D | Accepted |
| [0002](0002-object-delivery-fixed-launcher.md) | Object delivery with a fixed launcher | Accepted |
| [0003](0003-single-retargetable-rope.md) | Single retargetable rope model | Accepted |
| [0004](0004-fixed-timestep-determinism.md) | Fixed timestep and deterministic simulation | Accepted |
| [0005](0005-world-units-metres.md) | World units in metres, 9:16 fixed viewport | Accepted |
| [0006](0006-json-levels-debug-editor.md) | Data-driven JSON levels with a debug editor | Accepted |
| [0007](0007-command-log-replay.md) | Inputs as tick-stamped commands (replay, hints, tests) | Accepted |
| [0008](0008-rope-joint-visual-verlet.md) | Physics rope via RopeJoint; visual Verlet rope | Accepted; physics rope amended by 0017 |
| [0009](0009-app-shell-riverpod-gorouter.md) | Riverpod + go_router app shell; game decoupled via bridge | Superseded by 0014 |
| [0010](0010-local-persistence.md) | Local persistence via repository over SharedPreferences | Accepted |
| [0011](0011-star-criteria.md) | Star criteria: completion, gears, moves — no time | Accepted |
| [0012](0012-monetization-model.md) | Monetization: rewarded + capped interstitial, cosmetics only | Accepted |
| [0013](0013-hook-raycast-not-body.md) | Hook projectile resolved by raycast, not a physics body | Accepted |
| [0014](0014-flutter-bloc-flame-bloc.md) | flutter_bloc + flame_bloc for state management | Accepted |
| [0015](0015-3d-look-visual-pipeline.md) | 3D-rendered look on 2D physics (2.5D) | Accepted |
| [0016](0016-content-scale.md) | Content scale: 60 levels at launch, 200+ planned | Accepted |
| [0017](0017-box2d-v3-rope-distance-joint.md) | Native Box2D v3 backend; rope as a limited distance joint | Accepted |
| [0018](0018-visual-event-channel.md) | Read-only visual event channel from the tick to visual components | Accepted |
| [0019](0019-hookie-animation.md) | Hookie animation as rendered sprite clips, not a Rive rig | Accepted |
| [0020](0020-branch-anchor-and-break.md) | Branch tip is an anchor; branches and falling platforms change in postStep | Accepted |
| [0021](0021-pulley-rocker-conveyor-cog.md) | Pulley as a hidden rocker; conveyor by shape rebuild; cog as a kinematic wheel | Accepted |
| [0022](0022-realtime-3d-scene.md) | Real-time 3D scene (flame_3d) under the 2D game; sprites as fallback | Accepted |
| [0023](0023-feedback-on-visual-events.md) | Sound, haptics and impact effects listen to the visual events; synthesised audio | Accepted |

## Template

Copy `0000-template.md` to start a new one.
