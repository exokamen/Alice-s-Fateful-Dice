import 'dart:math';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/big_d20_roll.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/d20_checks_widgets.dart' as widgets;
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/widgets/roll_history_grid.dart';
import 'package:alices_fateful_dice/widgets/crit_shake.dart';

class D20ChecksPage extends StatelessWidget {
  // This is the DnD page. It should allow the user to roll a d20 and see statistics about their rolls.
  // It should also show a big d20 with the current roll in the center.
  // If the user rolls a 20, show a celebration icon. If they roll a 1, show a sad icon.
  // It should also show the last 10 rolls as chips.
  // It should also display some statistics about the rolls: average, total number of rolls, number of 1s, number of 20s.
  // Uses the Die class below to create a d20 and roll it.
  // Uses the Rive package to display the d20 image.
  // Roll with advantage/disadvantage. Show both rolls in the history chips, with a different color or font size.
  const D20ChecksPage({super.key});

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<DnDGameState>();
    var icon = Icons.casino_rounded;
    if (appState.d20rolls.isEmpty) {
      icon = FontAwesomeIcons.diceD20;
    } else if (appState.currentD20roll == 20) {
      icon = Icons.celebration;
    } else if (appState.currentD20roll == 1) {
      icon = Icons.sentiment_very_dissatisfied;
    } else {
      icon = FontAwesomeIcons.diceD20;
    }

    var meanRoll = '0';
    var stdRoll = '0';
    final nonNullRolls = appState.d20rolls.where((r) => r.value != null).toList();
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
            appState.advRoll1 != null &&
            appState.advRoll2 != null &&
            appState.showAdvantage != null;
        final perDieSize = min(175.0, maxWidth * 0.35);

