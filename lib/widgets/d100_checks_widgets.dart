import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/ui_elements.dart';
import 'dart:math';

class RollStatsCard extends StatelessWidget {
  const RollStatsCard({
    super.key,
    required this.appState,
    required this.meanRoll,
    required this.stdRoll,
  });

  final CoCGameState appState;
  final String meanRoll;
  final String stdRoll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        //width: 200,
        //height: 120,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const Text(
                'Roll Statistics',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                appState.d100rolls.isEmpty
                    ? ''
                    : 'Average Roll: $meanRoll ± $stdRoll',
              ),
              Text(
                appState.d100rolls.isEmpty
                    ? ''
                    : 'Total Rolls: ${appState.d100rolls.length}',
              ),
              Text(
                appState.d100rolls.isEmpty
                    ? ''
                    : '1s Rolled: ${appState.d100rolls.where((roll) => roll.value == 1).length}',
              ),
              Text(
                appState.d100rolls.isEmpty
                    ? ''
                    : '100s Rolled: ${appState.d100rolls.where((roll) => roll.value == 100).length}',
              ),
              if (appState.d100rolls.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.copy, size: 16),
                  tooltip: 'Copy stats',
                  onPressed: () {
                    final nat1s = appState.d100rolls.where((r) => r.value == 1).length;
                    final nat100s = appState.d100rolls.where((r) => r.value == 100).length;
                    final text = '\u{1F3B2} D100 Session: ${appState.d100rolls.length} rolls, '
                        'avg $meanRoll \u00B1 $stdRoll, '
                        'critical successes: $nat1s, critical failures: $nat100s';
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

  final CoCGameState appState;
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
                  child: ElevatedButtonRollD100(appState: appState, icon: icon),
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
                ElevatedButtonRollD100(appState: appState, icon: icon),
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

class ElevatedButtonRollD100 extends StatelessWidget {
  const ElevatedButtonRollD100({
    super.key,
    required this.appState,
    required this.icon,
  });

  final CoCGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD100Normal();
      },
      icon: Icon(icon),
      label: 'Roll D100',
    );
  }
}

class ElevatedButtonRollDisadvantage extends StatelessWidget {
  const ElevatedButtonRollDisadvantage({super.key, required this.appState});

  final CoCGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD100WithDisadvantage();
      },
      icon: const Icon(Icons.arrow_downward),
      label: 'Disadvantage',
    );
  }
}

class ElevatedButtonRollAdvantage extends StatelessWidget {
  const ElevatedButtonRollAdvantage({super.key, required this.appState});

  final CoCGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        appState.rollD100WithAdvantage();
      },
      icon: const Icon(Icons.arrow_upward),
      label: 'Advantage',
    );
  }
}

class ElevatedButtonJailDie extends StatelessWidget {
  const ElevatedButtonJailDie({super.key, required this.appState});

  final CoCGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        appState.jailDieD100(
          appState.currentD100Die,
        ); // move current die to jail
        if (appState.dicePoolD100.isNotEmpty) {
          final index = Random().nextInt(appState.dicePoolD100.length);
          appState.currentD100Die = appState.dicePoolD100.removeAt(index);
        } else if (appState.diceJailD100.isNotEmpty) {
          final index = Random().nextInt(appState.diceJailD100.length);
          appState.currentD100Die = appState.diceJailD100.removeAt(index);
        } else {
          appState.currentD100Die =
              dice.D100Die(); // no dice at all (this would be a bug)
        } // get a random die from the pool or jail if pool is empty
      },
      icon: const Icon(Icons.remove_circle_outline),
      label: 'Jail Die',
    );
  }
}
