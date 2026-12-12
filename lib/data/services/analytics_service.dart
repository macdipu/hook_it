/// Analytics events (docs/12-analytics.md §1).
library;

/// Event names from docs/12-analytics.md §1.
abstract final class AnalyticsEvents {
  /// A level attempt started.
  static const levelStart = 'level_start';

  /// A level was reset (manually or after a fail).
  static const levelReset = 'level_reset';

  /// An attempt failed.
  static const levelFail = 'level_fail';

  /// A level was won.
  static const levelComplete = 'level_complete';

  /// A hint was shown.
  static const hintUsed = 'hint_used';

  /// A rope action happened (sampled).
  static const ropeAction = 'rope_action';

  /// A world was unlocked.
  static const worldUnlocked = 'world_unlocked';

  /// A cosmetic was bought.
  static const shopPurchase = 'shop_purchase';

  /// An ad was requested.
  static const adShown = 'ad_shown';

  /// The physics produced a NaN.
  static const physicsNan = 'physics_nan';

  /// A session started.
  static const sessionStart = 'session_start';

  /// A session ended.
  static const sessionEnd = 'session_end';
}

/// Sends analytics events; Firebase in release, [NoopAnalyticsService]
/// in debug and tests.
abstract interface class AnalyticsService {
  /// Logs the event [name] (one of [AnalyticsEvents]) with [params].
  Future<void> log(String name, [Map<String, Object> params = const {}]);
}

/// An [AnalyticsService] that drops every event.
class NoopAnalyticsService implements AnalyticsService {
  /// Creates the service.
  const NoopAnalyticsService();

  @override
  Future<void> log(
    String name, [
    Map<String, Object> params = const {},
  ]) async {}
}
