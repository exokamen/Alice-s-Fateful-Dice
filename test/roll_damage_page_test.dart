import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/roll_damage_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('RollDamagePage renders without crash', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    expect(find.text('Roll Damage'), findsWidgets); // title + button
  });

  testWidgets('RollDamagePage shows preset buttons', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    expect(find.text('Save Preset'), findsOneWidget);
    expect(find.text('Load Preset'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('RollDamagePage shows dice configuration fields', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    expect(find.text('Number of Dice'), findsOneWidget);
    expect(find.text('Die Type'), findsOneWidget);
  });

  testWidgets('RollDamagePage shows modifier fields', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    expect(find.text('Ability Modifier'), findsOneWidget);
    expect(find.text('Item/Proficiency Bonus'), findsOneWidget);
  });
}
