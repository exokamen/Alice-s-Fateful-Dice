# Improvement Plan for Alice's Fateful Dice

> Architecture note: The codebase is in good shape. Provider-based state managementis clean and appropriate for this app's complexity — no migration to Riverpod or Bloc needed.

---

## High Impact

---

### 1. Roll history & configuration persistence

Currently all roll history **and** configuration (dice pool/jail, modifier values,selected dice colors, extra dice configs) are lost when the app closes. Adding localpersistence to save/restore state across sessions would be a significant UX win,especially during long tabletop sessions where the app might get backgrounded.

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Add `shared_preferences` dependency**

-   Add `shared_preferences: ^2.3.0` to `pubspec.yaml`
-   Run `flutter pub get`

**Step 2 — Create a persistence service (`lib/services/persistence_service.dart`)**

-   A single class `PersistenceService` that wraps `SharedPreferences`
-   Methods for each state class:
    -   `saveDnDState(DnDGameState)` / `loadDnDState() → Map`
    -   `saveCoCState(CoCGameState)` / `loadCoCState() → Map`
    -   `saveDaggerState(DaggerheartGameState)` / `loadDaggerState() → Map`
    -   `saveAnyDiceState(AnyDiceState)` / `loadAnyDiceState() → Map`
-   Serialize roll history lists as JSON strings
-   Store TextEditingController values as `Map<String, String>` JSON

**Step 3 — Data to persist per state class**

State class

Fields to persist

`DnDGameState`

`d20rolls` (last 20), `currentD20Die` index, dice pool/jail indices, all 72 TextEditingController values (ability/proficiency/bonus maps), `extraDiceConfigs`, `damageExtraDiceConfigs`, `last10DamageRolls`

`CoCGameState`

`d100rolls` (last 20), `currentD100Die` index, dice pool/jail indices

`DaggerheartGameState`

`d12rollsHopeFear` (last 20)

`AnyDiceState`

`extraDiceConfigs`, `rollHistory` (last 10)

**Step 4 — Add `toJson()` / `fromJson()` to data classes**

-   `RollInfo` → `Map<String, dynamic>` serialization
-   `RollInfoDaggerheart` → `Map<String, dynamic>` serialization
-   `RollDnDDamage` → `Map<String, dynamic>` serialization
-   Add these methods in `lib/widgets/dice.dart`

**Step 5 — Add load/save hooks to state classes**

-   Add `Future<void> loadFromStorage(PersistenceService)` method to each state class
-   Call save in `notifyListeners()` override or after each roll method
-   Debounce saves (100ms) to avoid excessive I/O during rapid rolls

**Step 6 — Initialize on app start**

-   In `main.dart`, initialize `SharedPreferences` before `runApp()`
-   Pass `PersistenceService` instance to each state constructor
-   Call `loadFromStorage()` in each state's constructor

**Step 7 — Test persistence**

-   Unit tests: serialize/deserialize round-trips for each data class
-   Unit tests: state loads correctly from mock storage
-   Manual test: roll dice → kill app → reopen → verify history and config restored

#### Files to create

-   `lib/services/persistence_service.dart`

#### Files to modify

-   `pubspec.yaml` — add dependency
-   `lib/widgets/dice.dart` — add `toJson()`/`fromJson()` to `RollInfo`, `RollInfoDaggerheart`, `RollDnDDamage`
-   `lib/state/dnd_state.dart` — add load/save methods
-   `lib/state/coc_state.dart` — add load/save methods
-   `lib/state/dagger_state.dart` — add load/save methods
-   `lib/state/any_dice_state.dart` — add load/save methods
-   `lib/main.dart` — async init, pass service to providers

---

### 2. Sound & haptic feedback

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Add dependencies**

-   Add `audioplayers: ^6.0.0` to `pubspec.yaml` for sound playback
-   Flutter's `HapticFeedback` from `services.dart` is built-in (no dependency needed)

**Step 2 — Source sound effects**

-   Find/create 2-3 royalty-free dice roll sound effects (short, <1s)
-   Place in `assets/sounds/` directory
-   Register in `pubspec.yaml` assets section

