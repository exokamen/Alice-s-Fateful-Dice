import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/daggerheart_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('DaggerheartPage renders without crash', (tester) async {
    await tester.pumpWidget(await buildTestApp(const DaggerheartPage()));
    await tester.pumpAndSettle();
    expect(find.text('Daggerheart Duality Dice'), findsOneWidget);
  });

  testWidgets('DaggerheartPage shows roll buttons', (tester) async {
    await tester.pumpWidget(await buildTestApp(const DaggerheartPage()));
    await tester.pumpAndSettle();
    expect(find.text('Action Roll'), findsOneWidget);
    expect(find.text('Advantage'), findsOneWidget);
    expect(find.text('Disadvantage'), findsOneWidget);
  });

  testWidgets('DaggerheartPage tapping Action Roll produces a result', (tester) async {
    await tester.pumpWidget(await buildTestApp(const DaggerheartPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Action Roll'));
    await tester.pumpAndSettle();

    // After rolling, "Roll History & Statistics" section should be present
    expect(find.text('Roll History & Statistics'), findsOneWidget);
  });
}
