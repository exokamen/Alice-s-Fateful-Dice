import 'package:flutter_test/flutter_test.dart';

void main() {
  // D20ChecksPage depends on Rive native runtime (RiveNative.init())
  // which cannot be initialised in a widget-test environment.
  // This page is tested manually and via integration tests on device.

  test('D20ChecksPage — skipped (requires Rive native runtime)', () {},
      skip: 'D20ChecksPage uses Rive native runtime which is unavailable in widget tests');
}
