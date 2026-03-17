import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';

/// Manages game state for Daggerheart duality dice rolling.
/// 
/// In Daggerheart, players roll two D12s simultaneously:
/// - Hope die: Blue, represents positive outcomes
/// - Fear die: Red, represents complications
/// 
/// The higher die determines the result type:
/// - Hope higher: succeed/fail with Hope (player chooses positive narrative)
/// - Fear higher: succeed/fail with Fear (GM introduces complication)
/// - Equal: Critical success (counts as Hope)
/// 
/// Advantage adds a D6 to the total, disadvantage subtracts a D6.
/// 
/// Uses [ChangeNotifier] to notify widgets of state changes.
class DaggerheartGameState extends ChangeNotifier {
  PersistenceService? _persistence;

  /// Attach a persistence service and load saved state.
  void initPersistence(PersistenceService service) {
    _persistence = service;
    _loadFromStorage();
  }

  /// The Fear D12 die (red).
  var d12Fear = D12Die(pngAsset: 'assets/d12_fear.png');
  
  /// The Hope D12 die (blue).
  var d12Hope = D12Die(pngAsset: 'assets/d12_hope.png');
  
  /// The D6 used for advantage/disadvantage rolls.
  var d6AdvDis = D6Die(rivAsset: 'assets/d6_adv.png');
  
  /// Counter incremented on each roll, used to trigger animations.
  int _rollCounter = 0;
  int get rollCounter => _rollCounter;

  /// History of Hope/Fear rolls (displayed in roll history grid).
  var d12rollsHopeFear = <RollInfoDaggerheart>[];
  
  /// Current Hope die result.
  var currentD12HopeRoll = 0;
  
  /// Current Fear die result.
  var currentD12FearRoll = 0;
  
  /// Current advantage state: true=advantage, false=disadvantage, null=normal.
  bool? currentAdvantage;

  // ========== Methods ==========

  /// Rolls the Hope and Fear dice together.
  /// 
  /// [advantage] determines the roll type:
  /// - `true`: Advantage roll (adds D6 to total)
  /// - `false`: Disadvantage roll (subtracts D6 from total)
  /// - `null`: Normal roll (no D6 modifier)
  /// 
  /// The result determines Hope vs Fear based on which D12 is higher.
  /// Equal rolls are critical successes (counted as Hope).
  void rollD12HopeFear(bool? advantage) {
    _rollCounter++;
    currentD12HopeRoll = d12Hope.roll(); // Placeholder for D12 Hope/Fear roll logic
    currentD12FearRoll = d12Fear.roll();
    currentAdvantage = advantage;

    // Handle advantage/disadvantage for Hope/Fear rolls
    var rollD6 = 0;
    if (advantage == true) {
      // Roll an additional D6 for advantage
      rollD6 = d6AdvDis.roll();
    } else if (advantage == false) {
      // Roll an additional D6 for disadvantage
      rollD6 = -1*d6AdvDis.roll();
    } else if (advantage == null) {
      // Normal roll, no additional D6
      rollD6 = 0;
    }

    if (currentD12HopeRoll > currentD12FearRoll) {
      // Succeed/Fail with Hope
      d12rollsHopeFear.add(RollInfoDaggerheart(true, rollHope: currentD12HopeRoll, rollFear: currentD12FearRoll, rollD6: rollD6, chosen: currentD12HopeRoll, withHope: true));
    } else if (currentD12FearRoll > currentD12HopeRoll) {
      // Succeed/Fail with Fear
      d12rollsHopeFear.add(RollInfoDaggerheart(true, rollHope: currentD12HopeRoll, rollFear: currentD12FearRoll, rollD6: rollD6, chosen: currentD12FearRoll, withHope: false));
    } else {
      // Critical Success (counts as with Hope)
      d12rollsHopeFear.add(RollInfoDaggerheart(true, rollHope: currentD12HopeRoll, rollFear: currentD12FearRoll, rollD6: rollD6, chosen: currentD12HopeRoll, withHope: true));
    }
    notifyListeners();
  }

  // ========== Persistence ==========

  void _save() {
    final p = _persistence;
    if (p == null) return;
    p.saveDaggerState(
      rolls: d12rollsHopeFear.length > 20 ? d12rollsHopeFear.sublist(d12rollsHopeFear.length - 20) : d12rollsHopeFear,
    );
  }

  void _loadFromStorage() {
    final data = _persistence?.loadDaggerState();
    if (data == null) return;
    d12rollsHopeFear = data['rolls'] as List<RollInfoDaggerheart>;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }
}