**Step 3 — Create audio service (`lib/services/audio_service.dart`)**

-   Singleton `AudioService` with:
    -   `playDiceRoll()` — plays a random roll sound from the set
    -   `enabled` flag (persisted via `PersistenceService` from item 1)
    -   Pre-cache sounds on init for zero-latency playback

**Step 4 — Add haptic feedback**

-   Call `HapticFeedback.mediumImpact()` on each roll trigger
-   Light impact for UI interactions (pool/jail), heavy for rolls

**Step 5 — Wire into roll methods**

-   In each state class's roll method, trigger sound + haptics
-   Or: trigger at the button level (in `GameButton.onPressed` wrapper)
-   Prefer button level to keep state classes pure

**Step 6 — Add mute toggle**

-   Add a sound on/off icon button in the sidebar or app bar
-   Persist preference via `PersistenceService`

#### Files to create

-   `lib/services/audio_service.dart`
-   `assets/sounds/` directory + sound files

#### Files to modify

-   `pubspec.yaml` — add dependency + sound assets
-   `lib/widgets/d20_checks_widgets.dart` — wrap roll button `onPressed` with sound/haptics
-   `lib/widgets/d100_checks_widgets.dart` — same
-   `lib/widgets/daggerheart_roll_buttons.dart` — same
-   `lib/pages/any_dice_page.dart` — same
-   `lib/widgets/sidebar.dart` — add mute toggle

---

### 3. Dark/light theme toggle

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Define both themes**

-   In `lib/main.dart` or new `lib/constants/themes.dart`:
    -   `darkTheme` — current theme (green seed, dark mode)
    -   `lightTheme` — same green seed, `Brightness.light`

**Step 2 — Add theme state**

-   Add `ThemeMode` as a `ValueNotifier<ThemeMode>` in main, or add to an existing provider
-   Options: `ThemeMode.system`, `ThemeMode.light`, `ThemeMode.dark`
-   Persist choice via `PersistenceService` (item 1)

**Step 3 — Wire into MaterialApp**

-   `MaterialApp` already supports `theme`, `darkTheme`, `themeMode` properties
-   Set all three; Flutter handles system theme automatically

**Step 4 — Add toggle in sidebar**

-   Add a theme toggle button (sun/moon icon) in `sidebar.dart`
-   Three-way toggle: System → Light → Dark → System

**Step 5 — Audit hardcoded colors**

-   Search for hardcoded `Colors.grey`, `Colors.black`, `Color(...)` in widgets
-   Replace with `Theme.of(context).colorScheme.*` where appropriate
-   Especially check: `GameButton` (grey[100] background), glow shadows in `BigD20Roll`

#### Files to create

-   `lib/constants/themes.dart` (optional — could stay in main.dart)

#### Files to modify

-   `lib/main.dart` — add theme/darkTheme/themeMode to MaterialApp
-   `lib/widgets/sidebar.dart` — add theme toggle
-   `lib/widgets/ui_elements.dart` — audit `GameButton` colors
-   `lib/widgets/big_d20_roll.dart` — audit shadow colors
-   `lib/widgets/big_d100_roll.dart` — audit shadow colors

---

### 4. Widget & integration tests

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Widget tests for each page**

-   Create one test file per page in `test/`:
    -   `test/d20_checks_page_test.dart`
    -   `test/roll_ability_checks_page_test.dart`
    -   `test/roll_damage_page_test.dart`
    -   `test/cocthulhu_page_test.dart`
    -   `test/daggerheart_page_test.dart`
    -   `test/any_dice_page_test.dart`
    -   `test/welcome_page_test.dart`

**Step 2 — Test strategy per page**

-   Wrap each page in `MaterialApp` + `MultiProvider` with mock/test state
-   Test: page renders without crashing
-   Test: roll buttons trigger state changes
-   Test: roll results display updated values
-   Test: responsive layout at 320px, 600px, 1024px widths (use `MediaQuery` override)

