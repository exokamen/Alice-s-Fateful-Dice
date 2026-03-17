import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/state/any_dice_state.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/theme_service.dart';

import 'package:alices_fateful_dice/pages/welcome_page.dart';
import 'package:alices_fateful_dice/pages/any_dice_page.dart';
import 'package:alices_fateful_dice/pages/cocthulhu_page.dart';
import 'package:alices_fateful_dice/pages/daggerheart_page.dart';
import 'package:alices_fateful_dice/pages/roll_ability_checks_page.dart';
import 'package:alices_fateful_dice/pages/roll_damage_page.dart';

// Minimal valid 1x1 transparent PNG.
final _kTransparentPng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x62, 0x00, 0x00, 0x00, 0x02,
  0x00, 0x01, 0xE5, 0x27, 0xDE, 0xFC, 0x00, 0x00,
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
  0x60, 0x82,
]);

// Empty asset manifest encoded with StandardMessageCodec (an empty Map).
final _kEmptyManifest = const StandardMessageCodec().encodeMessage(<String, Object>{})!;

/// Asset bundle that serves a 1x1 PNG for images and an empty manifest for
/// AssetManifest.bin, so widget tests can render Image.asset widgets.
class _TestAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return _kEmptyManifest;
    }
    // Return the transparent PNG for any other binary load (images, etc.)
    return ByteData.view(_kTransparentPng.buffer);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'AssetManifest.json') {
      return '{}';
    }
    return '{}';
  }
}

/// Wraps [page] in the full provider tree and a MaterialApp so that
/// any page widget can be pumped in isolation.
Widget _buildTestApp(Widget page) {
  return DefaultAssetBundle(
    bundle: _TestAssetBundle(),
    child: MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => AnyDiceState()),
        ChangeNotifierProvider(create: (_) => DnDGameState()),
        ChangeNotifierProvider(create: (_) => CoCGameState()),
        ChangeNotifierProvider(create: (_) => DaggerheartGameState()),
      ],
      child: MaterialApp(
        home: DefaultAssetBundle(
          bundle: _TestAssetBundle(),
          child: page,
        ),
      ),
    ),
  );
}

void main() {
  // D20ChecksPage is excluded because it depends on Rive native runtime
  // which cannot be initialised in a widget-test environment.

  testWidgets('WelcomePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _buildTestApp(WelcomePage(onNavigate: (_) {})),
    );
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('AnyDicePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_buildTestApp(const AnyDicePage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('CthulhuPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_buildTestApp(const CthulhuPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('DaggerheartPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_buildTestApp(const DaggerheartPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('RollAbilityChecksPage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_buildTestApp(const RollAbilityChecksPage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('RollDamagePage meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_buildTestApp(const RollDamagePage()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
