import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/widgets/daggerheart_main_display.dart' as displays;

  // Implement the Daggerheart page: 
  // Action rolls: Use the DnD advantage/disadvantage rolls as a visual reference
  // for the Duality Dice, two visually distinct D12 dice, one for Hope and one for Fear. 
  // Rolled together, if Hope is higher, you succeed/fail with Hope, if Fear is higher, 
  // you succeed/fail with Fear. If they are equal, it's a ciritical success (and counts as with hope).
  // There are extra dice/modifiers possible (advantage/disadvantage, or Experience). 
  // Advantage is a D6 that adds to the total, Disadvantage is a D6 that
  // subtracts from the total. 
class DaggerheartPage extends StatelessWidget {
  // This is the home page for the Daggerheart section. It should show an overview of the user's character and their stats.
  const DaggerheartPage({super.key});

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<DaggerheartGameState>();
    var d12Hope = dice.D12Die(pngAsset: 'assets/d12_hope.png');
    var d12Fear = dice.D12Die(pngAsset: 'assets/d12_fear.png');

    var icon = Icons.casino_rounded;
    if (appState.currentD12HopeRoll == appState.currentD12FearRoll && appState.currentD12HopeRoll != 0) {
      icon = Icons.celebration;
    } else if (appState.currentD12HopeRoll > appState.currentD12FearRoll) {
      icon = Icons.thumb_up;
    } else if (appState.currentD12HopeRoll < appState.currentD12FearRoll) {
      icon = Icons.thumb_down;
    } else {
      icon = Icons.casino_rounded;
    }

    return displays.DisplayD12HopeFear(
      advantage: appState.currentAdvantage, 
      d12Hope: d12Hope, 
      d12Fear: d12Fear, 
      appState: appState, 
      icon: icon
    );
  }
}
