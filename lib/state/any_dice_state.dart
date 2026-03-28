import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Manages state for the "Any Dice" custom dice roller.
/// 
/// This state class allows users to:
/// - Configure any number of dice with custom sides
/// - Roll all dice together or individually
/// - Track roll history (last 10 rolls)
/// 
/// Useful for games with non-standard dice or complex dice pools.
/// 
/// Uses [ChangeNotifier] to notify widgets of state changes.
class AnyDiceState extends ChangeNotifier {
  PersistenceService? _persistence;

  /// Attach a persistence service and load saved state.
  void initPersistence(PersistenceService service) {
    _persistence = service;
    _loadFromStorage();
  }

  /// Dice configurations: list of DiceConfig (count, sides, isAddition).
  /// Example: [DiceConfig(count: 2, sides: 6), ...]
  var extraDiceConfigs = <DiceConfig>[];
  
  /// Results from the last roll: list of (sides, rolls, total).
  var extraDiceResults = <({int sides, List<int> rolls, int total})>[];

  /// Counter incremented on each roll, used to trigger animations.
  int _rollCounter = 0;
  int get rollCounter => _rollCounter;

  /// Grand total of all dice combined.
  int? totalResult;

  /// History of rolls (last 10), each containing total and individual dice results.
  var rollHistory = <({int total, List<({int sides, List<int> rolls, int total})> diceResults})>[];

  /// Adds a new die configuration (defaults to 1d6, addition).
  void addExtraDie() {
    extraDiceConfigs.add(const DiceConfig(count: 1, sides: 6, isAddition: true));
    notifyListeners();
  }

  /// Updates a die's count, sides, or isAddition at the given [index].
  void updateExtraDie(int index, {int? count, int? sides, bool? isAddition}) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      final current = extraDiceConfigs[index];
      extraDiceConfigs[index] = current.copyWith(
        count: count,
        sides: sides,
        isAddition: isAddition,
      );
      notifyListeners();
    }
  }

  /// Removes a die configuration at the given [index].
  void removeExtraDie(int index) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      extraDiceConfigs.removeAt(index);
      if (index < extraDiceResults.length) {
        extraDiceResults.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Rolls all configured dice and updates results.
  /// Adds the roll to history (keeps last 10).
  void rollAllDice() {
    if (extraDiceConfigs.isEmpty) return;
    _rollCounter++;

    final random = Random();
    extraDiceResults.clear();
    int grandTotal = 0;

    for (final config in extraDiceConfigs) {
      final rolls = List.generate(config.count, (_) => random.nextInt(config.sides) + 1);
      final total = rolls.fold<int>(0, (sum, roll) => sum + roll);
      extraDiceResults.add((sides: config.sides, rolls: rolls, total: total));
      if (config.isAddition) {
        grandTotal += total;
      } else {
        grandTotal -= total;
      }
    }

    totalResult = grandTotal;

    // Add to history (keep last 10)
    rollHistory.insert(0, (total: grandTotal, diceResults: List.from(extraDiceResults)));
    if (rollHistory.length > 10) {
      rollHistory.removeLast();
    }

    notifyListeners();
  }

  // Recalculate the grand total from all dice results
  void _updateTotalResult() {
    totalResult = extraDiceResults.fold<int>(0, (sum, result) => sum + result.total);
  }

  /// Rolls a single die at the given [index].
  /// Updates the result for that die and recalculates the total.
  void rollSingleDie(int index) {
    if (index < 0 || index >= extraDiceConfigs.length) return;
    _rollCounter++;

    final random = Random();
    final config = extraDiceConfigs[index];
    final rolls = List.generate(config.count, (_) => random.nextInt(config.sides) + 1);
    final total = rolls.fold<int>(0, (sum, roll) => sum + roll);

    // Update or add the result at the specific index
    final result = (sides: config.sides, rolls: rolls, total: total);
    if (index < extraDiceResults.length) {
      extraDiceResults[index] = result;
    } else {
      // Pad with empty results if needed
      while (extraDiceResults.length < index) {
        extraDiceResults.add((sides: 6, rolls: [], total: 0));
      }
      extraDiceResults.add(result);
    }

    // Recalculate the grand total from all dice
    _updateTotalResult();

    // Add to history as a single die roll
    rollHistory.insert(0, (total: total, diceResults: [result]));
    if (rollHistory.length > 10) {
      rollHistory.removeLast();
    }

    notifyListeners();
  }

  /// Clears all dice configurations and results.
  void clearAllDice() {
    extraDiceConfigs.clear();
    extraDiceResults.clear();
    totalResult = null;
    notifyListeners();
  }

  /// Build a custom dice preset from current configuration.
  RollPreset buildCustomDicePreset(String name) {
    return RollPreset.customDice(
      name: name,
      diceConfigs: extraDiceConfigs.map((c) => c.toJson()).toList(),
    );
  }

  /// Apply a custom dice preset.
  void loadDicePreset(RollPreset preset) {
    final configs = (preset.config['diceConfigs'] as List?) ?? [];
    extraDiceConfigs.clear();
    extraDiceResults.clear();
    totalResult = null;
    for (final c in configs) {
      final m = c as Map<String, dynamic>;
      extraDiceConfigs.add(DiceConfig.fromJson(m));
    }
    notifyListeners();
  }

  /// Clears the roll history.
  void clearHistory() {
    rollHistory.clear();
    notifyListeners();
  }

  // ========== Persistence ==========

  void _save() {
    final p = _persistence;
    if (p == null) return;
    p.saveAnyDiceState(
      configs: extraDiceConfigs,
      history: rollHistory.length > 10 ? rollHistory.sublist(0, 10) : rollHistory,
    );
  }

  void _loadFromStorage() {
    final data = _persistence?.loadAnyDiceState();
    if (data == null) return;

    try {
      extraDiceConfigs = (data['configs'] as List?)?.cast<DiceConfig>() ?? [];
      rollHistory = (data['history'] as List?)?.cast<({int total, List<({int sides, List<int> rolls, int total})> diceResults})>() ?? [];
    } catch (_) {
      extraDiceConfigs = [];
      rollHistory = [];
    }

    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }
}

