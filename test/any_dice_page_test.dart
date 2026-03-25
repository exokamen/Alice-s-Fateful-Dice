import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/any_dice_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('AnyDicePage renders without crash', (tester) async {
    await tester.pumpWidget(await buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();
    expect(find.text('Custom Dice Rolls'), findsOneWidget);
  });

  testWidgets('AnyDicePage shows preset buttons', (tester) async {
    await tester.pumpWidget(await buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();
    expect(find.text('Save Preset'), findsOneWidget);
    expect(find.text('Load Preset'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('AnyDicePage shows Add dice button', (tester) async {
    await tester.pumpWidget(await buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();
    expect(find.text('Add dice'), findsOneWidget);
  });

  testWidgets('AnyDicePage tapping Add dice adds a row', (tester) async {
    await tester.pumpWidget(await buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();

    // Initially no Roll button (no dice configured yet)
    expect(find.text('Roll All Dice'), findsNothing);

    // Tap Add dice
    await tester.tap(find.text('Add dice'));
    await tester.pumpAndSettle();

    // Now the Roll button should appear
    expect(find.text('Roll All Dice'), findsOneWidget);
  });
}
