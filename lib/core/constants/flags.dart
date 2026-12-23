/// Compile-time flags set with `--dart-define`.
library;

const bool kDebugTools = bool.fromEnvironment('DEBUG_TOOLS');

/// Unlocks every world and level for testers.
///
/// Set with `--dart-define=UNLOCK_ALL=true`; honoured only together with
/// `DEBUG_TOOLS`. Progress is still saved as usual.
const bool kUnlockAll = kDebugTools && bool.fromEnvironment('UNLOCK_ALL');
const bool kAdsEnabled = bool.fromEnvironment('ADS_ENABLED');
const bool kAnalyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
