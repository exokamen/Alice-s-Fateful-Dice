import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/// Factory function type for creating D100 dice (for testing).
typedef D100DieFactory = D100Die Function();

/// Manages game state for Call of Cthulhu dice rolling.
/// 
/// This state class handles:
/// - D100 (percentile) rolls with bonus/penalty dice
/// - Dice pool and jail management for visual die selection
/// 
/// In Call of Cthulhu, "advantage" means bonus die (take lower tens digit),
/// and "disadvantage" means penalty die (take higher tens digit).
/// 
/// Uses [ChangeNotifier] to notify widgets of state changes.
class CoCGameState extends ChangeNotifier {
  /// Factory for creating D100 dice (allows injection for testing).
  final D100DieFactory _d100Factory;
  PersistenceService? _persistence;

  /// Creates a new CoC game state.
  /// 
  /// [d100Factory] can be provided for testing to inject mock dice.
  CoCGameState({D100DieFactory? d100Factory})
    : _d100Factory = d100Factory ?? (() => D100Die());

  /// Attach a persistence service and load saved state.
  void initPersistence(PersistenceService service) {
    _persistence = service;
    _loadFromStorage();
  }

  /// Counter incremented on each roll, used to trigger animations.
  int _rollCounter = 0;
  int get rollCounter => _rollCounter;

  /// The currently selected D100 die.
  late var currentD100Die = _d100Factory();
  
  /// History of D100 rolls for the current die.
  var d100rolls = <RollInfo>[];
  
  /// The most recent D100 roll result.
  var currentD100roll = 0;
  
  /// First roll when using bonus/penalty dice.
  int? advRoll1D100;
  
  /// Second roll when using bonus/penalty dice.
  int? advRoll2D100;
  
  /// Current roll mode: true=bonus, false=penalty, null=normal.
  bool? showAdvantageD100 = false;

  /// Dice that have been "jailed" (removed from active pool).
  final diceJailD100 = <D100Die>[];

  /// Available D100 visual assets.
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
  /// Pool of available D100 dice the user can select from.
  final dicePoolD100 = List.generate(
    8,
    (i) => D100Die(imageAsset: d100AssetsList[i % d100AssetsList.length]),
  );

  // ========== Methods ==========
  
  /// Rolls the D100 normally (single roll, no bonus/penalty).
  void rollD100Normal() {
    _rollCounter++;
    currentD100roll = currentD100Die.roll();
    d100rolls.add(RollInfo(currentD100roll, null));
    showAdvantageD100 = null; // null for normal roll
    advRoll1D100 = null;
    advRoll2D100 = null;
    notifyListeners();
  }

  /// Rolls the D100 with a bonus die (roll twice, take lower).
  /// In CoC, lower is better for skill checks.
  void rollD100WithAdvantage() {
    _rollCounter++;
    advRoll1D100 = currentD100Die.roll();
    advRoll2D100 = currentD100Die.roll();
    currentD100roll = min(advRoll1D100!, advRoll2D100!);
    d100rolls.add(RollInfo(currentD100roll, true, roll1: advRoll1D100, roll2: advRoll2D100, chosen: currentD100roll));
    showAdvantageD100 = true; // true for advantage
    notifyListeners();  
  }
  
  /// Rolls the D100 with a penalty die (roll twice, take higher).
  /// In CoC, higher is worse for skill checks.
  void rollD100WithDisadvantage() {
    _rollCounter++;
    advRoll1D100 = currentD100Die.roll();
    advRoll2D100 = currentD100Die.roll();
    currentD100roll = max(advRoll1D100!, advRoll2D100!);
    d100rolls.add(RollInfo(currentD100roll, false, roll1: advRoll1D100, roll2: advRoll2D100, chosen: currentD100roll));
    showAdvantageD100 = false; // false for disadvantage
    notifyListeners();
  }
  /// Moves a die to the jail, removing it from the active pool.
  /// Resets all roll state when a die is jailed.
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
  
  /// Handles tapping a die in either the pool or jail holder.
  /// 
  /// If [holderType] is [DiceHolderType.jail], moves the die back to the pool.
  /// If [holderType] is [DiceHolderType.pool], swaps it with the current die.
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

  // ========== Persistence ==========

  void _save() {
    final p = _persistence;
    if (p == null) return;

    final currentAsset = currentD100Die.imageAsset;
    final currentIndex = d100AssetsList.indexOf(currentAsset);

    p.saveCoCState(
      d100rolls: d100rolls.length > 20 ? d100rolls.sublist(d100rolls.length - 20) : d100rolls,
      currentDieAssetIndex: currentIndex >= 0 ? currentIndex : 0,
      jailAssetIndices: diceJailD100.map((d) => d100AssetsList.indexOf(d.imageAsset)).where((i) => i >= 0).toList(),
    );
  }

  void _loadFromStorage() {
    final data = _persistence?.loadCoCState();
    if (data == null) return;

    d100rolls = data['d100rolls'] as List<RollInfo>;

    final dieIndex = data['currentDieIndex'] as int;
    if (dieIndex >= 0 && dieIndex < d100AssetsList.length) {
      final asset = d100AssetsList[dieIndex];
      currentD100Die = D100Die(imageAsset: asset);
      dicePoolD100.removeWhere((d) => d.imageAsset == asset);
    }

    final jailIndices = data['jailIndices'] as List<int>;
    for (final idx in jailIndices) {
      if (idx >= 0 && idx < d100AssetsList.length) {
        final asset = d100AssetsList[idx];
        final die = dicePoolD100.where((d) => d.imageAsset == asset).firstOrNull;
        if (die != null) {
          dicePoolD100.remove(die);
          diceJailD100.add(die);
        }
      }
    }

    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }
}