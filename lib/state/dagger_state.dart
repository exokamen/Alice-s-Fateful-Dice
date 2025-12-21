import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:flutter/material.dart';

class DaggerheartGameState extends ChangeNotifier {
  // Daggerheart specific
  var d12Fear = D12Die(pngAsset: 'assets/d12_fear.png');
  var d12Hope = D12Die(pngAsset: 'assets/d12_hope.png');
  var d6AdvDis = D6Die(rivAsset: 'assets/d6_adv.png');
  // A list to keep track of the last 10 Hope/Fear rolls
  var d12rollsHopeFear = <RollInfoDaggerheart>[];
  var currentD12HopeRoll = 0;
  var currentD12FearRoll = 0;
  bool? currentAdvantage; // true, false, or null

  // ========== Methods ==========

  void rollD12HopeFear(bool? advantage) {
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
}