import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart';
//import 'package:rive/rive.dart';

// Available die types for extra dice
const List<int> availableAbilityDieSides = [4, 6, 8, 10, 12, 20];

class AbilityExtraDiceSection extends StatelessWidget {
  const AbilityExtraDiceSection({
    super.key,
    required this.appState,
    required this.abilityName,
  });

  final DnDGameState appState;
  final String abilityName;

  @override
  Widget build(BuildContext context) {
    final configs = appState.abilityExtraDiceConfigs[abilityName] ?? [];
    final results = appState.abilityExtraDiceResults[abilityName] ?? [];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // List of extra dice rows
        ...configs.asMap().entries.map((entry) {
          final index = entry.key;
          final config = entry.value;
          final result = index < results.length ? results[index] : null;
          return AbilityExtraDiceRow(
            appState: appState,
            abilityName: abilityName,
            index: index,
            count: config.count,
            sides: config.sides,
            result: result,
          );
        }),
        // Add die button
        const SizedBox(height: 8),
        AbilityAddDieButton(appState: appState, abilityName: abilityName),
      ],
    );
  }
}

class AbilityExtraDiceRow extends StatefulWidget {
  const AbilityExtraDiceRow({
    super.key,
    required this.appState,
    required this.abilityName,
    required this.index,
    required this.count,
    required this.sides,
    this.result,
  });

  final DnDGameState appState;
  final String abilityName;
  final int index;
  final int count;
  final int sides;
  final ({int sides, List<int> rolls, int total})? result;

  @override
  State<AbilityExtraDiceRow> createState() => _AbilityExtraDiceRowState();
}

class _AbilityExtraDiceRowState extends State<AbilityExtraDiceRow> {
  late TextEditingController _countController;

  @override
  void initState() {
    super.initState();
    _countController = TextEditingController(text: widget.count.toString());
  }

