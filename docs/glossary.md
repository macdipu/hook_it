# Glossary

| Term | Meaning |
|---|---|
| **Anchor** | Fixed hook point. Re-anchoring onto it makes the payload swing |
| **Anchored** | Rope state: anchor ↔ payload |
| **Command** | A recorded, tick-stamped player action (fire, release, reelStart, reelStop) |
| **Command log** | Ordered list of commands for an attempt; becomes a solution file |
| **Delivery** | Requirement that a payload rests in a target |
| **Gear** | Optional collectible; collecting all gives a star |
| **Handle** | Hookable part of a mechanism (e.g. lever tip) |
| **Hook** | The projectile fired from the launcher; resolved by raycast, not a physics body |
| **Launcher** | Fixed, rotating device the player aims; also the home of Hookie |
| **Mechanism** | Interactive level machinery: lever, gate, platform, pulley, seesaw, spring, button, conveyor |
| **Move** | One fire command. Counted for ★★★ |
| **Payload** | An object that must or may be delivered |
| **Reel** | Shortening the rope's max length while the button is held |
| **Retarget** | Firing at an anchor while tethered, moving the rope's launcher end to that anchor |
| **Settle** | Payload inside target, below settle speed, for 0.5 s |
| **Solution file** | Recorded command log that solves a level; used for CI replay and hints |
| **Tethered** | Rope state: launcher ↔ payload |
| **Tick** | One fixed simulation step (1/60 s) |
| **World units** | Metres. 1 world unit = 1 m |
