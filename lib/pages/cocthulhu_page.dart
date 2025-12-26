import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:alices_fateful_dice/widgets/big_d100_roll.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/d100_checks_widgets.dart' as widgets;
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

class CthulhuPage extends StatelessWidget {
  // This is the Call of Cthulhu page. It should allow the user to roll a d100 and see statistics about their rolls.
  // It should also show a big d100 with the current roll in the center.
  // If the user rolls a 1, show a celebration icon (critical success). If they roll a 100, show a sad icon (critical failure).
  // It should also show the last 10 rolls as chips.
  // It should also display some statistics about the rolls: average, total number of rolls, number of 1s, number of 100s.
  // Uses the Die class below to create a d100 and roll it.
  // Uses the Rive package to display the d100 image.
  // Roll with advantage/disadvantage. Show both rolls in the history chips, with a different color or font size.
  const CthulhuPage({super.key});

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<CoCGameState>();
    var icon = Icons.pie_chart;
    if (appState.d100rolls.isEmpty) {
      icon = FontAwesomeIcons.diceD20;
    } else if (appState.currentD100roll == 1) {
      icon = Icons.celebration;
    } else if (appState.currentD100roll == 100) {
      icon = Icons.sentiment_very_dissatisfied;
    } else {
      icon = FontAwesomeIcons.diceD20;
    }

    var meanRoll = '0';
    var stdRoll = '0';
    final nonNullRolls = appState.d100rolls.where((r) => r.value != null).toList();
    if (nonNullRolls.isNotEmpty) {
      meanRoll =
          (nonNullRolls.map((r) => r.value!).reduce((a, b) => a + b) /
                  nonNullRolls.length)
              .toStringAsFixed(2);
      stdRoll = (sqrt(
        nonNullRolls
                .map((r) => r.value!)
                .map((x) => pow(x - double.parse(meanRoll), 2))
                .reduce((a, b) => a + b) /
            nonNullRolls.length,
      )).toStringAsFixed(2);
    }

    // We'll compute a per-die size inside the LayoutBuilder below and build
    // a fixed-height dice area so the UI doesn't shift when toggling
    // advantage/disadvantage.

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        // responsive max widths for the cards
        // Cap the size at very wide screens to prevent overflow
        final cardMaxSmall = max(160.0, min(maxWidth * 0.28, 280.0)).toDouble();
        final cardMaxLarge = max(240.0, min(maxWidth * 0.38, 320.0)).toDouble();

        // Compute per-die size so the dice area keeps a fixed height and two
        // dice won't overflow the available width.
        final twoDice =
            appState.advRoll1D100 != null &&
            appState.advRoll2D100 != null &&
            appState.showAdvantageD100 != null;
        final perDieSize = min(175.0, maxWidth * 0.35);

