import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Helper to generate a map with all ability/skill names as keys.
Map<String, T> _createAbilityMap<T>(T Function() valueFactory) {
  return {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: valueFactory(),
  };
}

/// Manages game state for D&D 5e dice rolling.
/// 
/// This state class handles:
/// - D20 rolls with advantage/disadvantage
/// - Dice pool and jail management (visual dice selection)
/// - Ability/skill check rolls with modifiers
/// - Damage roll tracking
/// - Extra dice configurations for bonus dice
/// 
/// Uses [ChangeNotifier] to notify widgets of state changes.
class DnDGameState extends ChangeNotifier {
  PersistenceService? _persistence;

  /// Attach a persistence service and load saved state.
  void initPersistence(PersistenceService service) {
    _persistence = service;
    _loadFromStorage();
  }

  /// Counter incremented on each roll, used to trigger animations.
  int _rollCounter = 0;
  int get rollCounter => _rollCounter;

  /// Counter incremented on each ability check roll.
  int _abilityRollCounter = 0;
  int get abilityRollCounter => _abilityRollCounter;

  /// History of D20 rolls for the current die.
  var d20rolls = <RollInfo>[];
  
  /// The most recent D20 roll result.
  var currentD20roll = 0;
  
  /// First roll when rolling with advantage/disadvantage.
  int? advRoll1;
  
  /// Second roll when rolling with advantage/disadvantage.
  int? advRoll2;
  
  /// Current roll mode: true=advantage, false=disadvantage, null=normal.
  bool? showAdvantage = false;

  /// Extra dice configurations: list of DiceConfig (with add/subtract toggle).
  /// Used for adding bonus dice like Bardic Inspiration or Sneak Attack.
  var extraDiceConfigs = <DiceConfig>[];
  
  /// Results from rolling extra dice: list of (sides, rolls, total).
  var extraDiceResults = <({int sides, List<int> rolls, int total})>[];

  /// Available D20 assets for visual variety.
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
  
  /// Pool of available D20 dice the user can select from.
  final dicePool = List.generate(
    8,
    (i) => D20Die(rivAsset: d20AssetsList[i % d20AssetsList.length]),
  );

  /// The currently selected D20 die for rolling.
  var currentD20Die = D20Die();
  
  /// Dice that have been "jailed" (removed from active pool).
  final diceJail = <D20Die>[];

  /// History of damage rolls (last 10).
  var last10DamageRolls = <RollDnDDamage>[];
  
  /// The most recent damage roll result.
  RollDnDDamage? currentDamageRoll;

  /// Roll results for each ability/skill check.
  /// Key is the ability/skill display name, value contains rolls, mode, and extra dice.
  final Map<String, ({List<int?> rolls, RollMode mode, List<int>? extraDiceTotals, int? extraDiceSum})?> abilityRollResults = {
    for (var item in AbilityOrSkill.displayOrder)
      item.displayName: (rolls: <int?>[], mode: RollMode.normal, extraDiceTotals: null, extraDiceSum: null),
  };

  /// Proficiency bonus controllers for each ability/skill.
  final Map<String, TextEditingController> abilityProficiency = 
      _createAbilityMap(() => TextEditingController());

  /// Ability modifier controllers for each ability/skill.
  final Map<String, TextEditingController> abilityControllers = 
      _createAbilityMap(() => TextEditingController());

  /// Other bonus controllers for each ability/skill.
  final Map<String, TextEditingController> otherBonusControllers = 
      _createAbilityMap(() => TextEditingController());

