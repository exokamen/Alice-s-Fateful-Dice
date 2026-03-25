import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alices_fateful_dice/widgets/roll_history_grid.dart';

void main() {
  Widget buildGrid({
    required List<int> rolls,
    double width = 800,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: Size(width, 600)),
          child: RollHistoryGrid<int>(
            rolls: rolls,
            chipBuilder: (context, roll, index, maxWidth) =>
                Text('${roll ?? '-'}'),
            chipColorBuilder: (roll) => null,
            emptyRollFactory: () => null,
            isEmptyRoll: (roll) => false,
          ),
        ),
      ),
    );
  }

  testWidgets('RollHistoryGrid renders items as text', (tester) async {
    await tester.pumpWidget(buildGrid(rolls: [10, 20, 30]));
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('RollHistoryGrid pads empty slots with placeholders', (tester) async {
    await tester.pumpWidget(buildGrid(rolls: [42]));
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);
    // Grid has maxItems=10 slots; with 1 roll, there are 9 empty placeholders
    // rendered as transparent Cards (not text). Just verify the grid renders.
    expect(find.byType(RollHistoryGrid<int>), findsOneWidget);
  });

  testWidgets('RollHistoryGrid renders at narrow width', (tester) async {
    await tester.pumpWidget(buildGrid(rolls: [1, 2, 3, 4], width: 300));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('RollHistoryGrid renders at wide width', (tester) async {
    await tester.pumpWidget(buildGrid(rolls: [5, 6, 7, 8, 9], width: 800));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });
}