        Widget diceArea() {
          if (twoDice) {
            final isAdv = appState.showAdvantage!;
            final chosen = isAdv
                ? max(appState.advRoll1!, appState.advRoll2!)
                : min(appState.advRoll1!, appState.advRoll2!);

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
                      child: BigD20Roll(
                        maxSize: perDieSize,
                        currentD20roll: appState.advRoll1!,
                        currentD20die: appState.currentD20Die,
                        rollCounter: appState.rollCounter,
                        isChosen: appState.advRoll1 == chosen,
                        glowColor: isAdv
                            ? (appState.advRoll1 == chosen
                                  ? const Color.fromARGB(255, 4, 102, 54)
                                  : null)
                            : (appState.advRoll1 == chosen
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
                      child: BigD20Roll(
                        maxSize: perDieSize,
                        currentD20roll: appState.advRoll2!,
                        currentD20die: appState.currentD20Die,
                        rollCounter: appState.rollCounter,
                        isChosen: appState.advRoll2 == chosen,
                        glowColor: isAdv
                            ? (appState.advRoll2 == chosen
                                  ? const Color.fromARGB(255, 4, 102, 54)
                                  : null)
                            : (appState.advRoll2 == chosen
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
                child: BigD20Roll(
                  maxSize: perDieSize,
                  currentD20roll: appState.currentD20roll,
                  currentD20die: appState.currentD20Die,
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
                  icon: FontAwesomeIcons.dragon,
                  title: 'Dungeons & Dragons d20 Checks',
                ),
                const SizedBox(height: 8),
                // Always reserve the dice area with fixed height
                CritShake(
                  rollCounter: appState.rollCounter,
                  critType: appState.d20rolls.isEmpty
                      ? null
                      : appState.currentD20roll == 20
                          ? CritType.success
                          : appState.currentD20roll == 1
                              ? CritType.failure
                              : null,
                  child: diceArea(),
                ),
                if (appState.d20rolls.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.share, size: 18),
                      tooltip: 'Share last roll',
                      onPressed: () {
                        final text = appState.d20rolls.last.toShareString();
                        Share.share(text);
                      },
                    ),
                  ),
                const SizedBox(height: 8),

                // Extra dice section (Add die button and configurable rows)
                ui_elements.ExtraDiceSection(
                  diceConfigs: appState.extraDiceConfigs,
                  diceResults: appState.extraDiceResults
                      .map((r) => dice.DiceResult(sides: r.sides, rolls: r.rolls, total: r.total))
                      .toList(),
                  onUpdateDie: (index, {count, sides, isAddition}) => appState.updateExtraDie(index, count: count, sides: sides, isAddition: isAddition),
                  onRemoveDie: (index) => appState.removeExtraDie(index),
                  onAddDie: () => appState.addExtraDie(),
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
                        // Dice Pool, Dice Jail and Stats cards in responsive wrap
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
                                child: dice.DiceHolderCard(holderType: DiceHolderType.pool),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: cardMaxSmall,
                                  minWidth: 120,
                                ),
                                child: dice.DiceHolderCard(holderType: DiceHolderType.jail),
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
  Widget _buildRollHistoryGrid(BuildContext context, DnDGameState appState) {
    return RollHistoryGrid<dice.RollInfo>(
      rolls: appState.d20rolls,
      emptyRollFactory: () => dice.RollInfo(null, null),
      isEmptyRoll: (roll) => roll.value == null,
      shareStringBuilder: (roll) => roll.toShareString(),
      chipColorBuilder: (roll) {
        if (roll == null) return Theme.of(context).colorScheme.surfaceContainerHigh;
        if (roll.value == 20) return Colors.amber[300];
        if (roll.value == 1) return Colors.pink[200];
        return Theme.of(context).colorScheme.surfaceContainerHigh;
      },
      chipBuilder: (context, roll, index, maxWidth) {
        if (roll == null) {
          return const SizedBox(height: 20, child: Center(child: Text('')));
        }
        
        final isCrit = roll.value == 20 || roll.value == 1;
        final textColor = isCrit ? Colors.black : Theme.of(context).colorScheme.onSurface;
        final dimColor = isCrit ? Colors.black54 : Theme.of(context).colorScheme.onSurfaceVariant;
        
        // Build the chip content with extra dice support
        final hasExtras = roll.extraDiceTotals != null && roll.extraDiceTotals!.isNotEmpty;
        //final extraSum = roll.extraDiceSum ?? 0;
        //final totalWithExtras = (roll.value ?? 0) + extraSum;
        
        // Format extra dice string with correct sign and math
        String extrasStr = '';
        int signedSum = roll.value ?? 0;
        if (hasExtras && roll.extraDiceDetails != null) {
          final extrasList = <String>[];
          for (var i = 0; i < roll.extraDiceDetails!.length; i++) {
            final detail = roll.extraDiceDetails![i];
            // Try to get isAddition from the config if available
            bool isAddition = true;
            if (appState.extraDiceConfigs.length > i) {
              isAddition = appState.extraDiceConfigs[i].isAddition;
            }
            final absVal = detail.total.abs();
            extrasList.add('${isAddition ? '+' : '-'} $absVal');
            signedSum += isAddition ? absVal : -absVal;
          }
          extrasStr = extrasList.length > 2 ? ' + ...' : ' ${extrasList.join(' ')}';
        }
        final tooltip = hasExtras && roll.extraDiceDetails != null
            ? 'Extras: ${roll.extraDiceDetails!.asMap().entries.map((entry) {
                final i = entry.key;
                final detail = entry.value;
                bool isAddition = true;
                if (appState.extraDiceConfigs.length > i) {
                  isAddition = appState.extraDiceConfigs[i].isAddition;
                }
                return '${isAddition ? '+' : '-'} ${detail.total.abs()}';
              }).join(', ')} = $signedSum'
            : '';
        
        return Tooltip(
          message: tooltip,
          child: SizedBox(
            height: 20,
            child: Center(
                child: roll.advantage == null
                  ? Text(
                    hasExtras 
                      ? '${roll.value}$extrasStr = $signedSum'
                      : roll.value?.toString() ?? '',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textColor),
                      overflow: TextOverflow.ellipsis,
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildRollBox(context, roll.roll1, roll.roll1 == roll.chosen, roll.advantage, textColor),
                          Text('|', style: TextStyle(color: dimColor, fontSize: 11)),
                          _buildRollBox(context, roll.roll2, roll.roll2 == roll.chosen, roll.advantage, textColor),
                          if (hasExtras) ...[
                            Text(extrasStr, style: TextStyle(fontSize: 11, color: textColor)),
                            Text(' = $signedSum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textColor)),
                          ],
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildRollBox(BuildContext context, int? rollValue, bool isChosen, bool? advantage, Color textColor) {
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
          fontSize: 11,
        ),
      ),
    );
  }
}
