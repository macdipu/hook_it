/// Ads (docs/09-economy-and-monetization.md §5).
library;

/// The outcome of asking to show an ad.
enum AdResult {
  /// The ad was shown (interstitial) and closed.
  shown,

  /// A rewarded ad was watched to the end; grant the reward.
  rewarded,

  /// No ad was shown (not loaded, disabled, or no consent).
  notShown,
}

/// Shows ads; AdMob in release, [NoopAdsService] in debug and tests.
abstract interface class AdsService {
  /// Shows a rewarded ad for [placement] (for example `extra_hint`).
  ///
  /// Grant the reward only when the result is [AdResult.rewarded].
  Future<AdResult> showRewarded(String placement);

  /// Shows an interstitial for [placement]. The caller checks the
  /// frequency rules first (`canShowInterstitial`).
  Future<AdResult> showInterstitial(String placement);
}

/// An [AdsService] that never shows an ad.
class NoopAdsService implements AdsService {
  /// Creates the service.
  const NoopAdsService();

  @override
  Future<AdResult> showRewarded(String placement) async => AdResult.notShown;

  @override
  Future<AdResult> showInterstitial(String placement) async =>
      AdResult.notShown;
}