  /// Roll mode (normal/advantage/disadvantage) for each ability check.
  final Map<String, RollMode> rollModes = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: RollMode.normal,
  };

  /// Extra dice configurations per ability (e.g., Guidance, Bardic Inspiration).
  final Map<String, List<DiceConfig>> abilityExtraDiceConfigs = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: [],
  };
  
  /// Results from rolling extra dice for each ability.
  final Map<String, List<({int sides, List<int> rolls, int total})>> abilityExtraDiceResults = {
    for (var item in AbilityOrSkill.displayOrder) item.displayName: [],
  };

  /// Extra dice configs specific to damage rolls.
  var damageExtraDiceConfigs = <DiceConfig>[];

  // ========== Methods ==========

  /// Moves a die to the jail, removing it from the active pool.
  /// Resets all roll state when a die is jailed.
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

  /// Handles tapping a die in either the pool or jail holder.
  /// 
  /// If [holderType] is [DiceHolderType.jail], moves the die back to the pool.
  /// If [holderType] is [DiceHolderType.pool], swaps it with the current die.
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

  /// Rolls the D20 normally (single die, no advantage/disadvantage).
  /// Also rolls any configured extra dice.
  void rollD20Normal() {
    _rollCounter++;
    currentD20roll = currentD20Die.roll();
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    final extraDetails = extraDiceResults.map((r) => DiceResult(sides: r.sides, rolls: r.rolls, total: r.total)).toList();
    d20rolls.add(RollInfo(currentD20roll, null, 
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum,
      extraDiceDetails: extraDetails.isEmpty ? null : extraDetails));
    showAdvantage = null; // null for normal roll
    advRoll1 = null;
    advRoll2 = null;
    notifyListeners();
  }

  /// Rolls the D20 with advantage (roll twice, take higher).
  /// Also rolls any configured extra dice.
  void rollD20WithAdvantage() {
    _rollCounter++;
    advRoll1 = currentD20Die.roll();
    advRoll2 = currentD20Die.roll();
    currentD20roll = max(advRoll1!, advRoll2!);
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    final extraDetails = extraDiceResults.map((r) => DiceResult(sides: r.sides, rolls: r.rolls, total: r.total)).toList();
    d20rolls.add(RollInfo(currentD20roll, true, roll1: advRoll1, roll2: advRoll2, chosen: currentD20roll,
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum,
      extraDiceDetails: extraDetails.isEmpty ? null : extraDetails));
    showAdvantage = true; // true for advantage
    notifyListeners();  
  }

  /// Rolls the D20 with disadvantage (roll twice, take lower).
  /// Also rolls any configured extra dice.
  void rollD20WithDisadvantage() {
    _rollCounter++;
    advRoll1 = currentD20Die.roll();
    advRoll2 = currentD20Die.roll();
    currentD20roll = min(advRoll1!, advRoll2!);
    _rollExtraDice();
    final extraTotals = extraDiceResults.map((r) => r.total).toList();
    final extraSum = extraTotals.isEmpty ? null : extraTotals.fold(0, (a, b) => a + b);
    final extraDetails = extraDiceResults.map((r) => DiceResult(sides: r.sides, rolls: r.rolls, total: r.total)).toList();
    d20rolls.add(RollInfo(currentD20roll, false, roll1: advRoll1, roll2: advRoll2, chosen: currentD20roll,
      extraDiceTotals: extraTotals.isEmpty ? null : extraTotals,
      extraDiceSum: extraSum,
      extraDiceDetails: extraDetails.isEmpty ? null : extraDetails));
    showAdvantage = false; // false for disadvantage
    notifyListeners();
  }

  /// Adds a new extra die configuration (defaults to 1d4).
  void addExtraDie() {
    extraDiceConfigs.add(const DiceConfig(count: 1, sides: 4, isAddition: true));
    notifyListeners();
  }

  /// Updates an extra die's count or sides at the given [index].
  void updateExtraDie(int index, {int? count, int? sides, bool? isAddition}) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      final current = extraDiceConfigs[index];
      final updated = current.copyWith(
        count: count,
        sides: sides,
        isAddition: isAddition,
      );
      extraDiceConfigs[index] = updated;
      // If sides or count changed, clear the result for this die
      if ((count != null && count != current.count) || (sides != null && sides != current.sides)) {
        if (index < extraDiceResults.length) {
          extraDiceResults.removeAt(index);
        }
      }
      notifyListeners();
    }
  }

  /// Removes an extra die configuration at the given [index].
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

  /// Adds a new damage-specific extra die (defaults to 1d4).
  void addDamageExtraDie() {
    damageExtraDiceConfigs.add(const DiceConfig(count: 1, sides: 4, isAddition: true));
    notifyListeners();
  }

  void updateDamageExtraDie(int index, {int? count, int? sides, bool? isAddition}) {
    if (index >= 0 && index < damageExtraDiceConfigs.length) {
      final current = damageExtraDiceConfigs[index];
      final updated = current.copyWith(
        count: count,
        sides: sides,
        isAddition: isAddition,
      );
      damageExtraDiceConfigs[index] = updated;
      // If sides or count changed, clear the result for this die
      if ((count != null && count != current.count) || (sides != null && sides != current.sides)) {
        if (currentDamageRoll != null && index < currentDamageRoll!.extraDiceResults.length) {
          currentDamageRoll!.extraDiceResults.removeAt(index);
        }
      }
      notifyListeners();
    }
  }

  void removeDamageExtraDie(int index) {
    if (index >= 0 && index < damageExtraDiceConfigs.length) {
      damageExtraDiceConfigs.removeAt(index);
      notifyListeners();
    }
  }

  void clearDamageExtraDice() {
    damageExtraDiceConfigs.clear();
    notifyListeners();
  }

  /// Resets all ability check fields to their default values (0 / Normal / no extras).
  void resetAbilityChecks() {
    for (final c in abilityControllers.values) { c.text = '0'; }
    for (final c in abilityProficiency.values) { c.text = '0'; }
    for (final c in otherBonusControllers.values) { c.text = '0'; }
    for (final key in rollModes.keys) { rollModes[key] = RollMode.normal; }
    for (final key in abilityExtraDiceConfigs.keys) { abilityExtraDiceConfigs[key] = []; }
    abilityRollResults.clear();
    notifyListeners();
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

  /// Rolls an ability/skill check with the specified [mode].
  /// 
  /// [abilityName] is the display name of the ability or skill.
  /// [mode] determines if it's a normal roll, advantage, or disadvantage.
  /// Also rolls any extra dice configured for this ability.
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
    _abilityRollCounter++;
    notifyListeners();
  }

  /// Updates the roll mode for an ability check.
  void updateAbilityCheckRollMode(String abilityName, RollMode mode) {
    rollModes[abilityName] = mode;
    notifyListeners();
  }

  /// Adds an extra die for a specific ability check.
  void addAbilityExtraDie(String abilityName) {
    abilityExtraDiceConfigs[abilityName]?.add(const DiceConfig(count: 1, sides: 4, isAddition: true));
    notifyListeners();
  }

  void updateAbilityExtraDie(String abilityName, int index, {int? count, int? sides, bool? isAddition}) {
    final configs = abilityExtraDiceConfigs[abilityName];
    final results = abilityExtraDiceResults[abilityName];
    if (configs != null && index >= 0 && index < configs.length) {
      final current = configs[index];
      final updated = current.copyWith(
        count: count,
        sides: sides,
        isAddition: isAddition,
      );
      configs[index] = updated;
      // If sides or count changed, clear the result for this die
      if (((count != null && count != current.count) || (sides != null && sides != current.sides)) && results != null && index < results.length) {
        results.removeAt(index);
      }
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
      results.add((sides: config.sides, rolls: rolls, total: config.isAddition ? total : -total));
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

  // ========== Presets ==========

  /// Build a character preset from current ability check configuration.
  RollPreset buildCharacterPreset(String name) {
    return RollPreset.dndCharacter(
      name: name,
      abilityModifiers: abilityControllers.map((k, v) => MapEntry(k, v.text)),
      proficiencyBonuses: abilityProficiency.map((k, v) => MapEntry(k, v.text)),
      otherBonuses: otherBonusControllers.map((k, v) => MapEntry(k, v.text)),
      rollModes: rollModes.map((k, v) => MapEntry(k, v.displayName)),
      abilityExtraDiceConfigs: abilityExtraDiceConfigs.map(
        (k, v) => MapEntry(k, v.map((c) => {'count': c.count, 'sides': c.sides}).toList()),
      ),
    );
  }

  /// Apply a character preset to the ability check state.
  void loadCharacterPreset(RollPreset preset) {
    final config = preset.config;

    final mods = (config['abilityModifiers'] as Map?)?.cast<String, String>() ?? {};
    for (final entry in mods.entries) {
      abilityControllers[entry.key]?.text = entry.value;
    }

    final profs = (config['proficiencyBonuses'] as Map?)?.cast<String, String>() ?? {};
    for (final entry in profs.entries) {
      abilityProficiency[entry.key]?.text = entry.value;
    }

    final bonuses = (config['otherBonuses'] as Map?)?.cast<String, String>() ?? {};
    for (final entry in bonuses.entries) {
      otherBonusControllers[entry.key]?.text = entry.value;
    }

    final modes = (config['rollModes'] as Map?)?.cast<String, String>() ?? {};
    for (final entry in modes.entries) {
      rollModes[entry.key] = RollMode.fromString(entry.value);
    }

    final extras = (config['abilityExtraDiceConfigs'] as Map?)?.cast<String, List>() ?? {};
    for (final entry in extras.entries) {
      abilityExtraDiceConfigs[entry.key] = (entry.value).map((e) => e is DiceConfig ? e : DiceConfig.fromJson(e as Map<String, dynamic>)).toList();
    }

    // Clear roll results since config changed
    abilityRollResults.clear();
    notifyListeners();
  }

  // ========== Persistence ==========

  void _save() {
    final p = _persistence;
    if (p == null) return;

    // Resolve current die asset index
    final currentAsset = currentD20Die.rivAsset;
    final currentIndex = d20AssetsList.indexOf(currentAsset);

    p.saveDnDState(
      d20rolls: d20rolls.length > 20 ? d20rolls.sublist(d20rolls.length - 20) : d20rolls,
      currentDieAssetIndex: currentIndex >= 0 ? currentIndex : 0,
      jailAssetIndices: diceJail.map((d) => d20AssetsList.indexOf(d.rivAsset)).where((i) => i >= 0).toList(),
      abilityValues: abilityControllers.map((k, v) => MapEntry(k, v.text)),
      proficiencyValues: abilityProficiency.map((k, v) => MapEntry(k, v.text)),
      otherBonusValues: otherBonusControllers.map((k, v) => MapEntry(k, v.text)),
      extraDiceConfigs: extraDiceConfigs,
      damageExtraDiceConfigs: damageExtraDiceConfigs,
      damageRolls: last10DamageRolls,
      rollModes: rollModes.map((k, v) => MapEntry(k, v.displayName)),
      abilityExtraDiceConfigs: abilityExtraDiceConfigs,
    );
  }

  void _loadFromStorage() {
    final data = _persistence?.loadDnDState();
    if (data == null) return;

    d20rolls = data['d20rolls'] as List<RollInfo>;

    final dieIndex = data['currentDieIndex'] as int;
    if (dieIndex >= 0 && dieIndex < d20AssetsList.length) {
      // Remove the die at dieIndex from pool and set as current
      final asset = d20AssetsList[dieIndex];
      currentD20Die = D20Die(rivAsset: asset);
      dicePool.removeWhere((d) => d.rivAsset == asset);
    }

    final jailIndices = data['jailIndices'] as List<int>;
    for (final idx in jailIndices) {
      if (idx >= 0 && idx < d20AssetsList.length) {
        final asset = d20AssetsList[idx];
        final die = dicePool.where((d) => d.rivAsset == asset).firstOrNull;
        if (die != null) {
          dicePool.remove(die);
          diceJail.add(die);
        }
      }
    }

    final abilityValues = data['abilityValues'] as Map<String, String>;
    for (final entry in abilityValues.entries) {
      abilityControllers[entry.key]?.text = entry.value;
    }

    final profValues = data['proficiencyValues'] as Map<String, String>;
    for (final entry in profValues.entries) {
      abilityProficiency[entry.key]?.text = entry.value;
    }

    final bonusValues = data['otherBonusValues'] as Map<String, String>;
    for (final entry in bonusValues.entries) {
      otherBonusControllers[entry.key]?.text = entry.value;
    }

    extraDiceConfigs = (data['extraDiceConfigs'] as List).map((e) => e is DiceConfig ? e : DiceConfig.fromJson(e as Map<String, dynamic>)).toList();
    damageExtraDiceConfigs = (data['damageExtraDiceConfigs'] as List).map((e) => e is DiceConfig ? e : DiceConfig.fromJson(e as Map<String, dynamic>)).toList();
    last10DamageRolls = data['damageRolls'] as List<RollDnDDamage>;

    final savedModes = data['rollModes'] as Map<String, String>;
    for (final entry in savedModes.entries) {
      rollModes[entry.key] = RollMode.fromString(entry.value);
    }

    final savedAbilityExtras = data['abilityExtraDiceConfigs'] as Map<String, dynamic>;
    for (final entry in savedAbilityExtras.entries) {
      abilityExtraDiceConfigs[entry.key] = (entry.value as List).map((e) => e is DiceConfig ? e : DiceConfig.fromJson(e as Map<String, dynamic>)).toList();
    }

    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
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