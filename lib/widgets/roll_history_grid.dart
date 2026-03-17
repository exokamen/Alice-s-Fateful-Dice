/// A generic, responsive grid widget for displaying roll history chips.
///
/// This widget handles the common layout logic for roll history displays across
/// different game systems (D&D, Call of Cthulhu, Daggerheart). It provides:
/// - Responsive column layout (5 columns ≥600px, 3 columns ≥340px, 2 columns otherwise)
/// - Automatic padding with empty placeholder chips
/// - Consistent spacing and chip sizing
///
/// The actual chip content and styling is delegated to the [chipBuilder] callback,
/// allowing each game system to customize the appearance while sharing layout code.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' show min;

/// Configuration for the roll history grid layout.
class RollHistoryGridConfig {
  /// Maximum number of items to display.
  final int maxItems;
  
  /// Width breakpoint for wide layout (5 columns).
  final double wideBreakpoint;
  
  /// Width breakpoint for medium layout (3 columns).
  final double mediumBreakpoint;
  
  /// Number of columns for wide screens.
  final int wideColumns;
  
  /// Number of columns for medium screens.
  final int mediumColumns;
  
  /// Number of columns for narrow screens.
  final int narrowColumns;
  
  /// Vertical spacing between rows.
  final double rowSpacing;
  
  /// Horizontal padding around each chip.
  final double chipHorizontalPadding;

  const RollHistoryGridConfig({
    this.maxItems = 10,
    this.wideBreakpoint = 600,
    this.mediumBreakpoint = 340,
    this.wideColumns = 5,
    this.mediumColumns = 3,
    this.narrowColumns = 2,
    this.rowSpacing = 12,
    this.chipHorizontalPadding = 4.0,
  });
  
  /// Standard configuration used across most game systems.
  static const standard = RollHistoryGridConfig();
  
  /// Configuration for Daggerheart with slightly different medium breakpoint.
  static const daggerheart = RollHistoryGridConfig(
    mediumBreakpoint: 360,
  );
}

/// A responsive grid widget for displaying roll history as chips.
///
/// Type parameter [T] is the roll info type (e.g., RollInfo, RollInfoDaggerheart).
class RollHistoryGrid<T> extends StatelessWidget {
  /// The list of roll data to display.
  final List<T> rolls;
  
  /// Builder function that creates the chip widget for a given roll.
  /// 
  /// Parameters:
  /// - [context]: Build context
  /// - [roll]: The roll data, or null for empty placeholder slots
  /// - [index]: Index of this roll in the list
  /// - [maxWidth]: Available width for the grid
  /// 
  /// Returns a Widget to display inside the chip, typically a SizedBox with height 20.
  final Widget Function(BuildContext context, T? roll, int index, double maxWidth) chipBuilder;
  
  /// Function to determine the background color for a chip.
  /// 
  /// Parameters:
  /// - [roll]: The roll data, or null for empty placeholder slots
  /// 
  /// Returns the background color for the chip.
  final Color? Function(T? roll) chipColorBuilder;
  
  /// Factory function to create an empty/null roll for padding.
  /// This is needed because Dart generics don't allow creating null values of type T.
  final T? Function() emptyRollFactory;
  
  /// Function to check if a roll is "empty" (should show placeholder).
  /// For RollInfo, this checks if value is null.
  /// For RollInfoDaggerheart, this checks if rollHope is null.
  final bool Function(T roll) isEmptyRoll;
  
  /// Optional builder that returns a share string for a roll.
  /// When provided, long-pressing a chip copies this string to the clipboard.
  final String Function(T roll)? shareStringBuilder;
  
  /// Grid configuration.
  final RollHistoryGridConfig config;

