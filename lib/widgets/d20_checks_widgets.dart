import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'dart:math';

// Available die types for extra dice
const List<int> availableDieSides = [4, 6, 8, 10, 12, 20];

class AddDieButton extends StatelessWidget {
  const AddDieButton({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ui_elements.AddButton(
      onPressed: () {
        appState.addExtraDie();
      },
    );
  }
}

class RollStatsCard extends StatelessWidget {
  const RollStatsCard({
    super.key,
    required this.appState,
    required this.meanRoll,
    required this.stdRoll,
  });

  final DnDGameState appState;
  final String meanRoll;
  final String stdRoll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const Text(
                'Roll Statistics',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                appState.d20rolls.isEmpty
                    ? ''
                    : 'Average Roll: $meanRoll ± $stdRoll',
              ),
              Text(
                appState.d20rolls.isEmpty
                    ? ''
                    : 'Total Rolls: ${appState.d20rolls.length}',
              ),
              Text(
                appState.d20rolls.isEmpty
                    ? ''
                    : '1s Rolled: ${appState.d20rolls.where((roll) => roll.value == 1).length}',
              ),
              Text(
                appState.d20rolls.isEmpty
                    ? ''
                    : '20s Rolled: ${appState.d20rolls.where((roll) => roll.value == 20).length}',
              ),
              if (appState.d20rolls.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.copy, size: 16),
                  tooltip: 'Copy stats',
                  onPressed: () {
                    final nat1s = appState.d20rolls.where((r) => r.value == 1).length;
                    final nat20s = appState.d20rolls.where((r) => r.value == 20).length;
                    final text = '\u{1F3B2} D20 Session: ${appState.d20rolls.length} rolls, '
                        'avg $meanRoll \u00B1 $stdRoll, '
                        'nat 20s: $nat20s, nat 1s: $nat1s';
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stats copied to clipboard'), duration: Duration(seconds: 1)),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElevatedButtonsRolls extends StatelessWidget {
  const ElevatedButtonsRolls({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DnDGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use higher threshold for horizontal layout to prevent text wrapping
          final wide = constraints.maxWidth >= 600;
          if (wide) {
            // Horizontal layout: Roll | Advantage | Disadvantage | Jail
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ElevatedButtonRollD20(appState: appState, icon: icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButtonRollAdvantage(appState: appState),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButtonRollDisadvantage(appState: appState),
                ),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButtonJailDie(appState: appState)),
              ],
            );
          } else {
            // Vertical layout: stack buttons on narrow screens
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButtonRollD20(appState: appState, icon: icon),
                const SizedBox(height: 12),
                ElevatedButtonRollAdvantage(appState: appState),
                const SizedBox(height: 12),
                ElevatedButtonRollDisadvantage(appState: appState),
                const SizedBox(height: 12),
                ElevatedButtonJailDie(appState: appState),
              ],
            );
          }
        },
      ),
    );
  }
}

class ElevatedButtonRollD20 extends StatelessWidget {
  const ElevatedButtonRollD20({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DnDGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ui_elements.GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD20Normal();
      },
      icon: Icon(icon),
      label: 'Roll D20',
    );
  }
}

class ElevatedButtonRollDisadvantage extends StatelessWidget {
  const ElevatedButtonRollDisadvantage({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ui_elements.GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD20WithDisadvantage();
      },
      icon: const Icon(Icons.arrow_downward),
      label: 'Disadvantage',
    );
  }
}

class ElevatedButtonRollAdvantage extends StatelessWidget {
  const ElevatedButtonRollAdvantage({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ui_elements.GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD20WithAdvantage();
      },
      icon: const Icon(Icons.arrow_upward),
      label: 'Advantage',
    );
  }
}

class ElevatedButtonJailDie extends StatelessWidget {
  const ElevatedButtonJailDie({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ui_elements.GameButton(
      onPressed: () {
        appState.jailDie(appState.currentD20Die); // move current die to jail
        if (appState.dicePool.isNotEmpty) {
          final index = Random().nextInt(appState.dicePool.length);
          appState.currentD20Die = appState.dicePool.removeAt(index);
        } else if (appState.diceJail.isNotEmpty) {
          final index = Random().nextInt(appState.diceJail.length);
          appState.currentD20Die = appState.diceJail.removeAt(index);
        } else {
          appState.currentD20Die =
              dice.D20Die(); // no dice at all (this would be a bug)
        } // get a random die from the pool or jail if pool is empty
      },
      icon: const Icon(Icons.remove_circle_outline),
      label: 'Jail Die',
    );
  }
}
