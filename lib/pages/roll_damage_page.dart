// ignore_for_file: deprecated_member_use

import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/roll_damage_displays.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;

class RollDamagePage extends StatefulWidget {
  const RollDamagePage({super.key});

  @override
  State<RollDamagePage> createState() => RollDamagePageState();
}

class RollDamagePageState extends State<RollDamagePage> {
  final _abilityModController = TextEditingController(text: "0");
  final _otherModController = TextEditingController(text: "0");
  final _diceCountController = TextEditingController(text: "1");

  int _sides = 6;
  final diceOptions = [4, 6, 8, 10, 12, 20, 100];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<DnDGameState>(context);
    final last10DamageRolls = Last10DamageRolls(appState: appState);
    final currentDamageRoll = CurrentDamageRoll(appState: appState);

    return Scaffold(
      body: Stack(
        children: [
          // Background Rive animation with reduced opacity
          // Positioned.fill(
          //   child: Opacity(
          //     opacity: 0.2, // Reduced from 0.5 for better readability
          //     child: Image.asset(
          //       'assets/crossed_swords.png',
          //       fit: BoxFit.cover,
          //     ),
          //   ),
          // ),
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Scale font size based on available width
                          double fontSize;
                          if (constraints.maxWidth < 250) {
                            fontSize = 16;
                          } else if (constraints.maxWidth < 350) {
                            fontSize = 20;
                          } else {
                            fontSize = 24;
                          }
                          
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 30,
                                height: 30,
                                child: Image.asset('assets/damage.png'),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  "Damage Calculator",
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: fontSize,
                                  ),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Dice Selection Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Dice",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _diceCountController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Number of Dice',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<int>(
                                  initialValue: _sides,
                                  decoration: const InputDecoration(
                                    labelText: 'Die Type',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  items: diceOptions
                                      .map(
                                        (sides) => DropdownMenuItem(
                                          value: sides,
                                          child: Text("d$sides"),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _sides = val!),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Modifiers Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "➕ Modifiers",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _abilityModController,
                            keyboardType: TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^-?\d*'),
                              ),
                            ],
                            decoration: InputDecoration(
                              labelText: 'Ability Modifier',
                              border: const OutlineInputBorder(),
                              isDense: true,
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Image.asset('assets/ability.png'),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _otherModController,
                            keyboardType: TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^-?\d*'),
                              ),
                            ],
                            decoration: InputDecoration(
                              labelText: 'Item/Proficiency Bonus',
                              border: const OutlineInputBorder(),
                              isDense: true,
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Image.asset('assets/item_bonus.png'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Roll Button
                  DamageRollButton(
                    onPressed: _rollDamage,
                    selectedDieType: _sides,
                    lastDiceRoll:
                        appState.currentDamageRoll?.diceRolls.isNotEmpty == true
                        ? appState.currentDamageRoll!.diceRolls.fold<int>(
                            0,
                            (a, b) => a + b,
                          )
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // Results
                  currentDamageRoll,
                  const SizedBox(height: 16),
                  last10DamageRolls,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _rollDamage() {
    final appState = Provider.of<DnDGameState>(context, listen: false);
    final abilityMod = int.tryParse(_abilityModController.text) ?? 0;
    final otherMod = int.tryParse(_otherModController.text) ?? 0;
    final count = int.tryParse(_diceCountController.text) ?? 0;

    final rolls = List.generate(count, (_) => Random().nextInt(_sides) + 1);
    final diceRoll = rolls.fold(0, (a, b) => a + b).toInt();
    final total = (abilityMod + otherMod + rolls.fold(0, (a, b) => a + b))
        .toInt();

    appState.addDamageRoll(
      dice.RollDnDDamage(
        total,
        diceRoll,
        abilityMod,
        otherMod,
        _sides,
        count,
        rolls,
      ),
    );
    appState.setCurrentDamageRoll(
      dice.RollDnDDamage(
        total,
        diceRoll,
        abilityMod,
        otherMod,
        _sides,
        count,
        rolls,
      ),
    );
  }
}
