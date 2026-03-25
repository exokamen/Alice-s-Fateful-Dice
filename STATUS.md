# Code Quality Improvement Plan

## Overview
This document tracks the progress of code quality improvements for Alice's Fateful Dice.

## Steps

### Step 1: Extract duplicate roll history widgets ✅ COMPLETED
- Created generic `RollHistoryGrid<T>` in `lib/widgets/roll_history_grid.dart`
- Replaced ~300 lines of duplicate code across 3 files:
  - `lib/pages/d20_checks_page.dart`
  - `lib/pages/cocthulhu_page.dart`
  - `lib/widgets/daggerheart_displays.dart`

### Step 2: Replace magic strings with enums ✅ COMPLETED
- Created `lib/constants/enums.dart` with:
  - [x] `DieType` (d4, d6, d8, d10, d12, d20, d100)
  - [x] `DiceHolderType` (pool, jail)
  - [x] `RollMode` (normal, advantage, disadvantage) - with displayName getter
  - [x] `Ability` (6 core D&D abilities)
  - [x] `Skill` enum (18 D&D skills with parentAbility)
  - [x] `AbilityOrSkill` enum (combined display order for UI)
  - [x] `GameSystem` (dnd, coc, daggerheart, custom)
  - [x] `damageDiceOptions` constant
- Refactored files:
  - [x] `lib/state/dnd_state.dart` - uses `RollMode` enum and `AbilityOrSkill.displayOrder`
  - [x] `lib/pages/roll_ability_checks_page.dart` - uses `RollMode` and `AbilityOrSkill` enums
  - [x] `lib/widgets/roll_skill_checks_widgets.dart` - `SkillTableRow`, `FinalResultDisplay`, `DieRollButton` now use `RollMode` enum

### Step 3: Split large files ✅ COMPLETED
- Split `lib/widgets/daggerheart_displays.dart` (757 lines) into 4 focused files:
  - `daggerheart_main_display.dart` - Main `DisplayD12HopeFear` widget (~280 lines)
  - `daggerheart_roll_buttons.dart` - Roll button widgets (~110 lines)
  - `daggerheart_stats.dart` - `DaggerheartRollStatsCard` (~85 lines)
  - `daggerheart_dice_displays.dart` - `DisplayHopeD12`, `DisplayFearD12`, `DisplayAdvDisD6` (~135 lines)
- Removed unused `Last10RollsHopeFear` widget (dead code replaced by `RollHistoryGrid`)
- Updated import in `daggerheart_page.dart`

### Step 4: Add dartdoc comments ✅ COMPLETED
- Added comprehensive dartdoc to all state classes:
  - `DnDGameState` - D&D 5e dice rolling, ability checks, damage rolls
  - `CoCGameState` - Call of Cthulhu D100 percentile rolls
  - `DaggerheartGameState` - Daggerheart Hope/Fear duality dice
  - `AnyDiceState` - Custom dice roller for any game system
- Documented all public properties and methods with:
  - Class-level descriptions explaining purpose and game mechanics
  - Property documentation for state variables
  - Method documentation with parameter descriptions
- `RollHistoryGrid<T>` already had comprehensive dartdoc (added in Step 1)

### Step 5: Fix memory leaks ✅ COMPLETED
- Added `dispose()` to `DnDGameState` - disposes 72 TextEditingControllers (3 maps × 24 abilities/skills)
- Added `dispose()` to `RollDamagePageState` - disposes 3 TextEditingControllers
- Converted `AbilityExtraDiceRow` (StatelessWidget → StatefulWidget) with proper controller lifecycle
- Converted `ExtraDiceRow` (StatelessWidget → StatefulWidget) with proper controller lifecycle
- Both widgets now use `didUpdateWidget()` to sync controller text with external state changes

### Step 6: Add Android back button navigation ✅ COMPLETED
- Added `PopScope` wrapper in `_MyHomePageState.build()` in `lib/main.dart`
- Back button priority: (1) close sidebar if open → (2) navigate to WelcomePage → (3) exit app
- Uses `SystemNavigator.pop()` for clean app exit

