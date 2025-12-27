import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:alices_fateful_dice/pages/roll_ability_checks_page.dart';
import 'package:flutter/material.dart';
import 'dart:math';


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
  // Map of skill name to whether it is checked for advantage. The mode here is a record, not a setting. 
  final Map<String, ({List<int?> rolls, String mode, List<int>? extraDiceTotals, int? extraDiceSum})?> abilityRollResults = {
    "Strength": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),    
    "Dexterity": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Constitution": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Intelligence": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Wisdom": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Charisma": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Acrobatics": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Animal Handling": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Arcana": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Athletics": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Deception": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "History": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Insight": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Intimidation": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Investigation": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Medicine": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Nature": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Perception": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Performance": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
    "Persuasion": (rolls: <int?>[], mode: "Normal", extraDiceTotals: null, extraDiceSum: null),
  };

  // Use a Map to store ability proficiency state for each ability
  final Map<String, TextEditingController> abilityProficiency = {
    "Strength": TextEditingController(),
    "Athletics": TextEditingController(),
    "Dexterity": TextEditingController(),
    "Acrobatics": TextEditingController(),
    "Sleight of Hand": TextEditingController(),
    "Stealth": TextEditingController(),
    "Intelligence": TextEditingController(),
    "Arcana": TextEditingController(),
    "History": TextEditingController(),
    "Investigation": TextEditingController(),
    "Nature": TextEditingController(),
    "Religion": TextEditingController(),
    "Wisdom": TextEditingController(),
    "Animal Handling": TextEditingController(),
    "Insight": TextEditingController(),
    "Medicine": TextEditingController(),
    "Perception": TextEditingController(),
    "Survival": TextEditingController(),
    "Charisma": TextEditingController(),
    "Deception": TextEditingController(),
    "Intimidation": TextEditingController(),
    "Performance": TextEditingController(),
    "Persuasion": TextEditingController(),
  };

  // Also store controllers/values for each skill
  final Map<String, TextEditingController> abilityControllers = {
    "Strength": TextEditingController(),
    "Athletics": TextEditingController(),
    "Dexterity": TextEditingController(),
    "Acrobatics": TextEditingController(),
    "Sleight of Hand": TextEditingController(),
    "Stealth": TextEditingController(),
    "Intelligence": TextEditingController(),
    "Arcana": TextEditingController(),
    "History": TextEditingController(),
    "Investigation": TextEditingController(),
    "Nature": TextEditingController(),
    "Religion": TextEditingController(),
    "Wisdom": TextEditingController(),
    "Animal Handling": TextEditingController(),
    "Insight": TextEditingController(),
    "Medicine": TextEditingController(),
    "Perception": TextEditingController(),
    "Survival": TextEditingController(),
    "Charisma": TextEditingController(),
    "Deception": TextEditingController(),
    "Intimidation": TextEditingController(),
    "Performance": TextEditingController(),
    "Persuasion": TextEditingController(),
  };

  // Also store other bonuses for each ability
  final Map<String, TextEditingController> otherBonusControllers = {
    "Strength": TextEditingController(),
    "Athletics": TextEditingController(),
    "Dexterity": TextEditingController(),
    "Acrobatics": TextEditingController(),
    "Sleight of Hand": TextEditingController(),
    "Stealth": TextEditingController(),
    "Intelligence": TextEditingController(),
    "Arcana": TextEditingController(),
    "History": TextEditingController(),
    "Investigation": TextEditingController(),
    "Nature": TextEditingController(),
    "Religion": TextEditingController(),
    "Wisdom": TextEditingController(),
    "Animal Handling": TextEditingController(),
    "Insight": TextEditingController(),
    "Medicine": TextEditingController(),
    "Perception": TextEditingController(),
    "Survival": TextEditingController(),
    "Charisma": TextEditingController(),
    "Deception": TextEditingController(),
    "Intimidation": TextEditingController(),
    "Performance": TextEditingController(),
    "Persuasion": TextEditingController(),
  };

  // advantage/disadvantage/normal mode for each ability check
  final Map<String, String> rollModes = {
    for (var ability in RollAbilityChecksPage.abilityNames) ability: "Normal",
  };

  // Extra dice per ability check: ability name -> list of {count, sides} pairs
  final Map<String, List<({int count, int sides})>> abilityExtraDiceConfigs = {
    for (var ability in RollAbilityChecksPage.abilityNames) ability: [],
  };
  // Results from the last roll of extra dice per ability
  final Map<String, List<({int sides, List<int> rolls, int total})>> abilityExtraDiceResults = {
    for (var ability in RollAbilityChecksPage.abilityNames) ability: [],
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

  void onTapDieInHolder(D20Die die, String holderLabel) {
    if (holderLabel == "Dice Jail") {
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

  void rollAbilityCheck(String abilityName, String mode) { 
    // Roll extra dice first
    final extraResults = _rollAbilityExtraDice(abilityName);
    final extraTotals = extraResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    
    // Remembers both rolls and the mode.  
    if (mode == "Advantage") {
      var roll1 = D20Die().roll();
      var roll2 = D20Die().roll();
      var chosen = max(roll1, roll2);
      abilityRollResults[abilityName] = (
          rolls: <int?>[roll1, roll2, chosen],
          mode: "Advantage",
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );
    } else if (mode == "Disadvantage") {
      var roll1 = D20Die().roll();
      var roll2 = D20Die().roll();
      var chosen = min(roll1, roll2);
      abilityRollResults[abilityName] = (
          rolls: <int?>[roll1, roll2, chosen],
          mode: "Disadvantage",
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );    
    } else { // Normal
      abilityRollResults[abilityName] = (
          rolls: <int> [D20Die().roll()],
          mode: "Normal",
          extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
          extraDiceSum: extraSum,
      );
    }
    notifyListeners();
  }

  void updateAbilityCheckRollMode(String abilityName, String mode) {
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

}