        Widget diceArea() {
          if (twoDice) {
            final isAdv = appState.showAdvantageD100!;
            final chosen = isAdv
                ? min(appState.advRoll1D100!, appState.advRoll2D100!)
                : max(appState.advRoll1D100!, appState.advRoll2D100!);

            return SizedBox(
              height: perDieSize,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: SizedBox(
                      width: perDieSize,
                      height: perDieSize,
                      child: BigD100Roll(
                        maxSize: perDieSize,
                        currentD100roll: appState.advRoll1D100!,
                        currentD100die: appState.currentD100Die,
                        isChosen: appState.advRoll1D100 == chosen,
                        glowColor: isAdv
                            ? (appState.advRoll1D100 == chosen
                                  ? const Color.fromARGB(255, 4, 102, 54)
                                  : null)
                            : (appState.advRoll1D100 == chosen
                                  ? Colors.redAccent
                                  : null),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: SizedBox(
                      width: perDieSize,
                      height: perDieSize,
                      child: BigD100Roll(
                        maxSize: perDieSize,
                        currentD100roll: appState.advRoll2D100!,
                        currentD100die: appState.currentD100Die,
                        isChosen: appState.advRoll2D100 == chosen,
                        glowColor: isAdv
                            ? (appState.advRoll2D100 == chosen
                                  ? const Color.fromARGB(255, 4, 102, 54)
                                  : null)
                            : (appState.advRoll2D100 == chosen
                                  ? Colors.red[700]
                                  : null),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return SizedBox(
            height: perDieSize,
            child: Center(
              child: SizedBox(
                width: perDieSize,
                height: perDieSize,
                child: BigD100Roll(
                  maxSize: perDieSize,
                  currentD100roll: appState.currentD100roll,
                  currentD100die: appState.currentD100Die,
                  isChosen: false,
                ),
              ),
            ),
          );
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title Card
                ui_elements.PageTitleCard(
                  icon: FontAwesomeIcons.octopusDeploy,
                  title: 'Call of Cthulhu D100 Checks',
                ),
                const SizedBox(height: 12),
                // Always reserve the dice area with fixed height
                diceArea(),
                const SizedBox(height: 12),

                // Action buttons bar (responsive)
                widgets.ElevatedButtonsRolls(appState: appState, icon: icon),
                const SizedBox(height: 12),

                // Roll History & Statistics section (unified card)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10.0),
                          child: Text(
                            'Roll History & Statistics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Roll history chips
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxWidth * 0.95,
                            ),
                            child: rollHistoryChips(appState, maxWidth),
                          ),
                        ),
                        // Dice Pool, Dice Jail and Stats cards in responsive layout
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            runAlignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: cardMaxSmall,
                                  minWidth: 120,
                                ),
                                child: dice.DiceHolderCardD100(
                                  label: "Dice Pool",
                                ),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: cardMaxSmall,
                                  minWidth: 120,
                                ),
                                child: dice.DiceHolderCardD100(
                                  label: "Dice Jail",
                                ),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: cardMaxLarge,
                                  minWidth: 180,
                                ),
                                child: widgets.RollStatsCard(
                                  appState: appState,
                                  meanRoll: meanRoll,
                                  stdRoll: stdRoll,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget rollHistoryChips(CoCGameState appState, double maxWidth) {
    // Responsive column layout based on screen width
    // Wide (≥600px): 5 chips × 2 rows
    // Medium (340-599px): 3 chips × 3 rows
    // Mobile (<340px): 2 chips × 5 rows
    int columns;
    if (maxWidth >= 600) {
      columns = 5; // Wide screen: 5 columns
    } else if (maxWidth >= 340) {
      columns = 3; // Medium screen: 3 columns
    } else {
      columns = 2; // Mobile: 2 columns
    }

    final rolls = appState.d100rolls.reversed.take(10).toList() as List<dynamic>;
    // Pad with nulls to always show 10 slots
    while (rolls.length < 10) {
      rolls.add(dice.RollInfo(null, null));
    }
    final rows = <List<dynamic>>[];
    for (int i = 0; i < rolls.length; i += columns) {
      rows.add(rolls.sublist(i, min(i + columns, rolls.length)));
    }

    // Hide the 10th chip if there are exactly 4 rows (3x3 + 1x1 layout)
    if (rows.length == 4 && rows.last.length == 1) {
      rows.removeLast();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.asMap().entries.map((entry) {
        final row = entry.value;
        final isLastRow = entry.key == rows.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLastRow ? 0 : 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((rollInfo) {
              if (rollInfo == null) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Chip(
                      label: const SizedBox(
                        height: 20,
                        child: Center(child: Text('')),
                      ),
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                );
              }
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Chip(
                    label: SizedBox(
                      height: 20,
                      child: Center(
                        child: Builder(
                          builder: (context) {
                            // Use font size 10 only if at least one roll is 100
                            final hasHundred = rollInfo.advantage == null
                                ? rollInfo.value == 100
                                : (rollInfo.roll1 == 100 || rollInfo.roll2 == 100);
                            final fontSize = hasHundred ? 12.0 : 14.0;
                            
                            return rollInfo.advantage == null
                                ? Text(
                                    rollInfo.value?.toString() ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: fontSize,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          color: rollInfo.chosen == rollInfo.roll1
                                              ? (rollInfo.advantage == true
                                                    ? Colors.green[300]
                                                    : Colors.red[300])
                                              : const Color.fromARGB(
                                                  0,
                                                  224,
                                                  224,
                                                  224,
                                                ),
                                        ),
                                        child: Text(
                                          rollInfo.roll1.toString(),
                                          style: TextStyle(
                                            fontSize: fontSize,
                                            fontWeight:
                                                rollInfo.chosen == rollInfo.roll1
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        ' | ',
                                        style: TextStyle(color: Colors.black54, fontSize: fontSize),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          color: rollInfo.chosen == rollInfo.roll2
                                              ? (rollInfo.advantage == true
                                                    ? Colors.green[300]
                                                    : Colors.red[300])
                                              : const Color.fromARGB(
                                                  0,
                                                  224,
                                                  224,
                                                  224,
                                                ),
                                        ),
                                        child: Text(
                                          rollInfo.roll2.toString(),
                                          style: TextStyle(
                                            fontSize: fontSize,
                                            fontWeight:
                                                rollInfo.chosen == rollInfo.roll2
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                          },
                        ),
                      ),
                    ),
                    backgroundColor: rollInfo.value == 1
                        ? Colors
                              .amber[300] //const Color.fromARGB(255, 8, 180, 94)
                        : rollInfo.value == 100
                        ? Colors
                              .pink[200] //const Color.fromARGB(255, 230, 152, 152)
                        : Colors.grey[200],
                  ),
                ),
              );
            }
            ).toList(),
          ),
        );
      }).toList(),
    );
  }
}
