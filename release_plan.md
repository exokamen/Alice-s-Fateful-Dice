## Plan: Release Preparation

TL;DR: Prepare a Play-ready Android release by adding a local keystore and signing config, bumping `pubspec.yaml` version, replacing the default `applicationId`, adding adaptive launcher icons and any required permissions, and validating the build with `flutter analyze`, `flutter test`, then `flutter build appbundle --release`. This ensures the app can produce a valid AAB for Play Console internal testing.

### Steps
1. Create a release keystore: generate a keystore locally and keep it out of version control; store path/credentials in a local `~/.gradle/gradle.properties` or CI secrets.  
2. Add signing config: update `android/app/build.gradle.kts` to add a `signingConfigs` entry for `release` (pointing to local `keystore.properties`) and stop using `signingConfigs.getByName("debug")`.  
3. Bump version and package id: update `pubspec.yaml` `version:` to include build number (e.g., `1.0.0+1`) and update `android/app/build.gradle.kts` `applicationId` to your unique reverse-DNS id (e.g., `com.yourdomain.gabys_wonderful_app`).  
4. Adaptive icon & launcher: ensure adaptive icon resources exist under `android/app/src/main/res/mipmap-anydpi-v26/` and `res/mipmap-*` or use `flutter_launcher_icons` config in `pubspec.yaml` and run `flutter pub run flutter_launcher_icons:main`.  
5. Optional manifest & ProGuard: add `INTERNET` permission to `android/app/src/main/AndroidManifest.xml` if your app needs it; if enabling minification, add `proguard-rules.pro` and test that native libs (e.g., Rive) are preserved.  
6. Validate and build: run `flutter pub get`, `flutter analyze`, `flutter test`, then `flutter build appbundle --release`. Test the generated AAB on an internal testing track (Play Console) or via local `adb` installs of the generated APK split if necessary.  

### Further Considerations
1. Keystore options: Option A — local keystore + `~/.gradle/gradle.properties`; Option B — use Play App Signing with upload key stored in CI secrets (recommended for CI).  
2. CI: If building in CI, move keystore credentials into CI secret variables and inject into `gradle.properties` during build.  
3. Play listing: prepare privacy policy and app store assets (screenshots, feature graphic) before promoting to production.

## Responsive Testing Checklist

Purpose: Verify the app layout and interactive pages render correctly across a representative device matrix and different text scale / orientation settings. Use this checklist to find layout problems (overflows, clipped Rive animations, misaligned tables) and apply responsive fixes (Flexible, AspectRatio, LayoutBuilder, SingleChildScrollView).

1) Device matrix (suggested AVD / simulator targets)
	- Small phone (360 x 800 dp, mdpi) — e.g., "Nexus S / small-phone" — portrait & landscape
	- Typical phone (412 x 915 dp, hdpi) — e.g., Pixel 3a / Pixel 4a — portrait & landscape
	- Large phone (480 x 960 dp, xhdpi) — e.g., Pixel 6 / Pixel 4 XL — portrait & landscape
	- 7" tablet (600 x 1024 dp, mdpi) — portrait & landscape
	- 10" tablet (800 x 1280 dp, mdpi) — portrait & landscape
	- High density phone (1080 x 2400 px, xxhdpi) — portrait & landscape

2) Manual test cases (run on every target above)
	- App launch: app opens to the D20 Checks page; no render overflows in the first frame.
	- Dice display: Rive/asset dice are fully visible and not clipped; when advantage/disadvantage is active both dice are visible and properly sized.
	- Roll history / chips: chips wrap or scroll horizontally on narrow widths; chosen roll retains highlight.
	- Tables: `Table` rows do not cause width overflow; on narrow screens, the table scrolls horizontally or collapses into stacked rows.
	- Inputs: Numeric `TextField`s remain accessible (keyboard doesn't obscure important controls); text scaling (accessibility) is respected.
	- Sidebar / drawer: Items are reachable and selected state is visible; safe area respected (notches/status bar).
	- Orientation change: rotate the device — UI adapts without layout exceptions.

3) Automated checks (golden and layout tests)
	- Add widget tests for critical pages: `D20ChecksPage`, `RollAbilityChecksPage`, and any page containing Rive dice.
	- In tests, set `binding.window.physicalSizeTestValue` and `devicePixelRatioTestValue` to emulate target sizes and call `await tester.pumpWidget(...)` then use `expect(find.byType(...), findsOneWidget);` and `expect(tester.takeException(), isNull);` to catch layout exceptions.
	- Golden test example (in `test/goldens/`):

```dart
testWidgets('D20Checks - small phone golden', (WidgetTester tester) async {
	final binding = TestWidgetsFlutterBinding.ensureInitialized();
	binding.window.physicalSizeTestValue = const Size(360, 800);
	binding.window.devicePixelRatioTestValue = 2.0;

	await tester.pumpWidget(MyApp());
	await tester.pumpAndSettle();

	await expectLater(find.byType(D20ChecksPage), matchesGoldenFile('goldens/d20_checks_small.png'));

	// Clean up
	binding.window.clearPhysicalSizeTestValue();
	binding.window.clearDevicePixelRatioTestValue();
});
```

4) Quick emulation commands
	- List emulators: `flutter emulators`.
	- Launch an emulator: `flutter emulators --launch <emulatorId>`.
	- Run the app on the emulator: `flutter run -d <emulatorId>` (add `--flavor` or `--release` when appropriate).
	- Capture a screenshot from the device: `adb exec-out screencap -p > screenshot.png` (use `adb -s <deviceId>` when multiple devices present).

5) Fix patterns and guidance
	- Rive/large assets: wrap in `SizedBox` or `AspectRatio` to constrain size.
	- Tables: prefer `SingleChildScrollView(scrollDirection: Axis.horizontal)` around `Table` or switch to responsive `Wrap`/`Column` on narrow widths.
	- Use `LayoutBuilder` to switch layouts at specific breakpoints:
		- < 360dp wide: compact vertical layout
		- 360–600dp: single-column layout with reduced paddings
		- >=600dp: two-column/table layout
	- Use `Flexible` and `Expanded` instead of fixed widths; `FittedBox` for icons/dice when necessary.
	- Respect `MediaQuery.textScaleFactor` and test with large fonts (1.3x, 1.5x).

6) Prioritization
	- Phase 1: D20-related pages (landing D20 Checks page, dice display, chips, roll history).
	- Phase 2: Tables and skill pages (ability checks table, roll damage page).
	- Phase 3: Secondary pages (Cthulhu, Daggerheart) and overall polish.

7) Reporting
	- For each device/size, capture screenshots of each page and record:
		- device/size/dpr
		- page name
		- observed issues
		- proposed fix and reference file/line

Tools & notes:
	- Use `device_preview` for fast visual checks inside the app (`device_preview` package can emulate device frames and sizes).
	- Golden tests require a stable renderer and consistent fonts—run in CI with the same environment used to generate goldens.

---

Add this responsive-testing checklist to the release plan and follow the prioritization above to iterate until the UI is robust across the matrix.
