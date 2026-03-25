import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/cocthulhu_page.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('CthulhuPage renders without crash', (tester) async {
    await tester.pumpWidget(await buildTestApp(const CthulhuPage()));
    await tester.pumpAndSettle();
    expect(find.text('Call of Cthulhu D100 Checks'), findsOneWidget);
  });

  testWidgets('CthulhuPage shows roll buttons', (tester) async {
    await tester.pumpWidget(await buildTestApp(const CthulhuPage()));
    await tester.pumpAndSettle();
    expect(find.text('Roll D100'), findsOneWidget);
    expect(find.text('Advantage'), findsOneWidget);
    expect(find.text('Disadvantage'), findsOneWidget);
  });

  testWidgets('CthulhuPage tapping Roll D100 produces a result', (tester) async {
    await tester.pumpWidget(await buildTestApp(const CthulhuPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Roll D100'));
    await tester.pumpAndSettle();

    // After rolling, the statistics section should show at least 1 total roll
    expect(find.text('Total Rolls: 1'), findsOneWidget);
  });
}
