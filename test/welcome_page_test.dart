import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/welcome_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('WelcomePage renders without crash', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(WelcomePage(onNavigate: (_) {})),
    );
    await tester.pumpAndSettle();
    expect(find.text("Alice's Fateful Dice"), findsOneWidget);
    expect(find.text('Choose your game system'), findsOneWidget);
  });

  testWidgets('WelcomePage shows all game system sections', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(WelcomePage(onNavigate: (_) {})),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dungeons & Dragons'), findsOneWidget);
    expect(find.text('Call of Cthulhu'), findsOneWidget);
    expect(find.text('Daggerheart'), findsOneWidget);
  });

  testWidgets('WelcomePage navigation tiles call onNavigate', (tester) async {
    int? navigatedIndex;
    await tester.pumpWidget(
      await buildTestApp(
        WelcomePage(onNavigate: (index) => navigatedIndex = index),
      ),
    );
    await tester.pumpAndSettle();

    // Tap "D20 Checks" → index 2
    await tester.tap(find.text('D20 Checks'));
    expect(navigatedIndex, 2);

    // Tap "Roll Damage" → index 4
    await tester.tap(find.text('Roll Damage'));
    expect(navigatedIndex, 4);

    // Scroll down to reveal buttons below the fold
    await tester.scrollUntilVisible(find.text('D100 Checks'), 200);
    await tester.pumpAndSettle();

    // Tap "D100 Checks" → index 5
    await tester.tap(find.text('D100 Checks'));
    expect(navigatedIndex, 5);

    // Tap "Duality Dice Checks" → index 6
    await tester.scrollUntilVisible(find.text('Duality Dice Checks'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duality Dice Checks'));
    expect(navigatedIndex, 6);
  });

  testWidgets('WelcomePage shows Custom Dice Rolls section', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(
        WelcomePage(onNavigate: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    // "Custom Dice Rolls" appears as both section title and button
    expect(find.text('Custom Dice Rolls'), findsWidgets);
  });
}
