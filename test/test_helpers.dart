import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/state/any_dice_state.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/services/theme_service.dart';

// Minimal valid 1x1 transparent PNG.
final kTransparentPng = Uint8List.fromList(const <int>[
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

final kEmptyManifest =
    const StandardMessageCodec().encodeMessage(<String, Object>{})!;

/// Asset bundle that serves a 1x1 PNG for images and an empty manifest for
/// AssetManifest.bin, so widget tests can render Image.asset widgets.
class TestAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') return kEmptyManifest;
    return ByteData.view(kTransparentPng.buffer);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async => '{}';
}

/// Wraps [page] in the full provider tree (including [PersistenceService]) and
/// a [MaterialApp] so that any page widget can be pumped in isolation.
///
/// Set [width] / [height] to test responsive layouts.
Future<Widget> buildTestApp(
  Widget page, {
  double width = 800,
  double height = 1200,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final persistence = PersistenceService(prefs);
  return DefaultAssetBundle(
    bundle: TestAssetBundle(),
    child: MultiProvider(
      providers: [
        Provider<PersistenceService>.value(value: persistence),
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => AnyDiceState()),
        ChangeNotifierProvider(create: (_) => DnDGameState()),
        ChangeNotifierProvider(create: (_) => CoCGameState()),
        ChangeNotifierProvider(create: (_) => DaggerheartGameState()),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, height)),
          child: DefaultAssetBundle(
            bundle: TestAssetBundle(),
            child: Scaffold(body: page),
          ),
        ),
      ),
    ),
  );
}
