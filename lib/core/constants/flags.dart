/// Compile-time flags set with `--dart-define`.
library;

const bool kDebugTools = bool.fromEnvironment('DEBUG_TOOLS');
const bool kAdsEnabled = bool.fromEnvironment('ADS_ENABLED');
const bool kAnalyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
