import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'dart:math';

// Available die types for extra dice
const List<int> availableDieSides = [4, 6, 8, 10, 12, 20];

class ExtraDiceSection extends StatelessWidget {
  const ExtraDiceSection({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // List of extra dice rows
        ...appState.extraDiceConfigs.asMap().entries.map((entry) {
          final index = entry.key;
          final config = entry.value;
          final result = index < appState.extraDiceResults.length
              ? appState.extraDiceResults[index]
              : null;
          return ExtraDiceRow(
            appState: appState,
            index: index,
            count: config.count,
            sides: config.sides,
            result: result,
          );
        }),
        // Add die button
        const SizedBox(height: 8),
        AddDieButton(appState: appState),
      ],
    );
  }
}

class ExtraDiceRow extends StatelessWidget {
  const ExtraDiceRow({
    super.key,
    required this.appState,
    required this.index,
    required this.count,
    required this.sides,
    this.result,
  });

  final DnDGameState appState;
  final int index;
  final int count;
  final int sides;
  final ({int sides, List<int> rolls, int total})? result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Count field
          SizedBox(
            width: 50,
            child: TextField(
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(text: count.toString()),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChanged: (value) {
                final newCount = int.tryParse(value);
                if (newCount != null && newCount > 0 && newCount <= 20) {
                  appState.updateExtraDie(index, count: newCount);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          // Die type dropdown
          DropdownButton<int>(
            value: sides,
            items: availableDieSides.map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text('d$s'),
              );
            }).toList(),
            onChanged: (newSides) {
              if (newSides != null) {
                appState.updateExtraDie(index, sides: newSides);
              }
            },
          ),
          const SizedBox(width: 8),
          // Result display with die image
          SizedBox(
            width: 50,
            height: 50,
            child: result != null
                ? Tooltip(
                    message: result!.rolls.join(' + '),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Die image
                        Image.asset(
                          'assets/damage_dice/d${result!.sides}.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                        // Result text overlay with black outline
                        Container(
                          padding: const EdgeInsets.all(4),
                          child: Stack(
                            children: [
                              // Black outline (stroke)
                              Text(
                                '${result!.total}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  foreground: Paint()
                                    ..style = PaintingStyle.stroke
                                    ..strokeWidth = 2
                                    ..color = Colors.black,
                                ),
                              ),
                              // White fill
                              Text(
                                '${result!.total}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      // Die image (greyed out)
                      Opacity(
                        opacity: 0.4,
                        child: Image.asset(
                          'assets/damage_dice/d$sides.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                      ),
                      // Placeholder text
                      const Text(
                        '—',
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 8),
          // Delete button
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              appState.removeExtraDie(index);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Remove die',
          ),
        ],
      ),
    );
  }
}

class AddDieButton extends StatelessWidget {
  const AddDieButton({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () {
        appState.addExtraDie();
      },
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Add die'),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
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
    return ElevatedButton.icon(
      onPressed: () {
        appState.rollD20Normal();
      },
      icon: Icon(icon),
      label: Text('Roll D20'),
    );
  }
}

class ElevatedButtonRollDisadvantage extends StatelessWidget {
  const ElevatedButtonRollDisadvantage({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        appState.rollD20WithDisadvantage();
      },
      icon: const Icon(Icons.arrow_downward),
      label: const Text('Disadvantage'),
    );
  }
}

class ElevatedButtonRollAdvantage extends StatelessWidget {
  const ElevatedButtonRollAdvantage({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        appState.rollD20WithAdvantage();
      },
      icon: const Icon(Icons.arrow_upward),
      label: const Text('Advantage'),
    );
  }
}

class ElevatedButtonJailDie extends StatelessWidget {
  const ElevatedButtonJailDie({super.key, required this.appState});

  final DnDGameState appState;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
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
      label: const Text('Jail Die'),
    );
  }
}
