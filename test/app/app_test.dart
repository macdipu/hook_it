import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('boots to the Home screen', (tester) async {
    await tester.pumpWidget(const HookItApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home_title')), findsOneWidget);
    expect(find.text('Hook It'), findsOneWidget);
  });
}
