import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:rive/rive.dart';

class SkillTableRow extends StatelessWidget {
  final String abilityName;
  final bool abilityNameBold;
  final TextEditingController controllerModifier;
  final TextEditingController controllerProficiency;
  final TextEditingController controllerOther;
  final String rollMode;
  final ValueChanged<String> onRollModeChanged;
  final ({String mode, List<int?> rolls})? rollResult;
  final VoidCallback onRoll;

  const SkillTableRow({
    super.key,
    required this.abilityName,
    required this.abilityNameBold,
    required this.controllerModifier,
    required this.controllerProficiency,
    required this.controllerOther,
    required this.rollMode,
    required this.onRollModeChanged,
    required this.rollResult,
    required this.onRoll,
  });

  TableRow buildTableRow() {
    return TableRow(
      children: [
        Padding( // ability name
          padding: const EdgeInsets.all(8.0),
          child: Text(
            abilityName,
            style: TextStyle(fontWeight: abilityNameBold ? FontWeight.bold : FontWeight.normal, fontSize: 12),
          ),
        ),
        TableTextField(controller: controllerModifier), // ability modifier
        TableTextField(controller: controllerProficiency), // proficiency bonus
        TableTextField(controller: controllerOther), // other bonus
        Padding(padding:  const EdgeInsets.all(8.0), // Roll Mode Selector
          child: SizedBox(
            width: 125,
            height: 32,
            child: SegmentedButton<String>(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.blueGrey[400];
                    }
                    return null; // use default background for unselected
                  },
                ),
                foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.black;
                    }
                    return null;
                  },
                ),  
              ),   
              showSelectedIcon: false, // <-- disables the checkmark
              segments: const [
                ButtonSegment(
                    value: "Advantage",
                    label: Icon(Icons.arrow_upward, size: 16),
                  ),
                  ButtonSegment(
                    value: "Normal",
                    label: Text("•", style: TextStyle(fontSize: 16)),
                  ),
                  ButtonSegment(
                    value: "Disadvantage",
                    label: Icon(Icons.arrow_downward, size: 16),
                  ),
              ],
              selected: <String>{rollMode},
              onSelectionChanged: (Set<String> newSelection) {
                onRollModeChanged(newSelection.first);
              },
            ),
          ),
        ),
        Padding( // Roll Button
          padding: const EdgeInsets.all(8.0),
          child: DieRollButton(
            rollResult: rollResult,
            onRoll: onRoll,
          ),
        ),
        Padding( // Final Result Display
          padding: const EdgeInsets.all(8.0),
          child: FinalResultDisplay(
            rollResult: rollResult,
            modifier: int.tryParse(controllerModifier.text) ?? 0,
            proficiency: int.tryParse(controllerProficiency.text) ?? 0,
            other: int.tryParse(controllerOther.text) ?? 0,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrapping the TableRow in a Table for display purposes
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1), // Ability Name
        1: FlexColumnWidth(1), // Ability Modifier
        2: FlexColumnWidth(1), // Proficiency Bonus
        3: FlexColumnWidth(1), // Other Bonus
        4: FlexColumnWidth(1.5), // Adv/Dis
        5: FlexColumnWidth(1.5), // Roll Button
        6: FlexColumnWidth(2), // Result Display
      },
      children: [
        buildTableRow(),
      ],
    );
  }
}

class TableTextField extends StatelessWidget {
  final TextEditingController controller;

  const TableTextField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          // ignore: deprecated_member_use
          FilteringTextInputFormatter.allow(RegExp(r'^-?\d*$')),
        ],
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        ),
      ),
    );
  }
}

class FinalResultDisplay extends StatelessWidget {
  final ({String mode, List<int?> rolls})? rollResult;
  final int modifier;
  final int proficiency;
  final int other;
  final double fontSize = 13.0;

  const FinalResultDisplay({
    super.key,
    required this.rollResult,
    required this.modifier,
    required this.proficiency,
    required this.other,
  });

  
  @override
  Widget build(BuildContext context) { 
    // Determine chosen roll based on mode
    int? chosen;
    if (rollResult?.mode == "Advantage" || rollResult?.mode == "Disadvantage"){
      // show both rolls and highlight the chosen one
      chosen = rollResult?.rolls[2];
    } else {
      // show single roll
      if (rollResult?.rolls.isEmpty ?? true) {
        chosen = null;
      } else {
        chosen = rollResult?.rolls.last;
      }
    }

    final total = (rollResult?.rolls.isNotEmpty ?? false)
        ? (chosen! + modifier + proficiency + other)
        : null;

    Widget rollSpan;
    if (chosen == 20) {
      rollSpan = Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.amber[300],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '20',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
          ),
        ),
      );
    } else if (chosen == 1) {
      rollSpan = Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.pink[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '1',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
          ),
        ),
      );
    } else {
      rollSpan = Text(
        chosen?.toString() ?? '',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      );
    }

    Widget totalBox = total != null
        ? Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$total',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: fontSize,
              ),
            ),
          )
        : const SizedBox.shrink();

    return total != null
        ? LayoutBuilder(
            builder: (context, constraints) {
              // Narrow mode: show only total
              final isNarrow = constraints.maxWidth < 180;
              if (isNarrow) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total: ',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: fontSize,
                      ),
                    ),
                    totalBox,
                  ],
                );
              }
              // Wide mode: show full breakdown
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  rollSpan,
                  Text(
                    ' ${modifier >= 0 ? '+' : '-'} ${modifier.abs()}'
                    ' ${proficiency >= 0 ? '+' : '-'} ${proficiency.abs()}'
                    ' ${other >= 0 ? '+' : '-'} ${other.abs()} =',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                    ),
                  ),
                  totalBox,
                ],
              );
            },
          )
        : const SizedBox.shrink();
  }
}

class DieRollButton extends StatelessWidget {
  final ({String mode, List<int?> rolls})? rollResult;
  final VoidCallback onRoll;

  const DieRollButton({
    super.key,
    required this.rollResult,
    required this.onRoll,
  });

  
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.zero,
      ),
      onPressed: onRoll,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/d20_ruby.png',
              fit: BoxFit.contain,
            ),
            Text(
              (rollResult?.mode == "Advantage" || rollResult?.mode == "Disadvantage")
                  ? "${rollResult?.rolls[0]} | ${rollResult?.rolls[1]}"
                  : "${rollResult?.rolls.isNotEmpty == true ? rollResult!.rolls.last : 'Roll'}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: (rollResult?.mode == "Advantage" || rollResult?.mode == "Disadvantage")
                    ? 14
                    : 18,
                color: Colors.white,
                shadows: [
                  Shadow(
                    blurRadius: 4,
                    color: Colors.black,
                    offset: Offset(1, 1),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}


