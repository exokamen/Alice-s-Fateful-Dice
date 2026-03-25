// ignore_for_file: deprecated_member_use

import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/preset_dialog.dart';
import 'package:alices_fateful_dice/widgets/roll_damage_displays.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

class RollDamagePage extends StatefulWidget {
  const RollDamagePage({super.key});

  @override
  State<RollDamagePage> createState() => RollDamagePageState();
}

class RollDamagePageState extends State<RollDamagePage> {
  final _abilityModController = TextEditingController(text: "0");
  final _otherModController = TextEditingController(text: "0");
  final _diceCountController = TextEditingController(text: "1");

  DieType _selectedDie = DieType.d6;

  @override
  void dispose() {
    _abilityModController.dispose();
    _otherModController.dispose();
    _diceCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<DnDGameState>(context);
    final last10DamageRolls = Last10DamageRolls(appState: appState);
    final currentDamageRoll = CurrentDamageRoll(appState: appState);

    return Scaffold(
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title Card
                  ui_elements.PageTitleCard(
                    icon: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.onSurface,
                        BlendMode.srcIn,
                      ),
                      child: Image.asset('assets/damage.png', semanticLabel: 'Damage icon'),
                    ),
                    title: "Roll Damage",
                  ),
                  const SizedBox(height: 12),

                  // Preset buttons
                  PresetButtonRow(
                    onSave: () async {
                      final persistence = context.read<PersistenceService>();
                      final name = await showSavePresetDialog(context);
                      if (name == null) return;
                      final preset = RollPreset.dndDamage(
                        name: name,
                        dieSides: _selectedDie.sides,
                        diceCount: int.tryParse(_diceCountController.text) ?? 1,
                        abilityMod: int.tryParse(_abilityModController.text) ?? 0,
                        otherBonus: int.tryParse(_otherModController.text) ?? 0,
                        extraDiceConfigs: appState.damageExtraDiceConfigs
                            .map((c) => c.toJson())
                            .toList(),
                      );
                      persistence.addPreset(preset);
                    },
                    onLoad: () async {
                      final persistence = context.read<PersistenceService>();
                      final preset = await showLoadPresetDialog(
                        context, persistence, PresetType.dndDamage);
                      if (preset == null) return;
                      final config = preset.config;
                      setState(() {
                        _selectedDie = DieType.fromSides(config['dieSides'] as int) ?? DieType.d6;
                        _diceCountController.text = '${config['diceCount'] ?? 1}';
                        _abilityModController.text = '${config['abilityMod'] ?? 0}';
                        _otherModController.text = '${config['otherBonus'] ?? 0}';
                      });
                      final extras = (config['extraDiceConfigs'] as List?) ?? [];
                      appState.clearDamageExtraDice();
                      for (final e in extras) {
                        final m = e as Map<String, dynamic>;
                        appState.addDamageExtraDie();
                        appState.updateDamageExtraDie(
                          appState.damageExtraDiceConfigs.length - 1,
                          count: m['count'] as int,
                          sides: m['sides'] as int,
                          isAddition: m['isAddition'] is bool ? m['isAddition'] as bool : (m['isAddition'] == null ? true : m['isAddition'].toString() == 'true'),
                        );
                      }
                    },
                    onReset: () {
                      setState(() {
                        _selectedDie = DieType.d6;
                        _diceCountController.text = '1';
                        _abilityModController.text = '0';
                        _otherModController.text = '0';
                      });
                      appState.clearDamageExtraDice();
                    },
                  ),
                  const SizedBox(height: 4),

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
                                child: DropdownButtonFormField<DieType>(
                                  value: _selectedDie,
                                  decoration: const InputDecoration(
                                    labelText: 'Die Type',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  items: damageDiceOptions
                                      .map(
                                        (die) => DropdownMenuItem(
                                          value: die,
                                          child: Text(die.displayName),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedDie = val!),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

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
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                    child: Image.asset('assets/ability.png', semanticLabel: 'Ability modifier'),
                                  ),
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
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                    child: Image.asset('assets/item_bonus.png', semanticLabel: 'Item bonus'),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Extra Dice Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ui_elements.ExtraDiceSection(
                            diceConfigs: appState.damageExtraDiceConfigs,
                            diceResults: appState.currentDamageRoll?.extraDiceResults ?? [],
                            onUpdateDie: (index, {count, sides, isAddition}) {
                              appState.updateDamageExtraDie(index, count: count, sides: sides, isAddition: isAddition);
                            },
                            onRemoveDie: (index) {
                              appState.removeDamageExtraDie(index);
                            },
                            onAddDie: () {
                              appState.addDamageExtraDie();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Roll Button
                  DamageRollButton(
                    onPressed: _rollDamage,
                    selectedDieType: _selectedDie.sides,
                    lastDiceRoll:
                        appState.currentDamageRoll?.diceRolls.isNotEmpty == true
                        ? appState.currentDamageRoll!.diceRolls.fold<int>(
                            0,
                            (a, b) => a + b,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),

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
    context.read<AudioService>().onDiceRoll();
    final appState = Provider.of<DnDGameState>(context, listen: false);
    final abilityMod = int.tryParse(_abilityModController.text) ?? 0;
    final otherMod = int.tryParse(_otherModController.text) ?? 0;
    final count = int.tryParse(_diceCountController.text) ?? 0;

    // Roll main dice
    final rolls = List.generate(count, (_) => Random().nextInt(_selectedDie.sides) + 1);
    final diceRoll = rolls.fold(0, (a, b) => a + b).toInt();
    
    // Roll extra dice and track results (respect add/subtract)
    final extraResults = <dice.DiceResult>[];
    for (final config in appState.damageExtraDiceConfigs) {
      final extraRolls = List.generate(config.count, (_) => Random().nextInt(config.sides) + 1);
      final total = extraRolls.fold(0, (a, b) => a + b);
      extraResults.add(dice.DiceResult(sides: config.sides, rolls: extraRolls, total: config.isAddition ? total : -total));
    }
    final extraDiceTotal = extraResults.fold(0, (sum, r) => sum + r.total);
    
    // Calculate total including extra dice (add/subtract)
    final total = abilityMod + otherMod + diceRoll + extraDiceTotal;

    final damageRoll = dice.RollDnDDamage(
      total,
      diceRoll,
      abilityMod,
      otherMod,
      _selectedDie.sides,
      count,
      rolls,
      extraDiceResults: extraResults,
    );

    appState.addDamageRoll(damageRoll);
    appState.setCurrentDamageRoll(damageRoll);
  }
}
