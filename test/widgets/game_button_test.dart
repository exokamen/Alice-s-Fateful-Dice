import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

void main() {
  testWidgets('GameButton renders label text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ui_elements.GameButton(
            label: 'Test Label',
            icon: const Icon(Icons.star),
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('Test Label'), findsOneWidget);
  });

  testWidgets('GameButton fires onPressed on tap', (tester) async {
    bool pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ui_elements.GameButton(
            label: 'Tap Me',
            icon: const Icon(Icons.star),
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tap Me'));
    expect(pressed, isTrue);
  });

  testWidgets('GameButton renders icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ui_elements.GameButton(
            label: 'With Icon',
            icon: const Icon(Icons.favorite),
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