**Step 3 — Widget tests for key components**

-   `test/widgets/big_d20_roll_test.dart` — renders value, glow effect
-   `test/widgets/roll_history_grid_test.dart` — responsive columns, chip display
-   `test/widgets/game_button_test.dart` — renders label, triggers callback

**Step 4 — Integration test**

-   Create `integration_test/app_test.dart`
-   Test: navigate to each page via sidebar
-   Test: full roll flow (navigate → roll → see result in history)
-   Add `integration_test` dependency to `pubspec.yaml`

#### Files to create

-   7 page test files in `test/`
-   3 widget test files in `test/widgets/`
-   `integration_test/app_test.dart`

---

## Medium Impact

---

### 5. Dice roll animations

All dice assets (Rive `.riv` d20 files, PNG d100/d12/d6) are currently **static**.Programmatic roll animations can be done entirely in Dart/Flutter code using`AnimationController`, `Transform.rotate`, and `Transform.scale` — no Rive skillsor animation tools required.

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Create an `AnimatedDieRoll` wrapper widget (`lib/widgets/animated_die_roll.dart`)**

-   `StatefulWidget` with `SingleTickerProviderStateMixin`
-   Accepts `child` (any die display widget) and a `rollTrigger` `ValueNotifier<int>`
-   On trigger change:
    1.  **Shake phase** (0–200ms): `Transform.rotate` oscillating ±15° using `sin(t * 6π)` curve
    2.  **Scale bounce** (200–400ms): scale 1.0 → 1.15 → 1.0 with `Curves.elasticOut`
    3.  **Settle** (400–500ms): slight overshoot settling with `Curves.easeOut`
-   Total animation: ~500ms, non-blocking

**Step 2 — Add roll trigger to state classes**

-   Add `int _rollCounter = 0` and `int get rollCounter => _rollCounter` to each state class
-   Increment in every roll method (before `notifyListeners()`)
-   Widgets listen to this counter to trigger animation

**Step 3 — Wrap existing die displays**

-   In `BigD20Roll`: wrap the `Stack` (Rive + Text) in `AnimatedDieRoll`
-   In `BigD100Roll`: wrap the `Stack` (Image + Text) in `AnimatedDieRoll`
-   In `DaggerheartMainDisplay`: wrap Hope/Fear D12 displays
-   Pass `context.watch<XState>().rollCounter` as trigger

**Step 4 — Number tumble effect (optional enhancement)**

-   Before showing final value, rapidly cycle through random numbers (50ms intervals)
-   5-8 random numbers → final value, synchronized with shake animation
-   Implement as part of `AnimatedDieRoll` or as a separate `AnimatedDieValue` widget

**Step 5 — Test**

-   Widget test: animation completes without errors
-   Widget test: final value displays correctly after animation
-   Manual test: visual quality on Android, iOS, web

#### Files to create

-   `lib/widgets/animated_die_roll.dart`

#### Files to modify

-   `lib/state/dnd_state.dart` — add `rollCounter`
-   `lib/state/coc_state.dart` — add `rollCounter`
-   `lib/state/dagger_state.dart` — add `rollCounter`
-   `lib/widgets/big_d20_roll.dart` — wrap in `AnimatedDieRoll`
-   `lib/widgets/big_d100_roll.dart` — wrap in `AnimatedDieRoll`
-   `lib/widgets/daggerheart_main_display.dart` — wrap in `AnimatedDieRoll`

---

### 6. Accessibility improvements

**Status:** ✅ Complete (commit fa1f467)

#### Changes made

-   Added `semanticLabel` to all `Image.asset` calls (8 files, 17 instances)
-   Added `semanticsLabel` to Daggerheart Hope/Fear roll text widgets
-   Added `hintText` to all numeric `TextField`s for screen reader context
-   Added `Tooltip` wrappers to `DieRollButton`, `DamageRollButton`, and dice `InkWell`s
-   Added `Tooltip` to `SegmentedButton` segments (Advantage/Normal/Disadvantage)
-   Wrapped `CurrentDamageRoll` `Chip` in `Semantics` with roll summary
-   Added `Tooltip` to CoC and Daggerheart roll history chip builders
-   Added `Semantics` label to sidebar close scrim in `main.dart`

