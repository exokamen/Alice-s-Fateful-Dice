import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Helper to generate a map with all ability/skill names as keys
Map<String, T> _createAbilityMap<T>(T Function() valueFactory) {
  return {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: valueFactory(),
  };
}


class DnDGameState extends ChangeNotifier {
  // DnD specific variables: 
  var d20rolls = <RollInfo>[];
  var currentD20roll = 0;
  int? advRoll1;
  int? advRoll2;
  bool? showAdvantage = false; // true for advantage, false for disadvantage, null for normal

  // Extra dice configuration: list of {count, sides} pairs
  var extraDiceConfigs = <({int count, int sides})>[];
  // Results from the last roll of extra dice: list of {sides, rolls, total}
  var extraDiceResults = <({int sides, List<int> rolls, int total})>[];

  // A list of d20 assets to choose from
  static const d20AssetsList = [
    'assets/d20_black.riv',
    'assets/d20_blue.riv',
    'assets/d20_green.riv',
    'assets/d20_amber.riv',
    'assets/d20_ruby.riv',
    'assets/d20_white.riv',
    'assets/d20_yellow.riv',
    'assets/d20_pink.riv',
  ];
  
  final dicePool = List.generate(
    8,
    (i) => D20Die(rivAsset: d20AssetsList[i % d20AssetsList.length]),
  );

  var currentD20Die = D20Die();
  // A list of dice that have been "jailed" (removed from the pool)
  final diceJail = <D20Die>[];

  // DnD Damage Roll specific
  var last10DamageRolls = <RollDnDDamage>[];
  RollDnDDamage? currentDamageRoll;

  // DnD skill checks specific
  // Map of skill name to roll results. The mode here is a record, not a setting. 
  final Map<String, ({List<int?> rolls, RollMode mode, List<int>? extraDiceTotals, int? extraDiceSum})?> abilityRollResults = {
    for (var item in AbilityOrSkill.displayOrder)
      item.displayName: (rolls: <int?>[], mode: RollMode.normal, extraDiceTotals: null, extraDiceSum: null),
  };

  // Use a Map to store ability proficiency state for each ability
  final Map<String, TextEditingController> abilityProficiency = 
      _createAbilityMap(() => TextEditingController());

  // Also store controllers/values for each skill
  final Map<String, TextEditingController> abilityControllers = 
      _createAbilityMap(() => TextEditingController());

  // Also store other bonuses for each ability
  final Map<String, TextEditingController> otherBonusControllers = 
      _createAbilityMap(() => TextEditingController());

