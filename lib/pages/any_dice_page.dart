import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/state/any_dice_state.dart';
import 'package:provider/provider.dart';

class AnyDicePage extends StatelessWidget {
  const AnyDicePage({super.key});


  @override
  Widget build(BuildContext context) {
    var appState = context.watch<AnyDiceState>();

    return Column(
      children: [
        // Fixed title card at top
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ui_elements.PageTitleCard(
            icon: FontAwesomeIcons.dice,
            title: 'Any Dice Roller',
          ),
        ),
        
        // Scrollable content below
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                // Extra dice section
                ui_elements.ExtraDiceSection(
                  diceConfigs: appState.extraDiceConfigs
                      .map((c) => ui_elements.DiceConfig(count: c.count, sides: c.sides))
                      .toList(),
                  diceResults: appState.extraDiceResults
                      .map((r) => ui_elements.DiceResult(sides: r.sides, rolls: r.rolls, total: r.total))
                      .toList(),
                  onUpdateDie: (index, {count, sides}) => appState.updateExtraDie(index, count: count, sides: sides),
                  onRemoveDie: (index) => appState.removeExtraDie(index),
                  onAddDie: () => appState.addExtraDie(),
                  onRollDie: (index) => appState.rollSingleDie(index),
                ),
                const SizedBox(height: 24),

                // Roll button
                if (appState.extraDiceConfigs.isNotEmpty)
                  ui_elements.GameButton(
                    onPressed: () => appState.rollAllDice(),
                    icon: const Icon(FontAwesomeIcons.dice),
                    label: 'Roll All Dice',
                  ),
                const SizedBox(height: 24),

                // Total result
                if (appState.totalResult != null)
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${appState.totalResult}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),

                // Roll history
                if (appState.rollHistory.isNotEmpty) ...[
                  const Text(
                    'Roll History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...appState.rollHistory.map((roll) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                      'Total: ${roll.total}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      ),
                      subtitle: Text(
                      roll.diceResults
                        .map((d) => '${d.rolls.length}d${d.sides} = ${d.total}')
                        .join(', '),
                      textAlign: TextAlign.center,
                      ),
                    ),
                  )),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}