---

### 7. Roll result sharing

**Status:** ✅ Complete

Uses `share_plus` (v10.1.4) to open the native OS share sheet (WhatsApp, Signal, clipboard, etc.).

#### What was implemented

-   Added `share_plus: ^10.1.4` dependency
-   Added `toShareString()` methods to `RollInfo`, `RollInfoDaggerheart`, `RollDnDDamage` in `lib/widgets/dice.dart`
-   Added `extraDiceDetails` field to `RollInfo` to include dice type info (e.g. "1d4", "2d8") in share strings
-   **Share buttons on current roll results** — D20 page, CoC page, Daggerheart page, Roll Damage page, Ability Checks page (per ability), Custom Dice page
-   **Long-press share on history chips** — D20, CoC, Daggerheart, Roll Damage, Custom Dice history grids
-   **Share buttons on stats cards** — D20, CoC, Daggerheart stats
-   Share string examples:
    -   `🎲 D20 (Advantage) + 1d4 + 2d8: rolled 19, 11 → chose 19 + 7 + 2 = 28`
    -   `🎲 Daggerheart: Hope 8, Fear 5 → Hope with Hope! Crit 🌟`
    -   `🎲 Damage: 2d6 + 1d8 + STR 3 + Bonus 1 = 18`
    -   `🎲 Strength (Advantage): rolled 18, 7 → chose 18 + mod 2 + prof 3 = 23`
    -   `🎲 Custom Dice: 2d6 = 8, 1d8 = 5 → Total: 13`

#### Files modified

-   `pubspec.yaml` — added `share_plus: ^10.1.4`
-   `lib/widgets/dice.dart` — `toShareString()` methods, `extraDiceDetails` field with JSON serialization
-   `lib/pages/d20_checks_page.dart` — share button for last D20 roll
-   `lib/pages/cocthulhu_page.dart` — share button for last CoC roll
-   `lib/pages/roll_ability_checks_page.dart` — per-ability share button
-   `lib/pages/any_dice_page.dart` — share button on total result, long-press on history chips
-   `lib/widgets/daggerheart_main_display.dart` — share button for last Daggerheart roll
-   `lib/widgets/roll_damage_displays.dart` — share buttons for current and history damage rolls
-   `lib/widgets/roll_history_grid.dart` — long-press share via `shareStringBuilder` callback
-   `lib/widgets/d20_checks_widgets.dart` — share button on D20 stats card
-   `lib/widgets/d100_checks_widgets.dart` — share button on CoC stats card
-   `lib/widgets/daggerheart_stats.dart` — share button on Daggerheart stats card

---

### 8. Favorites/presets

**Status:** ✅ Complete  
**Depends on:** Item 1 (persistence)

Three preset types: D&D Character (full ability check config), Damage (die type/count/modifiers/extras), and Custom Dice (dice pool). Presets are persisted via `PersistenceService` as a JSON list in `SharedPreferences`.

#### What was implemented

- **Data model** (`lib/models/preset.dart`) — `RollPreset` class with `PresetType` enum (dndCharacter, dndDamage, customDice), `toJson()`/`fromJson()`, named constructors for each type, and `summary` getter for display
- **Persistence** — `savePresets()`, `loadPresets()`, `loadPresetsByType()`, `addPreset()`, `deletePresetByTypeAndName()` in `PersistenceService`
- **Reusable UI** (`lib/widgets/preset_dialog.dart`) — `showSavePresetDialog()` (name input), `showLoadPresetDialog()` (list with delete), `PresetButtonRow` widget
- **D&D Character presets** on Ability Checks page — saves/loads all 24 ability modifiers, proficiency, other bonuses, roll modes, and extra dice configs. `buildCharacterPreset()`/`loadCharacterPreset()` on `DnDGameState`
- **Damage presets** on Roll Damage page — saves/loads die type, dice count, ability mod, other bonus, extra dice configs. Local page state applied via `setState()`
- **Custom Dice presets** on Custom Dice page — saves/loads dice pool. `buildCustomDicePreset()`/`loadDicePreset()` on `AnyDiceState`
- `PersistenceService` exposed via `Provider` in `main.dart` for page-level access

