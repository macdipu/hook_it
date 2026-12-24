import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/features/gameplay/widgets/goal_card.dart';
import 'package:hook_it/l10n/app_localizations_en.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

import '../../../game/level_fixtures.dart';

void main() {
  test('names what goes where', () {
    final level = loadLevelFile('assets/levels/w1/w1_001.json');
    expect(GoalCard.goalsOf(level), [(PayloadKind.ironBall, TargetKind.pad)]);
    expect(
      AppLocalizationsEn().goalLine('ironBall', 'pad'),
      'Get the iron ball onto the pad',
    );
  });

  test('lists a repeated goal once', () {
    // Two crates into one basket.
    final level = loadLevelFile('assets/levels/w1/w1_005.json');
    expect(GoalCard.goalsOf(level), [(PayloadKind.woodBox, TargetKind.basket)]);
  });

  test('keeps clear of the crate it asks for', () {
    for (final id in ['w1_001', 'w1_002', 'w1_003']) {
      final level = loadLevelFile('assets/levels/w1/$id.json');
      final centre = GoalCard.centreFor(level);
      for (final payload in level.payloads) {
        expect((payload.position.y - centre).abs(), greaterThan(3), reason: id);
      }
    }
  });
}
