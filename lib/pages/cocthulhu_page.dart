import 'dart:math';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/widgets/roll_history_grid.dart';

import 'package:alices_fateful_dice/widgets/big_d100_roll.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/d100_checks_widgets.dart' as widgets;
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/widgets/crit_shake.dart';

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
                        rollCounter: appState.rollCounter,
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
                        rollCounter: appState.rollCounter,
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
                  rollCounter: appState.rollCounter,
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
                CritShake(
                  rollCounter: appState.rollCounter,
                  critType: appState.d100rolls.isEmpty
                      ? null
                      : appState.currentD100roll == 1
                          ? CritType.success
                          : appState.currentD100roll == 100
                              ? CritType.failure
                              : null,
                  child: diceArea(),
                ),
                if (appState.d100rolls.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.share, size: 18),
                      tooltip: 'Share last roll',
                      onPressed: () {
                        final text = appState.d100rolls.last.toShareString(dieName: 'D100');
                        Share.share(text);
                      },
                    ),
                  ),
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
                            child: _buildRollHistoryGrid(context, appState),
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
                                  holderType: DiceHolderType.pool,
                                ),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: cardMaxSmall,
                                  minWidth: 120,
                                ),
                                child: dice.DiceHolderCardD100(
                                  holderType: DiceHolderType.jail,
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

  /// Builds the roll history grid using the generic RollHistoryGrid widget.
  Widget _buildRollHistoryGrid(BuildContext context, CoCGameState appState) {
    return RollHistoryGrid<dice.RollInfo>(
      rolls: appState.d100rolls,
      emptyRollFactory: () => dice.RollInfo(null, null),
      isEmptyRoll: (roll) => roll.value == null,
      shareStringBuilder: (roll) => roll.toShareString(dieName: 'D100'),
      chipColorBuilder: (roll) {
        if (roll == null) return Theme.of(context).colorScheme.surfaceContainerHigh;
        // D100: 1 is critical success (amber), 100 is critical failure (pink)
        if (roll.value == 1) return Colors.amber[300];
        if (roll.value == 100) return Colors.pink[200];
        return Theme.of(context).colorScheme.surfaceContainerHigh;
      },
      chipBuilder: (context, roll, index, maxWidth) {
        if (roll == null) {
          return const SizedBox(height: 20, child: Center(child: Text('')));
        }
        
        final isCrit = roll.value == 1 || roll.value == 100;
        final textColor = isCrit ? Colors.black : Theme.of(context).colorScheme.onSurface;
        final dimColor = isCrit ? Colors.black54 : Theme.of(context).colorScheme.onSurfaceVariant;
        
        // Use smaller font if any roll is 100
        final hasHundred = roll.advantage == null
            ? roll.value == 100
            : (roll.roll1 == 100 || roll.roll2 == 100);
        final fontSize = hasHundred ? 12.0 : 14.0;
        
        final tooltip = roll.advantage == null
            ? 'Roll: ${roll.value}'
            : roll.advantage == true
                ? 'Bonus: chose ${roll.chosen} from ${roll.roll1} and ${roll.roll2}'
                : 'Penalty: chose ${roll.chosen} from ${roll.roll1} and ${roll.roll2}';
        
        return Tooltip(
          message: tooltip,
          child: SizedBox(
          height: 20,
          child: Center(
            child: roll.advantage == null
                ? Text(
                    roll.value?.toString() ?? '',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSize, color: textColor),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRollBox(context, roll.roll1, roll.roll1 == roll.chosen, roll.advantage, fontSize, textColor),
                      Text(' | ', style: TextStyle(color: dimColor, fontSize: fontSize)),
                      _buildRollBox(context, roll.roll2, roll.roll2 == roll.chosen, roll.advantage, fontSize, textColor),
                    ],
                  ),
          ),
        ),
        );
      },
    );
  }
  
  Widget _buildRollBox(BuildContext context, int? rollValue, bool isChosen, bool? advantage, double fontSize, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: isChosen
            ? (advantage == true ? Colors.green[300] : Colors.red[300])
            : Colors.transparent,
      ),
      child: Text(
        rollValue?.toString() ?? '',
        style: TextStyle(
          fontWeight: isChosen ? FontWeight.bold : FontWeight.normal,
          color: isChosen ? Colors.black : textColor,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
