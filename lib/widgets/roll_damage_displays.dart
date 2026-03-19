import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';

class CurrentDamageRoll extends StatelessWidget {
  final DnDGameState appState;
  const CurrentDamageRoll({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    var currentDamageRoll = appState.currentDamageRoll;
    const chipColor = Color.fromARGB(255, 157, 26, 3);
    const textColor = Colors.white;
    if (currentDamageRoll == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IconButton(
          icon: const Icon(Icons.share, size: 18),
          tooltip: 'Share damage roll',
          onPressed: () {
            Share.share(currentDamageRoll.toShareString());
          },
        ),
        Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Narrow mode: condensed format, smaller font, left-aligned
          final isNarrow = constraints.maxWidth < 250;
          final titleFontSize = isNarrow ? 14.0 : 16.0;
          final mainFontSize = isNarrow ? 22.0 : 24.0;
          final diceSum = currentDamageRoll.diceRolls.reduce((a, b) => a + b);
          
          return Semantics(
            label: 'Damage roll: ${currentDamageRoll.count}d${currentDamageRoll.sides}, total ${currentDamageRoll.total}',
            child: Chip(
            label: SizedBox(
              height: 80,
              child: isNarrow
                  // Narrow: show ONLY total
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Total: ${currentDamageRoll.total}',
                        style: TextStyle(
                          fontSize: mainFontSize,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    )
                  // Wide: full breakdown
                  : Center(
                      child: Column(
                        children: [
                          Text(
                            '${currentDamageRoll.count}d${currentDamageRoll.sides}: [${currentDamageRoll.diceRolls.join(', ')}]',
                            style: TextStyle(
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: chipColor,
                                ),
                                child: Text(
                                  diceSum.toString(),
                                  style: TextStyle(
                                    fontSize: mainFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              Text(
                                currentDamageRoll.abilityMod < 0 ? ' - ' : ' + ',
                                style: TextStyle(
                                  fontSize: mainFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: chipColor,
                                ),
                                child: Text(
                                  currentDamageRoll.abilityMod.abs().toString(),
                                  style: TextStyle(
                                    fontSize: mainFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              Text(
                                currentDamageRoll.otherBonus < 0 ? ' - ' : ' + ',
                                style: TextStyle(
                                  fontSize: mainFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: chipColor,
                                ),
                                child: Text(
                                  currentDamageRoll.otherBonus.abs().toString(),
                                  style: TextStyle(
                                    fontSize: mainFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              // Extra dice results with correct sign and math
                              if (currentDamageRoll.extraDiceResults.isNotEmpty) ...[
                                ...(() {
                                  final extrasList = <Widget>[];
                                  int signedSum = diceSum + currentDamageRoll.abilityMod + currentDamageRoll.otherBonus;
                                  final appState = this.appState;
                                  for (var i = 0; i < currentDamageRoll.extraDiceResults.length; i++) {
                                    final detail = currentDamageRoll.extraDiceResults[i];
                                    bool isAddition = true;
                                    if (appState.damageExtraDiceConfigs.length > i) {
                                      isAddition = appState.damageExtraDiceConfigs[i].isAddition;
                                    }
                                    final absVal = detail.total.abs();
                                    extrasList.add(Text(
                                      isAddition ? ' + ' : ' - ',
                                      style: TextStyle(
                                        fontSize: mainFontSize,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ));
                                    extrasList.add(Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 2),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: chipColor,
                                      ),
                                      child: Text(
                                        absVal.toString(),
                                        style: TextStyle(
                                          fontSize: mainFontSize,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    ));
                                    signedSum += isAddition ? absVal : -absVal;
                                  }
                                  // Replace the next = and total with the correct signed sum
                                  extrasList.add(Text(
                                    ' = ',
                                    style: TextStyle(
                                      fontSize: mainFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ));
                                  extrasList.add(Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      color: chipColor,
                                    ),
                                    child: Text(
                                      signedSum.toString(),
                                      style: TextStyle(
                                        fontSize: mainFontSize,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                  ));
                                  return extrasList;
                                })(),
                              ],
                              // ...existing code...
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
            backgroundColor: Color.fromARGB(255, 157, 26, 3),
          ),
          );
        },
      ),
    ),
      ],
    );
  }
}

class Last10DamageRolls extends StatelessWidget {
  final DnDGameState appState;
  static const chipColor = Color.fromARGB(255, 157, 26, 3);
  static const textColor = Colors.white;
  const Last10DamageRolls({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    var last10DamageRolls = appState.last10DamageRolls.reversed
        .skip(1)
        .take(10)
        .toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (last10DamageRolls.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: SizedBox(
              width: 550, // 5 chips * 60px + 4 * 8px spacing
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: last10DamageRolls
                    .map(
                      (rollInfo) => GestureDetector(
                        onLongPress: () {
                          Share.share(rollInfo.toShareString());
                        },
                        child: Chip(
                        label: SizedBox(
                          width: 220,
                          height: 20,
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: chipColor,
                                  ),
                                  child: Text(
                                    '${rollInfo.count.toString()}d${rollInfo.sides.toString()}: ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: chipColor,
                                  ),
                                  child: Text(
                                    rollInfo.diceRolls
                                        .reduce((a, b) => a + b)
                                        .toString(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  rollInfo.abilityMod < 0 ? ' - ' : ' + ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: chipColor,
                                  ),
                                  child: Text(
                                    rollInfo.abilityMod.abs().toString(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  rollInfo.otherBonus < 0 ? ' - ' : ' + ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: chipColor,
                                  ),
                                  child: Text(
                                    rollInfo.otherBonus.abs().toString(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                // Extra dice results with correct sign and math
                                if (rollInfo.extraDiceResults.isNotEmpty) ...[
                                  ...(() {
                                    final extrasList = <Widget>[];
                                    int signedSum = rollInfo.diceRolls.reduce((a, b) => a + b) + rollInfo.abilityMod + rollInfo.otherBonus;
                                    final appState = this.appState;
                                    for (var i = 0; i < rollInfo.extraDiceResults.length; i++) {
                                      final detail = rollInfo.extraDiceResults[i];
                                      bool isAddition = true;
                                      if (appState.damageExtraDiceConfigs.length > i) {
                                        isAddition = appState.damageExtraDiceConfigs[i].isAddition;
                                      }
                                      final absVal = detail.total.abs();
                                      extrasList.add(Text(
                                        isAddition ? ' + ' : ' - ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ));
                                      extrasList.add(Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 2),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          color: chipColor,
                                        ),
                                        child: Text(
                                          absVal.toString(),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                      ));
                                      signedSum += isAddition ? absVal : -absVal;
                                    }
                                    // Replace the next = and total with the correct signed sum
                                    extrasList.add(const Text(
                                      ' = ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ));
                                    extrasList.add(Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 2),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: chipColor,
                                      ),
                                      child: Text(
                                        signedSum.toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    ));
                                    return extrasList;
                                  })(),
                                ],
                                // ...existing code...
                              ],
                            ),
                          ),
                        ),
                        backgroundColor: chipColor,
                      ),
                      ),
                    )
                    .toList(), // Map
              ),
            ),
          ),
      ],
    );
  }
}

class DamageRollButton extends StatelessWidget {
  final VoidCallback onPressed;
  final int? lastDiceRoll;
  final int selectedDieType;

  const DamageRollButton({
    super.key,
    required this.onPressed,
    required this.selectedDieType,
    this.lastDiceRoll,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset('assets/damage_dice/d$selectedDieType.png', fit: BoxFit.contain, semanticLabel: 'D$selectedDieType die'),
                Text(
                  lastDiceRoll != null ? '$lastDiceRoll' : 'Roll',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 4,
                        color: Colors.black,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Roll Damage',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
