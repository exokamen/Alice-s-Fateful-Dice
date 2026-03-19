import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' show DiceConfig, DiceResult;

class GameButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onPressed;
  final Alignment alignment;

  const GameButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        alignment: alignment,
      ),
    );
  }
}

class AddButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const AddButton({
    super.key,
    required this.onPressed,
    this.label = 'Add dice',
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}

class PageTitleCard extends StatelessWidget {
  final dynamic icon; // Can be either IconData or Widget
  final String? title;

  const PageTitleCard({
    super.key,
    required this.icon,
    this.title
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
          
          // Determine icon widget
          Widget iconWidget;
          if (icon is IconData) {
            iconWidget = Icon(icon as IconData, size: 30, color: Theme.of(context).colorScheme.onSurface);
          } else if (icon is Widget) {
            iconWidget = icon as Widget;
          } else {
            iconWidget = const Icon(Icons.error, size: 30);
          }
          
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 30,
                height: 30,
                child: iconWidget,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title ?? '',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.visible,
                  softWrap: true,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
}

class ExtraDiceSection extends StatelessWidget {
  final List<DiceConfig> diceConfigs;
  final List<DiceResult> diceResults;
  final Function(int index, {int? count, int? sides, bool? isAddition}) onUpdateDie;
  final Function(int index) onRemoveDie;
  final VoidCallback onAddDie;
  final Function(int index)? onRollDie;
  final List<int> availableDieSides;

  const ExtraDiceSection({
    super.key,
    required this.diceConfigs,
    required this.diceResults,
    required this.onUpdateDie,
    required this.onRemoveDie,
    required this.onAddDie,
    this.onRollDie,
    this.availableDieSides = const [4, 6, 8, 10, 12, 20],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // List of extra dice rows
        ...diceConfigs.asMap().entries.map((entry) {
          final index = entry.key;
          final config = entry.value;
          final result = index < diceResults.length ? diceResults[index] : null;
          return ExtraDiceRow(
            index: index,
            count: config.count,
            sides: config.sides,
            isAddition: config.isAddition,
            result: result,
            onUpdateDie: onUpdateDie,
            onRemoveDie: onRemoveDie,
            onRollDie: onRollDie,
            availableDieSides: availableDieSides,
          );
        }),
        // Add die button
        const SizedBox(height: 8),
        AddButton(onPressed: onAddDie),
      ],
    );
  }
}

class ExtraDiceRow extends StatefulWidget {
  final int index;
  final int count;
  final int sides;
  final bool isAddition;
  final DiceResult? result;
  final Function(int index, {int? count, int? sides, bool? isAddition}) onUpdateDie;
  final Function(int index) onRemoveDie;
  final Function(int index)? onRollDie;
  final List<int> availableDieSides;

  const ExtraDiceRow({
    super.key,
    required this.index,
    required this.count,
    required this.sides,
    required this.isAddition,
    this.result,
    required this.onUpdateDie,
    required this.onRemoveDie,
    this.onRollDie,
    required this.availableDieSides,
  });

  @override
  State<ExtraDiceRow> createState() => _ExtraDiceRowState();
}

class _ExtraDiceRowState extends State<ExtraDiceRow> {
  late TextEditingController _countController;

  @override
  void initState() {
    super.initState();
    _countController = TextEditingController(text: widget.count.toString());
  }

  @override
  void didUpdateWidget(ExtraDiceRow oldWidget) {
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
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Add/Subtract toggle
          Switch(
            value: widget.isAddition,
            onChanged: (val) {
              widget.onUpdateDie(widget.index, isAddition: val);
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
                  widget.onUpdateDie(widget.index, count: newCount);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          // Die type dropdown
          DropdownButton<int>(
            value: widget.sides,
            items: widget.availableDieSides.map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text('d$s'),
              );
            }).toList(),
            onChanged: (newSides) {
              if (newSides != null) {
                widget.onUpdateDie(widget.index, sides: newSides);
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
                      Text(
                        '—',
                        style: TextStyle(
                          fontSize: 22,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 8),
          // Roll button
            if (widget.onRollDie != null)
            SizedBox(
              height: 32,
              child: FilledButton(
              onPressed: () {
                context.read<AudioService>().onDiceRoll();
                widget.onRollDie!(widget.index);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Roll'),
              ),
            ),
          const SizedBox(width: 8),
          // Delete button
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              widget.onRemoveDie(widget.index);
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



