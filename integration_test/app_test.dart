import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:alices_fateful_dice/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App navigation', () {
    testWidgets('can navigate to each page via sidebar', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify WelcomePage loads first
      expect(find.text("Alice's Fateful Dice"), findsOneWidget);

      // Open sidebar
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();

      // Navigate to Custom Dice Rolls
      await tester.tap(find.text('Custom Dice Rolls').last);
      await tester.pumpAndSettle();
      expect(find.text('Custom Dice Rolls'), findsWidgets);

      // Open sidebar → navigate to Call of Cthulhu
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call of Cthulhu').last);
      await tester.pumpAndSettle();
      expect(find.text('Call of Cthulhu D100 Checks'), findsOneWidget);

      // Open sidebar → navigate to Daggerheart
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daggerheart').last);
      await tester.pumpAndSettle();
      expect(find.text('Daggerheart Duality Dice'), findsOneWidget);

      // Open sidebar → expand D&D → navigate to Roll Damage
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('D&D'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Roll Damage').last);
      await tester.pumpAndSettle();
      expect(find.text('Roll Damage'), findsWidgets);

      // Open sidebar → navigate to Home
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text("Alice's Fateful Dice"), findsOneWidget);
    });

    testWidgets('full roll flow: navigate to CoC and roll', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Open sidebar → navigate to Call of Cthulhu
      await tester.tap(find.byTooltip('Open games'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call of Cthulhu').last);
      await tester.pumpAndSettle();

      // Roll D100
      await tester.tap(find.text('Roll D100'));
      await tester.pumpAndSettle();

      // Verify a result appeared in statistics
      expect(find.text('Total Rolls: 1'), findsOneWidget);

      // Roll again
      await tester.tap(find.text('Roll D100'));
      await tester.pumpAndSettle();
      expect(find.text('Total Rolls: 2'), findsOneWidget);
    });
  });
}
