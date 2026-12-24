import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/gameplay/widgets/mechanic_card.dart';
import 'package:hook_it/levels/mechanic.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/helpers/pump_app.dart';

void main() {
  testWidgets('names the mechanic, away from it, until dismissed', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (y, onTop) in [(3.0, false), (15.0, true)]) {
      var done = 0;
      await tester.pumpRoutedApp(
        Scaffold(
          body: MechanicCard(
            key: ValueKey(y),
            spot: (mechanic: Mechanic.pulley, at: Vec2(5, y)),
            world: const WorldBounds(width: 10, height: 17.78),
            onDone: () => done++,
          ),
        ),
        textScale: 1.6,
      );
      await tester.pumpAndSettle();
      expect(find.text('Pulley'), findsWidgets);
      final card = tester.getCenter(find.byType(GamePanel));
      expect(card.dy < 320, onTop);
      await tester.tap(find.byKey(const Key('mechanic_ok')));
      expect(done, 1);
    }
  });
}
