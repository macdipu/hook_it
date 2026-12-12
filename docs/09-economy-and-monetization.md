# 09 — Economy & Monetization

## 1. Principles

- Never sell progress. Every level can be completed without paying or watching ads.
- No energy or lives systems.
- Cosmetics only affect looks.
- Ads are rare and predictable. Retention matters more than ad revenue per user.

## 2. Currency

Only one currency: **Coins**. No premium currency for MVP.

| Source | Amount |
|---|---|
| Complete a level (first time) | 50 |
| Each new star earned | 20 |
| Perfect (★★★) first time | +30 bonus |
| Replay completion (already completed) | 5 |
| Daily login (post-MVP) | 20–60 rotating |
| Rewarded ad: double the level coins | ×2 (once per level completion) |

Rough income: 60 launch levels × (50 + 60 + 30) ≈ **8,400 coins** for a perfect run.

## 3. Sinks (Shop)

| Item | Price | MVP count |
|---|---|---|
| Hook skin | 400–800 | 6 |
| Rope skin | 300–600 | 6 |
| Launcher skin | 600–1,000 | 4 |
| Hookie outfit | 800–1,500 | 5 |
| Delivery effect | 500 | 3 |

A completionist should be able to afford about 60–70% of launch cosmetics through play alone.

## 4. Hints

- The **first hint per level is free**.
- Further hints on the same level: watch a rewarded ad, or pay 100 coins.
- A hint shows the **next** step only (aim line + gesture), never the whole solution.

## 5. Ads

| Format | Placement | Rules |
|---|---|---|
| Rewarded | Extra hint, double coins | Always optional, player-initiated |
| Interstitial | After Level Complete sheet is dismissed | Only once level 6 has been completed (never during levels 1–6). At most 1 per 3 completions **and** 1 per 4 minutes. Never after a failed attempt or reset. Never during a session's first 3 minutes. |
| Banner | None | Not used (clutters portrait gameplay) |

Implementation: `google_mobile_ads`, behind an `AdsService` interface with a `NoopAdsService` used in debug and tests. UMP consent form is shown before ads initialise (GDPR/regional requirements).

## 6. In-app purchases (optional, can ship post-MVP)

| Product | Type | Notes |
|---|---|---|
| Remove Ads | Non-consumable | Removes interstitials; rewarded ads remain optional (and can grant rewards without ads — decide at implementation) |
| Starter Pack | Non-consumable, one-time | Remove Ads + 2,000 coins + exclusive skin |
| Coin packs | Consumable | Post-MVP only, if data supports it |

If IAP is deferred, the shop works fully with coins and the Remove Ads button is hidden behind a remote/config flag.

## 7. Tuning levers

Coin rewards, shop prices and ad frequency live in `assets/config/economy.json`, so they can be changed without touching code (remote config later).
