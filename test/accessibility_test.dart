import 'package:flutter_test/flutter_test.dart';

import 'package:alices_fateful_dice/pages/welcome_page.dart';
import 'package:alices_fateful_dice/pages/any_dice_page.dart';
import 'package:alices_fateful_dice/pages/cocthulhu_page.dart';
import 'package:alices_fateful_dice/pages/daggerheart_page.dart';
import 'package:alices_fateful_dice/pages/roll_ability_checks_page.dart';
import 'package:alices_fateful_dice/pages/roll_damage_page.dart';

import 'test_helpers.dart';

void main() {
  // D20ChecksPage is excluded because it depends on Rive native runtime
  // which cannot be initialised in a widget-test environment.

  testWidgets('WelcomePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      await buildTestApp(WelcomePage(onNavigate: (_) {})),
    );
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('AnyDicePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('CthulhuPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await buildTestApp(const CthulhuPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('DaggerheartPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await buildTestApp(const DaggerheartPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('RollAbilityChecksPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('RollDamagePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