  const RollHistoryGrid({
    super.key,
    required this.rolls,
    required this.chipBuilder,
    required this.chipColorBuilder,
    required this.emptyRollFactory,
    required this.isEmptyRoll,
    this.shareStringBuilder,
    this.config = const RollHistoryGridConfig(),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        
        // Determine number of columns based on width
        int columns;
        if (maxWidth >= config.wideBreakpoint) {
          columns = config.wideColumns;
        } else if (maxWidth >= config.mediumBreakpoint) {
          columns = config.mediumColumns;
        } else {
          columns = config.narrowColumns;
        }

        // Create padded list of rolls
        final paddedRolls = <T?>[...rolls.reversed.take(config.maxItems)];
        while (paddedRolls.length < config.maxItems) {
          paddedRolls.add(emptyRollFactory());
        }

        // Split into rows
        final rows = <List<T?>>[];
        for (int i = 0; i < paddedRolls.length; i += columns) {
          rows.add(paddedRolls.sublist(i, min(i + columns, paddedRolls.length)));
        }

        // Hide the last chip if there are exactly 4 rows (3x3 + 1x1 layout)
        if (rows.length == 4 && rows.last.length == 1) {
          rows.removeLast();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: rows.asMap().entries.map((entry) {
            final row = entry.value;
            final isLastRow = entry.key == rows.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLastRow ? 0 : config.rowSpacing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.asMap().entries.map((chipEntry) {
                  final roll = chipEntry.value;
                  final globalIndex = entry.key * columns + chipEntry.key;
                  
                  // Check if this is an empty slot
                  final isEmpty = roll == null || isEmptyRoll(roll);
                  
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: config.chipHorizontalPadding),
                      child: GestureDetector(
                        onLongPress: (!isEmpty && shareStringBuilder != null)
                            ? () {
                                Clipboard.setData(ClipboardData(text: shareStringBuilder!(roll as T)));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied to clipboard'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              }
                            : null,
                        child: Chip(
                          label: isEmpty
                              ? const SizedBox(
                                  height: 20,
                                  child: Center(child: Text('')),
                                )
                              : chipBuilder(context, roll, globalIndex, maxWidth),
                          backgroundColor: isEmpty 
                              ? Theme.of(context).colorScheme.surfaceContainerHigh
                              : chipColorBuilder(roll),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// Pre-built chip content for displaying a simple value with optional
/// advantage/disadvantage rolls.
/// 
/// This is a helper widget for building D20/D100 style roll chips.
class RollValueChipContent extends StatelessWidget {
  final int? value;
  final bool? advantage;
  final int? roll1;
  final int? roll2;
  final int? chosen;
  final List<int>? extraDiceTotals;
  final int? extraDiceSum;
  final double fontSize;
  
  const RollValueChipContent({
    super.key,
    required this.value,
    this.advantage,
    this.roll1,
    this.roll2,
    this.chosen,
    this.extraDiceTotals,
    this.extraDiceSum,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    final hasExtras = extraDiceTotals != null && extraDiceTotals!.isNotEmpty;
    final extraSum = extraDiceSum ?? 0;
    final totalWithExtras = (value ?? 0) + extraSum;
    
    // Format extra dice string
    String extrasStr = '';
    if (hasExtras) {
      final extrasList = extraDiceTotals!.map((e) => '+ $e').toList();
      if (extrasList.length > 2) {
        extrasStr = ' + ...';
      } else {
        extrasStr = ' ${extrasList.join(' ')}';
      }
    }

    return SizedBox(
      height: 20,
      child: Center(
        child: advantage == null
            ? Text(
                hasExtras 
                    ? '$value$extrasStr = $totalWithExtras'
                    : value?.toString() ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildRollBox(context, roll1, roll1 == chosen),
                    Text(
                      '|',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: fontSize),
                    ),
                    _buildRollBox(context, roll2, roll2 == chosen),
                    if (hasExtras) ...[
                      Text(
                        extrasStr,
                        style: TextStyle(fontSize: fontSize),
                      ),
                      Text(
                        ' = $totalWithExtras',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: fontSize,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildRollBox(BuildContext context, int? rollValue, bool isChosen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: isChosen
            ? (advantage == true ? Colors.green[300] : Colors.red[300])
            : Colors.transparent,
      ),
      child: Text(
        rollValue?.toString() ?? '',
        style: TextStyle(
          fontWeight: isChosen ? FontWeight.bold : FontWeight.normal,
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