#### Files created
- `lib/models/preset.dart`
- `lib/widgets/preset_dialog.dart`

#### Files modified
- `lib/main.dart` — added `Provider<PersistenceService>.value()`
- `lib/services/persistence_service.dart` — preset CRUD methods
- `lib/state/dnd_state.dart` — `buildCharacterPreset()`, `loadCharacterPreset()`, `clearDamageExtraDice()`
- `lib/state/any_dice_state.dart` — `buildCustomDicePreset()`, `loadDicePreset()`
- `lib/pages/roll_ability_checks_page.dart` — preset save/load buttons
- `lib/pages/roll_damage_page.dart` — preset save/load buttons
- `lib/pages/any_dice_page.dart` — preset save/load buttons

---

### 10. Crash reporting

**Status:** ✅ Complete

#### What was implemented

-   Added `firebase_core: ^3.12.1` and `firebase_crashlytics: ^4.3.2` dependencies
-   Wrapped `main()` with `Firebase.initializeApp()`, `FlutterError.onError` → Crashlytics, `PlatformDispatcher.onError` → Crashlytics
-   Added try/catch around `RiveNative.init()` with Crashlytics error recording
-   Added try/catch to `PersistenceService._getJson()` for non-fatal error capture
-   No analytics — crash reporting only
-   APK permissions verified: only INTERNET + ACCESS_NETWORK_STATE (both auto-granted, no user prompt)

#### Files modified

-   `pubspec.yaml` — added firebase_core, firebase_crashlytics
-   `android/settings.gradle.kts` — added google-services 4.4.2 and crashlytics 3.0.3 plugins
-   `android/app/build.gradle.kts` — applied google-services and crashlytics plugins
-   `lib/main.dart` — Firebase init, error handlers, try/catch for RiveNative
-   `lib/services/persistence_service.dart` — try/catch in _getJson() with Crashlytics reporting

---

### 11. Remove unused `in_app_purchase` dependency

**Status:** ✅ Complete

#### Implementation plan

-   Remove `in_app_purchase: ^3.1.7` from `pubspec.yaml`
-   Run `flutter pub get`
-   Verify no imports reference `in_app_purchase` (grep confirms none exist)
-   Delete any generated build artifacts in `build/in_app_purchase_android/`
-   Run tests to confirm nothing breaks

**Estimated effort:** 5 minutes

---

### 12. Critical hit / fumble indicators

**Status:** ✅ Complete

#### Implementation plan

**Step 1 — Define critical thresholds**

-   D&D D20: natural 20 = critical hit, natural 1 = fumble
-   CoC D100: ≤ skill/5 = extreme success, ≤ skill/2 = hard success, 96-100 = fumble(Note: CoC thresholds depend on skill value — may need user-entered skill target)
-   Daggerheart: equal Hope = Fear → critical (already tracked as `withHope` when equal)

**Step 2 — Add visual indicators**

-   Natural 20: gold glow + larger text + "CRITICAL!" label
-   Natural 1: red glow + shake + "FUMBLE!" label
-   Use existing glow shadow system in `BigD20Roll` — add a `criticalState` enum
-   Colors: gold for crit, red for fumble, normal otherwise

**Step 3 — Integrate with roll animation (item 5)**

-   If animations are implemented: extended animation for crits (extra bounce, longer glow)
-   Pair with sound effect (item 2): distinct crit/fumble sounds

**Step 4 — Roll history indicators**

-   In `RollHistoryGrid`, color-code critical/fumble chips
-   Gold border for crits, red border for fumbles

#### Files to modify