### Step 7: Android 15 Edge-to-Edge Compatibility ✅ COMPLETED
- Updated `MainActivity.kt` to call `enableEdgeToEdge()` in `onCreate()`
- Added `androidx.activity:activity-ktx:1.9.0` dependency in `build.gradle.kts`
- Created `values-v35/styles.xml` with `android:windowOptOutEdgeToEdgeEnforcement` opt-out
- Updated `SafeArea` in `main.dart` to handle all insets (top, bottom, left, right)
- Addresses Google Play Console warnings about deprecated APIs: `setStatusBarColor`, `setNavigationBarColor`, `setNavigationBarDividerColor`

---

## Progress Log

| Date | Step | Action |
|------|------|--------|
| 2026-01-16 | 1 | Created `RollHistoryGrid<T>` generic widget |
| 2026-01-16 | 2 | Created enums.dart with DieType, DiceHolderType, RollMode, Ability, GameSystem |
| 2026-01-16 | 2 | Refactored DiceHolderCard to use DiceHolderType enum |
| 2026-01-16 | 2 | Refactored roll_damage_page.dart to use DieType enum |
| 2026-01-16 | 2 | Added Skill and AbilityOrSkill enums |
| 2026-01-16 | 2 | Refactored dnd_state.dart: maps now use AbilityOrSkill.displayOrder and RollMode enum |
| 2026-01-16 | 2 | Refactored roll_ability_checks_page.dart to use enums |
| 2026-01-16 | 2 | Refactored roll_skill_checks_widgets.dart to use RollMode enum |
| 2026-01-16 | 5 | Added dispose() to DnDGameState for 72 TextEditingControllers |
| 2026-01-16 | 5 | Added dispose() to RollDamagePageState for 3 TextEditingControllers |
| 2026-01-16 | 5 | Converted AbilityExtraDiceRow to StatefulWidget with proper controller lifecycle |
| 2026-01-16 | 5 | Converted ExtraDiceRow to StatefulWidget with proper controller lifecycle |
| 2026-01-17 | 6 | Added PopScope in main.dart for Android back button navigation |
| 2026-01-17 | 7 | Added enableEdgeToEdge() to MainActivity.kt |
| 2026-01-17 | 7 | Added androidx.activity:activity-ktx dependency |
| 2026-01-17 | 7 | Created values-v35/styles.xml with edge-to-edge opt-out |
| 2026-01-17 | 7 | Updated SafeArea in main.dart for full inset handling |
| 2026-01-17 | 3 | Split daggerheart_displays.dart into 4 focused widget files |
| 2026-01-17 | 3 | Removed dead code (Last10RollsHopeFear widget) |
| 2026-01-17 | 4 | Added dartdoc comments to DnDGameState |
| 2026-01-17 | 4 | Added dartdoc comments to CoCGameState |
| 2026-01-17 | 4 | Added dartdoc comments to DaggerheartGameState |
| 2026-01-17 | 4 | Added dartdoc comments to AnyDiceState |
| 2026-03-25 | — | Fixed dead null-aware expressions (`?? 0`) on non-nullable ints |
| 2026-03-25 | — | Fixed `= total` display missing in CurrentDamageRoll & Last10DamageRolls |
| 2026-03-25 | — | Fixed extra dice sign reading from stored value instead of mutable config |
| 2026-03-25 | — | Added Delete All Presets button with confirmation dialog |
| 2026-03-25 | — | Added `clearPresetsByType()` and `clearAllPresets()` in PersistenceService |
| 2026-03-25 | — | Added Reset-to-defaults button on all 3 preset pages |
| 2026-03-25 | — | Added `resetAbilityChecks()` to DnDGameState |
| 2026-03-25 | — | Added Firebase Crashlytics (`firebase_core`, `firebase_crashlytics`) |
| 2026-03-25 | — | Wrapped `main()` with Firebase.initializeApp + FlutterError/PlatformDispatcher error handlers |
| 2026-03-25 | — | Added try/catch + Crashlytics reporting to RiveNative.init() and PersistenceService._getJson() |
| 2026-03-25 | — | Created shared test helper (test/test_helpers.dart) with TestAssetBundle + buildTestApp() |
| 2026-03-25 | — | Refactored accessibility_test.dart to use shared test helper |
| 2026-03-25 | — | Added widget tests: 7 page tests, 2 component tests (58 total passing) |
| 2026-03-25 | — | Added integration test (integration_test/app_test.dart) for sidebar navigation + roll flow |
| 2026-03-25 | — | Added integration_test SDK dev dependency to pubspec.yaml |
