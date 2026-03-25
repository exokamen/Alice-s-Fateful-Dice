import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/widgets/preset_dialog.dart';
import 'package:alices_fateful_dice/widgets/roll_skill_checks_widgets.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/widgets/crit_shake.dart';

class RollAbilityChecksPage extends StatelessWidget {
  // ignore: deprecated_member_use
  static final _signedIntPattern = RegExp(r'^-?\d*');

  // A page that allows the user to fill in their D&D modifiers (e.g., strength, dexterity, etc.)
  // The user can then use these modifiers when rolling dice on the DnD page.
  const RollAbilityChecksPage({super.key});
  
  /// All ability and skill names in display order (uses AbilityOrSkill enum)
  static List<String> get abilityNames => 
      AbilityOrSkill.displayOrder.map((a) => a.displayName).toList();
  
  /// Names that should be displayed in bold (the 6 core abilities)
  static List<String> get boldAbilities =>
      AbilityOrSkill.values.where((a) => a.isAbility).map((a) => a.displayName).toList();

  Widget buildModifiersTable(DnDGameState appState) {
    return ListView.builder(
      itemCount: abilityNames.length,
      itemBuilder: (context, index) {
        final ability = abilityNames[index];
        final rollResult = appState.abilityRollResults[ability];

        // Get the modifier values
        final modifier =
            int.tryParse(appState.abilityControllers[ability]?.text ?? '0') ??
            0;
        final proficiency =
            int.tryParse(appState.abilityProficiency[ability]?.text ?? '0') ??
            0;
        final other =
            int.tryParse(
              appState.otherBonusControllers[ability]?.text ?? '0',
            ) ??
            0;

        return Card(
          child: ExpansionTile(
            minTileHeight: 96,
            title: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side: ability name and result in a column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ability,
                        style: TextStyle(
                          fontWeight: boldAbilities.contains(ability)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Always reserve space for result display
                      SizedBox(
                        height: 28,
                        child: rollResult != null
                            ? CritShake(
                                rollCounter: appState.abilityRollCounter,
                                critType: () {
                                  final chosen = (rollResult.mode == RollMode.advantage || rollResult.mode == RollMode.disadvantage)
                                      ? rollResult.rolls[2]
                                      : rollResult.rolls.isNotEmpty ? rollResult.rolls.last : null;
                                  if (chosen == 20) return CritType.success;
                                  if (chosen == 1) return CritType.failure;
                                  return null;
                                }(),
                                child: FinalResultDisplay(
                                  rollResult: rollResult,
                                  modifier: modifier,
                                  proficiency: proficiency,
                                  other: other,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
                // Share button (visible when result exists)
                if (rollResult != null)
                  IconButton(
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Share result',
                    onPressed: () {
                      final result = rollResult;
                      int? chosen;
                      if (result.mode == RollMode.advantage || result.mode == RollMode.disadvantage) {
                        chosen = result.rolls[2];
                      } else {
                        chosen = result.rolls.isNotEmpty ? result.rolls.last : null;
                      }
                      if (chosen == null) return;
                      final total = chosen + modifier + proficiency + other;
                      final extraSum = result.extraDiceSum ?? 0;
                      final grandTotal = total + extraSum;
                      final modePart = result.mode == RollMode.advantage
                          ? ' (Advantage)'
                          : result.mode == RollMode.disadvantage
                              ? ' (Disadvantage)'
                              : '';
                      final rollsPart = result.mode != RollMode.normal
                          ? 'rolled ${result.rolls[0]}, ${result.rolls[1]} → chose $chosen'
                          : 'rolled $chosen';
                      final bonusParts = <String>[];
                      if (modifier != 0) bonusParts.add('mod $modifier');
                      if (proficiency != 0) bonusParts.add('prof $proficiency');
                      if (other != 0) bonusParts.add('other $other');
                      if (extraSum > 0) bonusParts.add('extra dice +$extraSum');
                      final bonusStr = bonusParts.isNotEmpty ? ' + ${bonusParts.join(' + ')}' : '';
                      final text = '\u{1F3B2} $ability$modePart: $rollsPart$bonusStr = $grandTotal';
                      Share.share(text);
                    },
                  ),
                // Right side: roll button (centered vertically)
                DieRollButton(
                  rollResult: rollResult,
                  onRoll: () => appState.rollAbilityCheck(
                    ability,
                    appState.rollModes[ability]!,
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ability Modifier
                    TextField(
                      controller: appState.abilityControllers[ability],
                      decoration: InputDecoration(
                        labelText: 'Ability Modifier',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        signed: true,
                        decimal: false,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(_signedIntPattern),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Proficiency Bonus
                    TextField(
                      controller: appState.abilityProficiency[ability],
                      decoration: InputDecoration(
                        labelText: 'Proficiency Bonus',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        signed: true,
                        decimal: false,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(_signedIntPattern),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Other Bonus
                    TextField(
                      controller: appState.otherBonusControllers[ability],
                      decoration: InputDecoration(
                        labelText: 'Other Bonus',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        signed: true,
                        decimal: false,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(_signedIntPattern),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Advantage/Disadvantage Dropdown
                    DropdownButtonFormField<RollMode>(
                      initialValue: appState.rollModes[ability],
                      decoration: InputDecoration(
                        labelText: 'Roll Mode',
                        border: OutlineInputBorder(),
                      ),
                      items: RollMode.values
                          .map(
                            (mode) => DropdownMenuItem(
                              value: mode,
                              child: Text(mode.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (mode) {
                        if (mode != null) {
                          appState.updateAbilityCheckRollMode(ability, mode);
                        }
                      },
                    ),
                    SizedBox(height: 12),

                    // Extra Dice Section
                    AbilityExtraDiceSection(
                      appState: appState,
                      abilityName: ability,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
 
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<DnDGameState>(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Title Card
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ui_elements.PageTitleCard(
                icon: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                  child: Image.asset('assets/ability.png', semanticLabel: 'Ability check icon'),
                ),
                title: "Ability Checks\nSaving Throws",
              ),
            ),
            // Preset buttons
            PresetButtonRow(
              onSave: () async {
                final persistence = context.read<PersistenceService>();
                final name = await showSavePresetDialog(context);
                if (name == null) return;
                final preset = appState.buildCharacterPreset(name);
                persistence.addPreset(preset);
              },
              onLoad: () async {
                final persistence = context.read<PersistenceService>();
                final preset = await showLoadPresetDialog(
                  context, persistence, PresetType.dndCharacter);
                if (preset == null) return;
                appState.loadCharacterPreset(preset);
              },
              onReset: () => appState.resetAbilityChecks(),
            ),
            // List of ability checks
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: buildModifiersTable(appState),
              ),
            ),
          ],
        );
      },
    );
  }
}
