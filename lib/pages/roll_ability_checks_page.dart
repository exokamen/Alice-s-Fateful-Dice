import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/widgets/roll_skill_checks_widgets.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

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
  // ------------- OLD TABLE
  // Widget buildModifiersTable(AppState appState) {
  // return SingleChildScrollView(
  //   scrollDirection: Axis.horizontal,
  //   child: SingleChildScrollView(
  //     scrollDirection: Axis.vertical,
  //     child: Table(
  //       // Set explicit column widths to ensure proper sizing
  //       columnWidths: const {
  //         0: FixedColumnWidth(120),
  //         1: FixedColumnWidth(80),
  //         2: FixedColumnWidth(80),
  //         3: FixedColumnWidth(80),
  //         4: FixedColumnWidth(100),
  //         5: FixedColumnWidth(80),
  //         6: FixedColumnWidth(120),
  //       },
  //       children: [
  //         TableRow( // Header row
  //           decoration: BoxDecoration(color: Colors.grey[300]),
  //           children: const [
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Ability / Save',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //               ),
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Ability Modifier',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //               ),
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Proficiency Bonus',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //               ),
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Other Bonus',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //               ),
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Advantage / Disadvantage',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //                 textAlign: TextAlign.center,
  //               )
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Roll',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //                 textAlign: TextAlign.center,
  //               )
  //             ),
  //             Padding(
  //               padding: EdgeInsets.all(8.0),
  //               child: Text(
  //                 'Result',
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //                 textAlign: TextAlign.center,
  //               )
  //             ),
  //           ],
  //         ),
  //         // Add the TableRow widgets here for each skill
  //         ...abilityNames.map((ability) => SkillTableRow(
  //             abilityName: ability,
  //             abilityNameBold: boldAbilities.contains(ability),
  //             controllerModifier: appState.abilityControllers[ability]!,
  //             controllerProficiency: appState.abilityProficiency[ability]!,
  //             controllerOther: appState.otherBonusControllers[ability]!,
  //             rollMode: appState.rollModes[ability]!,
  //             onRollModeChanged: (mode) {
  //                 appState.updateAbilityCheckRollMode(ability, mode);
  //               },
  //             rollResult: appState.abilityRollResults[ability],
  //             onRoll: () => appState.rollAbilityCheck(ability, appState.rollModes[ability]!),
  //           ).buildTableRow()),
  //         ],
  //       ),
  //     ),
  //   );
  // }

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
              child: Card(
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
                            child: Image.asset('assets/ability.png'),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              "Ability Checks\nSaving Throws",
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: fontSize,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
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
