import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/services/ads_service.dart';
import 'package:hook_it/data/services/analytics_service.dart';

void main() {
  test('NoopAdsService never shows an ad', () async {
    const ads = NoopAdsService();
    expect(await ads.showRewarded('extra_hint'), AdResult.notShown);
    expect(await ads.showInterstitial('level_complete'), AdResult.notShown);
  });

  test('NoopAnalyticsService accepts events', () async {
    const analytics = NoopAnalyticsService();
    await expectLater(
      analytics.log(AnalyticsEvents.levelStart, {'level_id': 'w1_001'}),
      completes,
    );
  });
}