-   `lib/widgets/big_d20_roll.dart` — add critical/fumble glow logic
-   `lib/widgets/big_d100_roll.dart` — same for CoC
-   `lib/widgets/roll_history_grid.dart` — colored chip borders
-   `lib/widgets/d20_checks_widgets.dart` — "CRITICAL!" / "FUMBLE!" text label

---

### 13. Ability Extra Dice Toggle, Calculation, and Display Improvements

**Status:** ✅ Complete

#### Description
- Add/subtract toggle for ability extra dice in ability checks page, roll damage page, d20 checks page.
- Toggle is visible and persists per die.
- Die icon always shows absolute value, never negative.
- Calculation in each accordion/roll history tile shows each extra die with correct + or - sign, and total always reflects all extra dice (added or subtracted).
- Changing die type or count updates die image and resets value immediately.

**Commit:** 088b979 Fix: ability extra dice toggle shows add/subtract, updates die, and calculation always reflects sign and value

---
14. **Reset/Forget All Presets Button**

**Status:** ✅ Complete

**Description:**
- Add a single button in the presets UI (for all preset types: D&D Character, Damage, Custom Dice) to reset/forget all saved presets at once.
- Button should prompt for confirmation before deleting.
- After reset, all preset lists should be empty and UI should update immediately.
- Implement in a way that works for all platforms (Android, iOS, desktop, web).

**Implementation plan:**
- Add a "Reset All" or "Forget All" button to the preset management dialog or section for each preset type.
- On press, show a confirmation dialog ("Are you sure you want to delete all presets? This cannot be undone.").
- On confirm, call a new method in `PersistenceService` to clear all presets from storage.
- Update state and UI to reflect the change immediately.
- Add a test to verify that after reset, no presets remain and UI is correct.

**Files to modify:**
- `lib/widgets/preset_dialog.dart` — add button and confirmation
- `lib/services/persistence_service.dart` — add `clearAllPresets()` method
- `lib/state/dnd_state.dart`, `lib/state/any_dice_state.dart` — call clear method and update state

---

## Recommended implementation order

1.  ✅ **Item 11** — Remove unused `in_app_purchase` (5 min, quick win)
2.  ✅ **Item 1** — Persistence (foundation for items 3, 8)
3.  ✅ **Item 3** — Theme toggle (uses persistence, high user visibility)
4.  ✅ **Item 12** — Critical hit/fumble indicators (pure UI, no dependencies)
5.  ✅ **Item 5** — Dice roll animations (pure Flutter code, big UX impact)
6.  ✅ **Item 2** — Sound & haptics (needs sound assets sourced)
7.  ✅ **Item 7** — Roll sharing (small scope, useful)
8.  ✅ **Item 6** — Accessibility (important but less visible)
9.  ✅ **Item 4** — Widget tests (safety net for all the above changes)
10. ✅ **Item 8** — Presets (depends on persistence)
11. ✅ **Item 10** — Crash reporting (Firebase Crashlytics, production monitoring)
12. ✅ **Item 13** — Ability Extra Dice Toggle, Calculation, and Display Improvements
13. ✅ **Item 14** — Reset/Forget All Presets Button (single-click clear for all preset types)

---

## Backlog

### 9. Localization (i18n)

**Status:** Backlog — deferred until international audience is planned

#### Implementation plan

**Step 1 — Enable Flutter's built-in localization**

-   Add `flutter_localizations` SDK dependency to `pubspec.yaml`
-   Add `intl: any` dependency
-   Enable `generate: true` in `pubspec.yaml`

**Step 2 — Create `l10n.yaml` config**

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

**Step 3 — Extract English strings to `lib/l10n/app_en.arb`**

-   Systematic pass through all pages and widgets
-   Parameterized strings for dynamic content: `"rollResult": "Rolled {value}"`

**Step 4 — Wire into MaterialApp**

-   Add `localizationsDelegates` and `supportedLocales` to `MaterialApp`
-   Replace hardcoded strings with `AppLocalizations.of(context)!.rollResult(17)`

**Step 5 — Add additional languages**

-   Create `app_es.arb`, `app_de.arb`, etc. as needed
-   Community contributions via standard ARB format