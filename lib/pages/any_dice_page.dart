import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/preset_dialog.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/state/any_dice_state.dart';
import 'dart:math' show min;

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
            title: 'Custom Dice Rolls',
          ),
        ),
        
        // Preset buttons
        PresetButtonRow(
          onSave: () async {
            final persistence = context.read<PersistenceService>();
            final name = await showSavePresetDialog(context);
            if (name == null) return;
            final preset = appState.buildCustomDicePreset(name);
            persistence.addPreset(preset);
          },
          onLoad: () async {
            final persistence = context.read<PersistenceService>();
            final preset = await showLoadPresetDialog(
              context, persistence, PresetType.customDice);
            if (preset == null) return;
            appState.loadDicePreset(preset);
          },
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
                      .map((c) => dice.DiceConfig(count: c.count, sides: c.sides))
                      .toList(),
                  diceResults: appState.extraDiceResults
                      .map((r) => dice.DiceResult(sides: r.sides, rolls: r.rolls, total: r.total))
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
                    onPressed: () {
                      context.read<AudioService>().onDiceRoll();
                      appState.rollAllDice();
                    },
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
                          ListTile(
                            title: Text(
                              'Total: ${appState.totalResult}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                              textAlign: TextAlign.center,
                            ),
                            subtitle: Text(
                            appState.extraDiceResults
                              .map((d) => '${d.rolls.length}d${d.sides} = ${d.total}')
                              .join(', '),
                            textAlign: TextAlign.center,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.share, size: 20),
                              tooltip: 'Share result',
                              onPressed: () {
                                final breakdown = appState.extraDiceResults
                                    .map((d) => '${d.rolls.length}d${d.sides} = ${d.total}')
                                    .join(', ');
                                final text = '\u{1F3B2} Custom Dice: $breakdown \u2192 Total: ${appState.totalResult}';
                                Share.share(text);
                              },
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
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return _buildRollHistoryGrid(appState, constraints.maxWidth);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRollHistoryGrid(AnyDiceState appState, double maxWidth) {
    // Responsive column layout
    int columns;
    int maxItems;
    if (maxWidth >= 600) {
      columns = 3;
      maxItems = 9; // 3x3 grid
    } else if (maxWidth >= 400) {
      columns = 2;
      maxItems = 10; // 5x2 grid
    } else {
      columns = 2;
      maxItems = 10;
    }

    // Create a nullable list and populate it
    final rolls = <({int total, List<({int sides, List<int> rolls, int total})> diceResults})?>[
      ...appState.rollHistory.take(maxItems)
    ];
    
    // Pad with nulls to always show maxItems slots
    while (rolls.length < maxItems) {
      rolls.add(null);
    }
    
    final rows = <List<({int total, List<({int sides, List<int> rolls, int total})> diceResults})?>>[];
    for (int i = 0; i < rolls.length; i += columns) {
      rows.add(rolls.sublist(i, min(i + columns, rolls.length)));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.asMap().entries.map((entry) {
        final row = entry.value;
        final isLastRow = entry.key == rows.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLastRow ? 0 : 8),
          child: Row(
            children: row.map((roll) {
              // Handle empty slots
              if (roll == null) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        dense: true,
                        title: Container(
                          height: 20,
                          color: Colors.transparent,
                        ),
                        subtitle: Container(
                          height: 15,
                          color: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                );
              }
              
              final diceBreakdown = roll.diceResults
                  .map((d) => '${d.rolls.length}d${d.sides} = ${d.total}')
                  .join(', ');
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Tooltip(
                    message: diceBreakdown,
                    child: GestureDetector(
                      onLongPress: () {
                        final text = '\u{1F3B2} Custom Dice: $diceBreakdown \u2192 Total: ${roll.total}';
                        Share.share(text);
                      },
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          dense: true,
                          title: Text(
                            'Total: ${roll.total}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                          subtitle: Text(
                            roll.diceResults
                                .map((d) => '${d.rolls.length}d${d.sides} = ${d.total}')
                                .join(', '),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}