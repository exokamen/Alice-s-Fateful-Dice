import 'package:flutter/material.dart';
import 'dart:math';

class AnyDiceState extends ChangeNotifier {
  // Extra dice configuration: list of {count, sides} pairs
  var extraDiceConfigs = <({int count, int sides})>[];
  
  // Results from the last roll of extra dice: list of {sides, rolls, total}
  var extraDiceResults = <({int sides, List<int> rolls, int total})>[];

  // Total of all dice combined
  int? totalResult;

  // History of rolls (last 10)
  var rollHistory = <({int total, List<({int sides, List<int> rolls, int total})> diceResults})>[];

  // Add a new die configuration
  void addExtraDie() {
    extraDiceConfigs.add((count: 1, sides: 6));
    notifyListeners();
  }

  // Update a die's count or sides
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

  // Remove a die configuration
  void removeExtraDie(int index) {
    if (index >= 0 && index < extraDiceConfigs.length) {
      extraDiceConfigs.removeAt(index);
      if (index < extraDiceResults.length) {
        extraDiceResults.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Roll all configured dice
  void rollAllDice() {
    if (extraDiceConfigs.isEmpty) return;

    final random = Random();
    extraDiceResults.clear();
    int grandTotal = 0;

    for (final config in extraDiceConfigs) {
      final rolls = List.generate(config.count, (_) => random.nextInt(config.sides) + 1);
      final total = rolls.fold<int>(0, (sum, roll) => sum + roll);
      extraDiceResults.add((sides: config.sides, rolls: rolls, total: total));
      grandTotal += total;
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

  // Roll a single die at the given index
  void rollSingleDie(int index) {
    if (index < 0 || index >= extraDiceConfigs.length) return;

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

  // Clear all dice
  void clearAllDice() {
    extraDiceConfigs.clear();
    extraDiceResults.clear();
    totalResult = null;
    notifyListeners();
  }

  // Clear history
  void clearHistory() {
    rollHistory.clear();
    notifyListeners();
  }
}

