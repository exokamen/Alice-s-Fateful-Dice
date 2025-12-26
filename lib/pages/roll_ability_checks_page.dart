import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/widgets/roll_skill_checks_widgets.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

class RollAbilityChecksPage extends StatelessWidget {
  // ignore: deprecated_member_use
  static final _signedIntPattern = RegExp(r'^-?\d*');

  // A page that allows the user to fill in their D&D modifiers (e.g., strength, dexterity, etc.)
  // The user can then use these modifiers when rolling dice on the DnD page.
  const RollAbilityChecksPage({super.key});
  static const List<String> abilityNames = [
    "Strength",
    "Athletics",
    "Dexterity",
    "Acrobatics",
    "Sleight of Hand",
    "Stealth",
    "Intelligence",
    "Arcana",
    "History",
    "Investigation",
    "Nature",
    "Religion",
    "Wisdom",
    "Animal Handling",
    "Insight",
    "Medicine",
    "Perception",
    "Survival",
    "Charisma",
    "Deception",
    "Intimidation",
    "Performance",
    "Persuasion",
  ];
  static const List<String> boldAbilities = [
    "Strength",
    "Dexterity",
    "Intelligence",
    "Wisdom",
    "Charisma",
  ];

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
                            ? FinalResultDisplay(
                                rollResult: rollResult,
                                modifier: modifier,
                                proficiency: proficiency,
                                other: other,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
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
                    DropdownButtonFormField<String>(
                      initialValue: appState.rollModes[ability],
                      decoration: InputDecoration(
                        labelText: 'Roll Mode',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Normal', 'Advantage', 'Disadvantage']
                          .map(
                            (mode) => DropdownMenuItem(
                              value: mode,
                              child: Text(mode),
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
                icon: Image.asset('assets/ability.png'),
                title: "Ability Checks\nSaving Throws",
              ),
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
