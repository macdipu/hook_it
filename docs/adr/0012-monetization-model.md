# ADR-0012: Monetization — rewarded + capped interstitial, cosmetics only

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The game is free-to-play on Android. Puzzle players churn quickly when ads appear after every level or when progress is gated behind energy systems.

## Decision
- **Rewarded ads:** extra hints, double coins. Always optional.
- **Interstitials:** only after level 6; at most 1 per 3 completions and 1 per 4 minutes; never after a fail or reset.
- **No banners, no energy system, no paid progress.**
- **Coins** buy cosmetics only.
- **IAP** (Remove Ads, Starter Pack) is optional for launch and can be enabled by a config flag.
- Economy values live in `assets/config/economy.json`.

## Consequences
- ✅ Protects retention; fits "clever, not lucky".
- ⚠️ Lower ad revenue per user at launch; tune with data.
- ⚠️ Consent (UMP) and Play Families rules must be handled before ads initialise.

## Alternatives considered
| Option | Why not |
|---|---|
| Ad after every level | Known to hurt retention |
| Energy/lives | Frustrating in a retry-heavy puzzle game |
| Paid app | Low discoverability for a new title |
