import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/roll_ability_checks_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('RollAbilityChecksPage renders without crash', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();
    expect(find.text('Ability Checks\nSaving Throws'), findsOneWidget);
  });

  testWidgets('RollAbilityChecksPage shows preset buttons', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();
    expect(find.text('Save Preset'), findsOneWidget);
    expect(find.text('Load Preset'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('RollAbilityChecksPage shows ability rows', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();

    // Core abilities should be listed (they are ExpansionTile titles)
    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('Dexterity'), findsOneWidget);
  });

  testWidgets('RollAbilityChecksPage expanding a tile shows fields', (tester) async {
    await tester.pumpWidget(await buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();

    // Tap Strength to expand
    await tester.tap(find.text('Strength'));
    await tester.pumpAndSettle();

    // Should now find modifier fields inside the expanded tile
    expect(find.text('Ability Modifier'), findsWidgets);
  });
}