  // advantage/disadvantage/normal mode for each ability check
  final Map<String, RollMode> rollModes = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: RollMode.normal,
  };

  // Extra dice per ability check: ability name -> list of {count, sides} pairs
  final Map<String, List<({int count, int sides})>> abilityExtraDiceConfigs = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: [],
  };
  // Results from the last roll of extra dice per ability
  final Map<String, List<({int sides, List<int> rolls, int total})>> abilityExtraDiceResults = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: [],
  };

  // Damage roll extra dice (separate from ability check extra dice)
  var damageExtraDiceConfigs = <({int count, int sides})>[];

  // ========== Methods ==========

  void jailDie(D20Die die) {
    diceJail.add(die);
    // Reset roll state when jailing a die
    d20rolls = [];
    currentD20roll = 0;
    advRoll1 = null;
    advRoll2 = null;
    showAdvantage = null;
    notifyListeners();
  }

  void onTapDieInHolder(D20Die die, DiceHolderType holderType) {
    if (holderType == DiceHolderType.jail) {
      // Move die from jail to pool
      diceJail.remove(die);
      dicePool.add(die);
    } else {
      // Move die from pool to current and move current to pool
      dicePool.add(currentD20Die);
      currentD20Die = die;
      dicePool.remove(die);
      currentD20roll = 0; // reset current roll
      d20rolls = []; // reset rolls when a die is changed
      advRoll1 = null;
      advRoll2 = null;
      showAdvantage = null; // reset advantage/disadvantage state
    }
    notifyListeners();
  }

  void rollD20Normal() {
    currentD20roll = currentD20Die.roll();
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    d20rolls.add(RollInfo(currentD20roll, null, 
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum));
    showAdvantage = null; // null for normal roll
    advRoll1 = null;
    advRoll2 = null;
    notifyListeners();
  }

  void rollD20WithAdvantage() {
    advRoll1 = currentD20Die.roll();
    advRoll2 = currentD20Die.roll();
    currentD20roll = max(advRoll1!, advRoll2!);
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    d20rolls.add(RollInfo(currentD20roll, true, roll1: advRoll1, roll2: advRoll2, chosen: currentD20roll,
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum));
    showAdvantage = true; // true for advantage
    notifyListeners();  
  }

  void rollD20WithDisadvantage() {
    advRoll1 = currentD20Die.roll();
    advRoll2 = currentD20Die.roll();
    currentD20roll = min(advRoll1!, advRoll2!);
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    d20rolls.add(RollInfo(currentD20roll, false, roll1: advRoll1, roll2: advRoll2, chosen: currentD20roll,
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum));
    showAdvantage = false; // false for disadvantage
    notifyListeners();
  }

  // Extra dice methods
  void addExtraDie() {
    extraDiceConfigs.add((count: 1, sides: 4));
    notifyListeners();
  }

  void updateExtraDie(int index, {int? count, int? sides}) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      final current = extraDiceConfigs[index];
      extraDiceConfigs[index] = (
        count: count ?? current.count,
        sides: sides ?? current.sides,
      );
      notifyListeners();
    }
  }

  void removeExtraDie(int index) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      extraDiceConfigs.removeAt(index);
      // Also remove result if it exists
      if (index < extraDiceResults.length) {
        extraDiceResults.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Damage-specific extra dice methods
  void addDamageExtraDie() {
    damageExtraDiceConfigs.add((count: 1, sides: 4));
    notifyListeners();
  }

  void updateDamageExtraDie(int index, {int? count, int? sides}) {
    if (index >= 0 && index < damageExtraDiceConfigs.length) {
      final current = damageExtraDiceConfigs[index];
      damageExtraDiceConfigs[index] = (
        count: count ?? current.count,
        sides: sides ?? current.sides,
      );
      notifyListeners();
    }
  }

  void removeDamageExtraDie(int index) {
    if (index >= 0 && index < damageExtraDiceConfigs.length) {
      damageExtraDiceConfigs.removeAt(index);
      notifyListeners();
    }
  }

  void _rollExtraDice() {
    extraDiceResults = [];
    final rng = Random();
    for (final config in extraDiceConfigs) {
      final rolls = <int>[];
      for (int i = 0; i < config.count; i++) {
        rolls.add(rng.nextInt(config.sides) + 1);
      }
      final total = rolls.fold(0, (sum, roll) => sum + roll);
      extraDiceResults.add((sides: config.sides, rolls: rolls, total: total));
    }
  }

  void rollAbilityCheck(String abilityName, RollMode mode) { 
    // Roll extra dice first
    final extraResults = _rollAbilityExtraDice(abilityName);
    final extraTotals = extraResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    
    // Remembers both rolls and the mode.  
    if (mode == RollMode.advantage) {
      var roll1 = D20Die().roll();
      var roll2 = D20Die().roll();
      var chosen = max(roll1, roll2);
      abilityRollResults[abilityName] = (
          rolls: <int?>[roll1, roll2, chosen],
          mode: RollMode.advantage,
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );
    } else if (mode == RollMode.disadvantage) {
      var roll1 = D20Die().roll();
      var roll2 = D20Die().roll();
      var chosen = min(roll1, roll2);
      abilityRollResults[abilityName] = (
          rolls: <int?>[roll1, roll2, chosen],
          mode: RollMode.disadvantage,
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );    
    } else { // Normal
      abilityRollResults[abilityName] = (
          rolls: <int> [D20Die().roll()],
          mode: RollMode.normal,
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );
    }
    notifyListeners();
  }

  void updateAbilityCheckRollMode(String abilityName, RollMode mode) {
    rollModes[abilityName] = mode;
    notifyListeners();
  }

  // Ability extra dice methods
  void addAbilityExtraDie(String abilityName) {
    abilityExtraDiceConfigs[abilityName]?.add((count: 1, sides: 4));
    notifyListeners();
  }

  void updateAbilityExtraDie(String abilityName, int index, {int? count, int? sides}) {
    final configs = abilityExtraDiceConfigs[abilityName];
    if (configs != null && index >= 0 && index < configs.length) {
      final current = configs[index];
      configs[index] = (
        count: count ?? current.count,
        sides: sides ?? current.sides,
      );
      notifyListeners();
    }
  }

  void removeAbilityExtraDie(String abilityName, int index) {
    final configs = abilityExtraDiceConfigs[abilityName];
    final results = abilityExtraDiceResults[abilityName];
    if (configs != null && index >= 0 && index < configs.length) {
      configs.removeAt(index);
      if (results != null && index < results.length) {
        results.removeAt(index);
      }
      notifyListeners();
    }
  }

  List<({int sides, List<int> rolls, int total})> _rollAbilityExtraDice(String abilityName) {
    final configs = abilityExtraDiceConfigs[abilityName] ?? [];
    final results = <({int sides, List<int> rolls, int total})>[];
    final rng = Random();
    for (final config in configs) {
      final rolls = <int>[];
      for (int i = 0; i < config.count; i++) {
        rolls.add(rng.nextInt(config.sides) + 1);
      }
      final total = rolls.fold(0, (sum, roll) => sum + roll);
      results.add((sides: config.sides, rolls: rolls, total: total));
    }
    abilityExtraDiceResults[abilityName] = results;
    return results;
  }

  void setCurrentDamageRoll(RollDnDDamage roll) {
    currentDamageRoll = roll;
    notifyListeners();
  }

  void addDamageRoll(RollDnDDamage roll) {
    last10DamageRolls.add(roll);
    if (last10DamageRolls.length > 11) {
      last10DamageRolls.removeAt(0); // keep only the last 10 rolls
    }
    notifyListeners();
  }

  @override
  void dispose() {
    // Dispose all TextEditingControllers to prevent memory leaks
    for (final controller in abilityProficiency.values) {
      controller.dispose();
    }
    for (final controller in abilityControllers.values) {
      controller.dispose();
    }
    for (final controller in otherBonusControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}