  @override
  void didUpdateWidget(AbilityExtraDiceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controller text if count changed externally
    if (oldWidget.count != widget.count && 
        _countController.text != widget.count.toString()) {
      _countController.text = widget.count.toString();
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Add/Subtract toggle
          Switch(
            value: (widget.appState.abilityExtraDiceConfigs[widget.abilityName]?[widget.index].isAddition ?? true),
            onChanged: (val) {
              widget.appState.updateAbilityExtraDie(widget.abilityName, widget.index, isAddition: val);
            },
            activeThumbColor: Colors.green,
            inactiveThumbColor: Colors.red,
            inactiveTrackColor: Colors.red[200],
            thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
              if (states.contains(WidgetState.selected)) {
                return const Icon(Icons.add, size: 16);
              } else {
                return const Icon(Icons.remove, size: 16);
              }
            }),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 4),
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
                hintText: '#',
              ),
              controller: _countController,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChanged: (value) {
                final newCount = int.tryParse(value);
                if (newCount != null && newCount > 0 && newCount <= 20) {
                  widget.appState.updateAbilityExtraDie(widget.abilityName, widget.index, count: newCount);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          // Die type dropdown
          DropdownButton<int>(
            value: widget.sides,
            items: availableAbilityDieSides.map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text('d$s'),
              );
            }).toList(),
            onChanged: (newSides) {
              if (newSides != null) {
                widget.appState.updateAbilityExtraDie(widget.abilityName, widget.index, sides: newSides);
              }
            },
          ),
          const SizedBox(width: 8),
          // Result display with die image
          SizedBox(
            width: 50,
            height: 50,
            child: widget.result != null
                ? Tooltip(
                    message: widget.result!.rolls.join(' + '),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Die image
                        Image.asset(
                          'assets/damage_dice/d${widget.result!.sides}.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                          semanticLabel: 'D${widget.result!.sides} die, result: ${widget.result!.total}',
                        ),
                        // Result text overlay with black outline
                        Container(
                          padding: const EdgeInsets.all(4),
                          child: Stack(
                            children: [
                              // Black outline (stroke)
                              Text(
                                '${widget.result!.total.abs()}',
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
                                '${widget.result!.total.abs()}',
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
                          'assets/damage_dice/d${widget.sides}.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                          semanticLabel: 'D${widget.sides} die, not yet rolled',
                        ),
                      ),
                      // Placeholder text
                      const Text(
                        '—',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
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
              widget.appState.removeAbilityExtraDie(widget.abilityName, widget.index);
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

class AbilityAddDieButton extends StatelessWidget {
  const AbilityAddDieButton({
    super.key,
    required this.appState,
    required this.abilityName,
  });

  final DnDGameState appState;
  final String abilityName;

  @override
  Widget build(BuildContext context) {
    return AddButton(
      onPressed: () {
        appState.addAbilityExtraDie(abilityName);
      },
    );
  }
}

class SkillTableRow extends StatelessWidget {
  final String abilityName;
  final bool abilityNameBold;
  final TextEditingController controllerModifier;
  final TextEditingController controllerProficiency;
  final TextEditingController controllerOther;
  final RollMode rollMode;
  final ValueChanged<RollMode> onRollModeChanged;
  final ({RollMode mode, List<int?> rolls, List<int>? extraDiceTotals, int? extraDiceSum})? rollResult;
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
            child: SegmentedButton<RollMode>(
              showSelectedIcon: false, // <-- disables the checkmark
              segments: [
                ButtonSegment(
                    value: RollMode.advantage,
                    label: Semantics(
                      label: 'Advantage',
                      excludeSemantics: true,
                      child: Icon(Icons.arrow_upward, size: 16),
                    ),
                    tooltip: 'Advantage',
                  ),
                  ButtonSegment(
                    value: RollMode.normal,
                    label: Semantics(
                      label: 'Normal',
                      excludeSemantics: true,
                      child: Text("•", style: TextStyle(fontSize: 16)),
                    ),
                    tooltip: 'Normal',
                  ),
                  ButtonSegment(
                    value: RollMode.disadvantage,
                    label: Semantics(
                      label: 'Disadvantage',
                      excludeSemantics: true,
                      child: Icon(Icons.arrow_downward, size: 16),
                    ),
                    tooltip: 'Disadvantage',
                  ),
              ],
              selected: <RollMode>{rollMode},
              onSelectionChanged: (Set<RollMode> newSelection) {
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
          hintText: '0',
        ),
      ),
    );
  }
}

class FinalResultDisplay extends StatelessWidget {
  final ({RollMode mode, List<int?> rolls, List<int>? extraDiceTotals, int? extraDiceSum})? rollResult;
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
    if (rollResult?.mode == RollMode.advantage || rollResult?.mode == RollMode.disadvantage){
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
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      );
    }

    final extraTotals = rollResult?.extraDiceTotals ?? [];
    final grandTotal = total != null && rollResult != null && extraTotals.isNotEmpty
        ? total + extraTotals.fold(0, (sum, e) => sum + (e ?? 0))
        : total;

    Widget totalBox = total != null
        ? Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$grandTotal',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onInverseSurface,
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
                        color: Theme.of(context).colorScheme.onSurface,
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
                    ' ${other >= 0 ? '+' : '-'} ${other.abs()}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                    ),
                  ),
                  // Show each extra die with correct sign
                  ...extraTotals.asMap().entries.map((entry) {
                    final val = entry.value ?? 0;
                    if (val == 0) return const SizedBox.shrink();
                    return Text(
                      ' ${val > 0 ? '+' : '-'} ${val.abs()}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: fontSize,
                      ),
                    );
                  }),
                  const Text(' ='),
                  totalBox,
                ],
              );
            },
          )
        : const SizedBox.shrink();
  }
}

class DieRollButton extends StatelessWidget {
  final ({RollMode mode, List<int?> rolls, List<int>? extraDiceTotals, int? extraDiceSum})? rollResult;
  final VoidCallback onRoll;

  const DieRollButton({
    super.key,
    required this.rollResult,
    required this.onRoll,
  });

  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Roll D20',
      button: true,
      excludeSemantics: true,
      child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.zero,
      ),
      onPressed: () {
        context.read<AudioService>().onDiceRoll();
        onRoll();
      },
      child: Tooltip(
        message: 'Roll D20',
        child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/d20_ruby.png',
              fit: BoxFit.contain,
              semanticLabel: 'D20 die',
            ),
            Text(
              (rollResult?.mode == RollMode.advantage || rollResult?.mode == RollMode.disadvantage)
                  ? "${rollResult?.rolls[0]} | ${rollResult?.rolls[1]}"
                  : "${rollResult?.rolls.isNotEmpty == true ? rollResult!.rolls.last : 'Roll'}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: (rollResult?.mode == RollMode.advantage || rollResult?.mode == RollMode.disadvantage)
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
      ),
    ),
    );
  }
}


