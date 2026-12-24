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

**As built** (`calculateCoinReward` in `lib/app_state/coin_reward.dart`, constants in `lib/core/constants/economy_constants.dart`):
- First completion: 50 (`kCoinsFirstCompletion`). Any later completion: 5 (`kCoinsReplay`).
- Every star above the earlier best: 20 each (`kCoinsPerNewStar`), on first completion **and** on replays. A replay that earns new stars gets both the replay coins and the star coins.
- Reaching ★★★ for the first time: +30 (`kCoinsPerfectBonus`), whether on the first completion or a later one.
- `GameplayBloc` computes the `CoinReward` on `LevelWon` and pays it with `WalletCubit.earnReward`; the Level Complete screen lists each part.
- Not wired yet: the rewarded-ad double (`kRewardedAdCoinMultiplier`) and daily login.

## 3. Sinks (Shop)

| Item | Price | MVP count |
|---|---|---|
| Hook skin | 400–800 | 6 |
| Rope skin | 300–600 | 6 |
| Launcher skin | 600–1,000 | 4 |
| Hookie outfit | 800–1,500 | 5 |
| Delivery effect | 500 | 3 |

A completionist should be able to afford about 60–70% of launch cosmetics through play alone.

**As built:** `ShopScreen` (`/shop`, from Home) with one shelf per slot, filled from `kCosmeticCatalogue` (`lib/core/cosmetics/cosmetic_catalogue.dart`): 24 items for 13,950 coins, so the 8,400 coins of 60 perfect levels buy about 60 %. Tapping an item asks before it spends, then wears it; owned items are worn at a tap. To add an item, add it to the catalogue and name it in `cosmeticName`; an outfit also needs a model and an icon with its id. The purchase path: `CosmeticsCubit.purchase` / `WalletCubit.spend(itemId, price)` → `ProgressRepository.purchase`, which spends and grants in one write.

## 4. Hints

- The **first hint per level is free**.
- Further hints on the same level: watch a rewarded ad, or pay 100 coins.
- A hint shows the **next** step only (aim line + gesture), never the whole solution.

**As built** (`GameplayBloc`, 03-low-level-design.md §4.1). A hint shows the aim angle of the solution's next fire command for 3 s (03-low-level-design.md §5.2).
1. The **first hint per session** is free (`kFreeHintsPerLevel` = 1). A session is one visit to the gameplay route, so resets don't give a new free hint, but leaving and reopening the level does.
2. Later hints cost **100 coins** (`kHintCoinPrice`), spent through `WalletCubit.spendCoins(100, 'hint')` → `ProgressRepository.spendCoins`. There is **no confirmation** before spending; the HUD Hint tooltip shows the price ("Hint (100 coins)").
3. With too few coins, a dialog offers a **rewarded ad** (placement `extra_hint`) or **Cancel**. A watched ad gives the hint. If no ad is shown or it isn't watched to the end, a message says so and no hint is given.
4. Every hint given logs `hint_used` with `source` = `free`, `coins` or `ad` (12-analytics.md).

## 5. Ads

| Format | Placement | Rules |
|---|---|---|
| Rewarded | Extra hint, double coins | Always optional, player-initiated |
| Interstitial | After Level Complete sheet is dismissed | Only once level 6 has been completed (never during levels 1–6). At most 1 per 3 completions **and** 1 per 4 minutes. Never after a failed attempt or reset. Never during a session's first 3 minutes. |
| Banner | None | Not used (clutters portrait gameplay) |

Implementation: `google_mobile_ads`, behind an `AdsService` interface with a `NoopAdsService` used in debug and tests. UMP consent form is shown before ads initialise (GDPR/regional requirements).

**As built:** the interstitial rules are a pure function, `canShowInterstitial(levelsCompleted:, completionsSinceLast:, sinceLast:, sessionAge:, afterFailOrReset:)` in `lib/app_state/interstitial_policy.dart` (constants `kInterstitialMin*`, `kInterstitialSessionGrace`). Nothing calls it yet, and only `NoopAdsService` exists: no ads show. The "after level 6" rule is read as "at least 6 distinct levels completed".

## 6. In-app purchases (optional, can ship post-MVP)

| Product | Type | Notes |
|---|---|---|
| Remove Ads | Non-consumable | Removes interstitials; rewarded ads remain optional (and can grant rewards without ads — decide at implementation) |
| Starter Pack | Non-consumable, one-time | Remove Ads + 2,000 coins + exclusive skin |
| Coin packs | Consumable | Post-MVP only, if data supports it |

If IAP is deferred, the shop works fully with coins and the Remove Ads button is hidden behind a remote/config flag.

## 7. Tuning levers

Planned: coin rewards, shop prices and ad frequency live in `assets/config/economy.json`, so they can be changed without touching code (remote config later). As built, they are Dart constants in `lib/core/constants/economy_constants.dart`; the JSON file does not exist yet.
