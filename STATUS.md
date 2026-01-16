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

### Step 3: Split large files ⏳ PENDING
- Target: `lib/widgets/daggerheart_displays.dart` (801 lines)
- Split into smaller, focused widget files

### Step 4: Add dartdoc comments ⏳ PENDING
- Document public APIs in state classes and key widgets

### Step 5: Fix memory leaks ✅ COMPLETED
- Added `dispose()` to `DnDGameState` - disposes 72 TextEditingControllers (3 maps × 24 abilities/skills)
- Added `dispose()` to `RollDamagePageState` - disposes 3 TextEditingControllers
- Converted `AbilityExtraDiceRow` (StatelessWidget → StatefulWidget) with proper controller lifecycle
- Converted `ExtraDiceRow` (StatelessWidget → StatefulWidget) with proper controller lifecycle
- Both widgets now use `didUpdateWidget()` to sync controller text with external state changes

### Step 6: Add Android back button navigation ⏳ PENDING
- Android hardware/gesture back button should navigate within the app
- Use `PopScope` or `WillPopScope` to intercept back button
- Navigate to Welcome page or previous page instead of exiting app

---

## Progress Log

| Date | Step | Action |
|------|------|--------|
| 2025-01-16 | 1 | Created `RollHistoryGrid<T>` generic widget |
| 2025-01-16 | 2 | Created enums.dart with DieType, DiceHolderType, RollMode, Ability, GameSystem |
| 2025-01-16 | 2 | Refactored DiceHolderCard to use DiceHolderType enum |
| 2025-01-16 | 2 | Refactored roll_damage_page.dart to use DieType enum |
| 2025-01-16 | 2 | Added Skill and AbilityOrSkill enums |
| 2025-01-16 | 2 | Refactored dnd_state.dart: maps now use AbilityOrSkill.displayOrder and RollMode enum |
| 2025-01-16 | 2 | Refactored roll_ability_checks_page.dart to use enums |
| 2025-01-16 | 2 | Refactored roll_skill_checks_widgets.dart to use RollMode enum |
| 2025-01-16 | 5 | Added dispose() to DnDGameState for 72 TextEditingControllers |
| 2025-01-16 | 5 | Added dispose() to RollDamagePageState for 3 TextEditingControllers |
| 2025-01-16 | 5 | Converted AbilityExtraDiceRow to StatefulWidget with proper controller lifecycle |
| 2025-01-16 | 5 | Converted ExtraDiceRow to StatefulWidget with proper controller lifecycle |
