/// Economy tuning constants (docs/09-economy-and-monetization.md).
///
/// These mirror the MVP table; `assets/config/economy.json` will override
/// them once remote tuning lands (docs/09 §7).
library;

// §2 Coins earned.

/// Coins for completing a level for the first time.
const int kCoinsFirstCompletion = 50;

/// Coins for each star earned that was not earned before.
const int kCoinsPerNewStar = 20;

/// Bonus coins the first time a level is finished with three stars.
const int kCoinsPerfectBonus = 30;

/// Coins for completing a level that was already completed.
const int kCoinsReplay = 5;

/// Multiplier when the player watches a rewarded ad after a completion.
const int kRewardedAdCoinMultiplier = 2;

/// The most stars a level can give.
const int kMaxStars = 3;

// §4 Hints.

/// Free hints per level; later hints cost coins or a rewarded ad.
const int kFreeHintsPerLevel = 1;

/// Coins for one paid hint.
const int kHintCoinPrice = 100;

// §5 Interstitial ads.

/// Interstitials never show until this many distinct levels are completed.
const int kInterstitialMinLevelsCompleted = 6;

/// At least this many completions must separate two interstitials.
const int kInterstitialMinCompletionsBetween = 3;

/// At least this long must separate two interstitials.
const Duration kInterstitialMinInterval = Duration(minutes: 4);

/// No interstitial during the first part of a session.
const Duration kInterstitialSessionGrace = Duration(minutes: 3);

/// The `spendCoins` reason logged for a paid hint.
const String kHintSpendReason = 'hint';

/// The rewarded-ad placement that pays for a hint.
const String kHintAdPlacement = 'extra_hint';
