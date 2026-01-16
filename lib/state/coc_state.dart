import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Factory function type for creating D100 dice (for testing)
typedef D100DieFactory = D100Die Function();

class CoCGameState extends ChangeNotifier {
  // Factory for creating D100 dice (allows injection for testing)
  final D100DieFactory _d100Factory;

  CoCGameState({D100DieFactory? d100Factory})
    : _d100Factory = d100Factory ?? (() => D100Die());

  // Call of Cthulhu specific
  late var currentD100Die = _d100Factory();
  var d100rolls = <RollInfo>[];
  var currentD100roll = 0;
  int? advRoll1D100;
  int? advRoll2D100;
  bool? showAdvantageD100 = false; // true for advantage, false for disadvantage, null for normal

  final diceJailD100 = <D100Die>[];

  static final d100AssetsList = [
    'assets/d100_red.png',
    'assets/d100_blue.png',
    'assets/d100_green.png',
    'assets/d100_yellow.png',
    'assets/d100_amber.png',
    'assets/d100_violet.png',
    'assets/d100_sea.png',
    'assets/d100_glow.png',
  ];
  final dicePoolD100 = List.generate(
    8,
    (i) => D100Die(imageAsset: d100AssetsList[i % d100AssetsList.length]),
  );

  // ========== Methods ==========
 // Call of Cthulhu specific
  void rollD100Normal() {
    currentD100roll = currentD100Die.roll();
    d100rolls.add(RollInfo(currentD100roll, null));
    showAdvantageD100 = null; // null for normal roll
    advRoll1D100 = null;
    advRoll2D100 = null;
    notifyListeners();
  }

  void rollD100WithAdvantage() {
    advRoll1D100 = currentD100Die.roll();
    advRoll2D100 = currentD100Die.roll();
    currentD100roll = min(advRoll1D100!, advRoll2D100!);
    d100rolls.add(RollInfo(currentD100roll, true, roll1: advRoll1D100, roll2: advRoll2D100, chosen: currentD100roll));
    showAdvantageD100 = true; // true for advantage
    notifyListeners();  
  }
  
  void rollD100WithDisadvantage() {
    advRoll1D100 = currentD100Die.roll();
    advRoll2D100 = currentD100Die.roll();
    currentD100roll = max(advRoll1D100!, advRoll2D100!);
    d100rolls.add(RollInfo(currentD100roll, false, roll1: advRoll1D100, roll2: advRoll2D100, chosen: currentD100roll));
    showAdvantageD100 = false; // false for disadvantage
    notifyListeners();
  }
  void jailDieD100(D100Die die) {
    diceJailD100.add(die);
    // Reset roll state when jailing a die
    d100rolls = [];
    currentD100roll = 0;
    advRoll1D100 = null;
    advRoll2D100 = null;
    showAdvantageD100 = null;
    notifyListeners();
  }
  
  void onTapDieInHolderD100(D100Die die, DiceHolderType holderType) {
    if (holderType == DiceHolderType.jail) {
      // Move die from jail to pool
      diceJailD100.remove(die);
      dicePoolD100.add(die);
    } else {
      // Move die from pool to current and move current to pool
      dicePoolD100.add(currentD100Die);
      currentD100Die = die;
      dicePoolD100.remove(die);
      currentD100roll = 0; // reset current roll
      d100rolls = []; // reset rolls when a die is changed
      advRoll1D100 = null;
      advRoll2D100 = null;
      showAdvantageD100 = null; // reset advantage/disadvantage state
    }
    notifyListeners();
  }
}